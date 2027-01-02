# Despachante PreToolUse — fase 1 (v3.39): G1 (R31) · G2 (cópia instalada) · G3 (R22);
# fase 2 (v3.42), por papel (sufixo de agent_type): G5 gate protegido · G6 teste ignorado · G7 Agent só ao operator (R28)
# · G8 matriz de propriedade (hooks/ownership.json) · G9 escopo do dev (R4 · R8) · G11 pasta do job do operator;
# v3.44: G14 permissão operacional do run (.team-project/.active-run) — nenhum pedido de permissão do harness trava um papel;
# v3.47: G17 modelo do papel (.team-project/models.json) — a ferramenta Agent obedece ao modelo configurado;
# G18 modo benchmark (guards.json → bench) — o dossiê responde o AskUserQuestion (bench.foreground ficou sem efeito na v3.52.2:
# o Agent não tem mais run_in_background); perfil Arquiteto executor (M2): com .active-executor e models.json "executor",
# a G8/G9/G6 tratam o Arquiteto como o dev.
# v3.51: G3 exige o exemplo prático (H1); G19 nega SendMessage a papel caro parado há mais de 5 min (C1); o Agent é
# registrado em .active-agents para o hook Stop (G20). v3.52.2: todo Agent (sessão e papel), com session e parent; a G7
# deixa o executor de Task (task-runner) disparar dev, Arquiteto, operator e QA.
# v3.53.1: G23 teto de contexto por instância do dev (guards.json → devContextCap); o registro do Agent leva o processo hospedeiro.
# v3.57.3: a G7 cobra "Chamador: <papel> <ID>" no pedido ao operator (da sessão também); a G14 lê o caminho relativo a partir
# do Set-Location para uma pasta dentro do projeto.
# v3.58.3: G24 — na sessão que conduz o sprint run, AskUserQuestion só com a rota que o run.ps1 gravou (.ask-route; R25 c).
# v3.48 (primeiro sprint do piloto): .active-task ilegível nega (antes derrubava o hook); texto entre aspas não é destino;
# destino em variável do mesmo comando se resolve; G14 sem os falsos negados medidos; G11 só no segmento canônico.
# Devolve a PRIMEIRA negação: em JSON (permissionDecision "deny", exit 0; até a v3.67.2, exit 2 com o motivo no stderr);
# "allow" (G14) sai em JSON com exit 0. Nenhuma guarda pergunta.
# Qualquer exceção → exit 1 (erro não bloqueante — falha aberta, D5). Cobertura e limites: hooks/COVERAGE.md.

# v3.78.1: modo biblioteca — quem carrega com $script:PreToolAsLibrary = $true (plan.ps1, run.ps1) recebe as funções da G14
# para conferir o comando do plano pela MESMA leitura (Get-RunListMisses); o despachante, no fim, não roda.
if (-not $script:PreToolAsLibrary) { $ErrorActionPreference = 'Stop' }
$sw = [System.Diagnostics.Stopwatch]::StartNew()
. (Join-Path $PSScriptRoot 'common.ps1')

# v3.67.3 (decisão do stakeholder, 29/11): a negação sai em JSON (permissionDecision "deny", exit 0), não em exit 2 com o
# motivo no stderr — o Claude Code mostrava toda recusa como "hook error", sem o motivo, e parecia defeito do plugin (no
# garden, 8 recusas da G3 num só fechamento). O motivo segue chegando ao modelo em permissionDecisionReason.
function Deny([string]$Guard, [string]$Target, [string]$Reason) {
    if ($script:PreToolAsLibrary) { throw "G14-LIB-DENY [$Guard] $Target" }   # v3.78.1: na biblioteca, a negação não encerra quem chamou
    Write-GuardLog $script:projectDir $Guard $script:hookInput $Target "deny: $Reason"
    $out = @{ hookSpecificOutput = @{ hookEventName = 'PreToolUse'; permissionDecision = 'deny'; permissionDecisionReason = "[$Guard] $Reason" } } | ConvertTo-Json -Depth 4 -Compress
    [Console]::Out.Write($out)
    exit 0
}

function Write-Allow([string]$Reason) {
    $out = @{ hookSpecificOutput = @{ hookEventName = 'PreToolUse'; permissionDecision = 'allow'; permissionDecisionReason = "[G14] $Reason" } } | ConvertTo-Json -Depth 4 -Compress
    [Console]::Out.Write($out)
}

# G1 — R31: o git recebe só o produto; .team-project/ nunca entra num commit.
function Test-G1([object]$ToolInput) {
    $cmd = [string]$ToolInput.command
    if ([string]::IsNullOrWhiteSpace($cmd)) { return }
    if ($cmd -match '\bgit\b[^;|&\r\n]*\badd\b[^;|&\r\n]*(\s-f\b|\s--force\b)[^;|&\r\n]*\.team-project') {
        Deny 'G1' '.team-project' "git add forçado de .team-project/ — R31: o processo é local e fica fora do git do projeto. Tire o arquivo do comando."
    }
    if ($cmd -match '\bgit\b[^;|&\r\n]*\bcommit\b') {
        $staged = & git -C $script:projectDir diff --cached --name-only 2>$null
        $hit = @($staged | Where-Object { $_ -like '.team-project/*' })
        if ($hit.Count -gt 0) {
            Deny 'G1' ($hit -join ', ') ("commit com arquivo de .team-project/ no stage (" + ($hit -join ', ') + ") — R31: o processo é local e fica fora do git. Rode: git restore --staged .team-project. Se este é o commit da migração R31 do /team update (git rm --cached .team-project), siga o passo 7b: G1 desligado em .team-project/guards.json só durante o passo.")
        }
    }
}

# G2 — a cópia instalada do plugin é sobrescrita no próximo update; o caminho é o /review no repositório-fonte.
function Test-G2([object]$ToolInput) {
    $root = $env:CLAUDE_PLUGIN_ROOT
    if ([string]::IsNullOrWhiteSpace($root)) { return }
    if (Test-Path -LiteralPath (Join-Path $root '.git')) { return }   # repositório-fonte: liberado
    $file = Normalize-PathText ([string]$ToolInput.file_path)
    $base = Normalize-PathText $root
    if ($file -and ($file -eq $base -or $file.StartsWith($base + '/'))) {
        Deny 'G2' $ToolInput.file_path "escrita na cópia instalada do plugin ($root): ela é sobrescrita no próximo claude plugin update. Mudança de processo vai pelo /review, no clone do repositório-fonte."
    }
}

# G3 — R22: toda pergunta ao stakeholder tem alternativas descritas e "Pedir mais contexto" por último.
# R34 (projeto com "Identificador remoto" no README §1): a pergunta começa com [<ID> · <onde> · <ponto>]
# e esse prefixo já está gravado como pendência em §7 — a pendência sai de §7 ao ser decidida, então só
# o instante do formulário mostra que ela veio antes.
# v3.65.11: os termos do processo que não vão ao stakeholder (lista de '<tipo> "<trecho>"'; vazia = nada).
function Get-StakeholderJargon([string]$Text) {
    $rules = @(
        @('código de versão', '\b(?=[0-9a-f]*\d)(?=[0-9a-f]*[a-f])[0-9a-f]{7,40}\b'),
        @('ID interno', '(?<![\w-])(Q-S\d+[a-z]?|S\d+-F\d+|SC-\d+)(?![\w-])'),
        @('nome de arquivo', '(?<![\w/])[\w.-]+\.(ps1|psm1|json|jsonl|scn|apk|log|ya?ml)\b'),
        @('comando', '(?i)\b(adb|gradlew|npx|npm run|run\.ps1|accept\.ps1|target\.ps1)\b'),
        @('código de saída', '(?i)\bexit\s+\d+\b'),
        @('nome de regra', '(?<![\w$-])[RG]\d{1,2}(?![\w-])'),
        @('papel interno', '(?i)\b(operator|task-runner|watcher)\b')
    )
    $out = @()
    foreach ($r in $rules) { foreach ($m in [regex]::Matches($Text, $r[1])) { $out += "$($r[0]) '$($m.Value)'" } }
    return @($out | Select-Object -Unique)
}
function Test-G3([object]$ToolInput) {
    $remoteId = $null; $pending = ''
    $readme = Join-Path $script:projectDir '.team-project/README.md'
    if (Test-Path -LiteralPath $readme) {
        $rt = [System.IO.File]::ReadAllText($readme, (New-Object System.Text.UTF8Encoding($false)))
        $im = [regex]::Match($rt, '(?m)^\*\*Identificador remoto:\*\*\s*([A-Z]{3,8})\b')
        if ($im.Success) { $remoteId = $im.Groups[1].Value }
        $sm = [regex]::Match($rt, '(?ms)^##\s+7\.\s.*?(?=^##\s|\z)')
        if ($sm.Success) { $pending = $sm.Value }
    }
    foreach ($q in @($ToolInput.questions)) {
        $opts = @($q.options)
        $text = [string]$q.question
        if ($opts.Count -lt 2) {
            Deny 'G3' $text "pergunta com menos de 2 alternativas — R22: cada alternativa viável descrita, e 'Pedir mais contexto' como a última."
        }
        $last = ([string]$opts[-1].label).Trim()
        if ($last -notmatch '^(?i)pedir mais contexto') {
            Deny 'G3' $text "a última opção de '$text' é '$last' — R22: toda pergunta ao stakeholder, até a simples, termina com 'Pedir mais contexto' (descrita como resposta válida, que reabre o time para aprofundar). Refaça o formulário."
        }
        # v3.51 (H1): o stakeholder decide com um exemplo prático na frente — o problema em linguagem simples e um caso
        # concreto do produto, na pergunta ou na descrição de uma opção.
        $all = $text + ' ' + ((@($opts) | ForEach-Object { [string]$_.description }) -join ' ')
        if ($all -notmatch '(?i)\b(exemplo|por exemplo|ex\.:|ex:|e\.g\.|for example|example)') {
            Deny 'G3' $text "H1 (v3.51): a pergunta '$text' não traz um exemplo prático. Diga o problema em uma ou duas frases, sem sigla nem nome de regra, e um exemplo concreto do produto ('Exemplo: hoje, se o usuário …'), o que muda em cada opção (na descrição) e a recomendação primeiro (roles/scrum-master/templates/stakeholder-question.md). Refaça o formulário."
        }
        # v3.65.11 (garden S6, 22/11 02:21 e 06:48: "Não entendi nada"): a pergunta e as opções sem o vocabulário do processo —
        # código de identificação (hash, Q-S<n>, S<n>-F<k>, SC-<n>), nome de arquivo ou comando, código de saída, nome de regra
        # ou de guarda, papel interno. O prefixo R34 ([<ID> · <onde> · <ponto>]) fica de fora da conferência.
        $plainAll = ($text -replace '^\s*\[[^\]]*\]\s*', '') + ' ' + ((@($opts) | ForEach-Object { "$([string]$_.label) $([string]$_.description)" }) -join ' ')
        $jargon = @(Get-StakeholderJargon $plainAll)
        if ($jargon.Count) {
            Deny 'G3' $text ("linguagem do processo na pergunta ao stakeholder: " + (($jargon | Select-Object -First 4) -join ' · ') + ". Diga o que o usuário vê ou o que muda para ele, não o código interno — 'a versão antiga do app' em vez do hash, 'a correção do campo de unidade' em vez do ID, 'o teste no aparelho' em vez do script (roles/scrum-master/templates/stakeholder-question.md §Linguagem simples; o texto da linha PARA O STAKEHOLDER, em .team-project/.ask-route → plain, é o ponto de partida). Refaça o formulário.")
        }
        if ($remoteId) {
            $pm = [regex]::Match($text, '^\s*(\[' + [regex]::Escape($remoteId) + ' · [^\]]+\])')
            if (-not $pm.Success) {
                # v3.68.1: a rota do run.ps1 já gravou a pendência e guardou o prefixo — a recusa o diz, pronto para copiar.
                $arP = Get-Marker $script:projectDir '.ask-route'
                if ($arP -and $arP.PSObject.Properties['prefix'] -and [string]$arP.prefix -and $pending.Contains([string]$arP.prefix)) {
                    Deny 'G3' $text "R34: a pergunta começa com o prefixo da pendência $([string]$arP.pendencia), já gravada na §7 pela rota do sprint run: $([string]$arP.prefix) — copie-o no início da pergunta. Refaça o formulário."
                }
                Deny 'G3' $text "R34: neste projeto (Identificador remoto $remoteId) toda pergunta começa com [$remoteId · <onde> · <ponto>] — ex.: [$remoteId · S4 · ③ pacote]. Refaça o formulário."
            }
            if (-not $pending.Contains($pm.Groups[1].Value)) {
                # v3.67.3: a linha gravada fora da §7 (no garden, depois de "## Regras") repetia a mesma recusa; agora a recusa
                # diz onde ela está e o comando que a leva para dentro, ou o comando que grava no lugar certo.
                $pk = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\scripts\checks\pending.ps1'))
                $px = $pm.Groups[1].Value
                $stray = @(Find-StrayPending $rt | Where-Object { $_.Text.Contains($px) }) | Select-Object -First 1
                if ($stray) {
                    Deny 'G3' $text ("R34: a pendência $($stray.N) com o prefixo $px está no README, mas fora da §7 (na seção '$($stray.Heading)'), e a guarda só lê a §7 (do '## 7.' até o próximo '## '). Rode: powershell -NoProfile -File `"$pk`" repair — ele leva as pendências de fora para o fim da §7 — e chame o formulário de novo.")
                }
                $pp = [regex]::Match($px, '^\[[^·]+· (.+?) · (.+)\]$')
                $wh = if ($pp.Success) { $pp.Groups[1].Value } else { '<onde>' }; $po = if ($pp.Success) { $pp.Groups[2].Value } else { '<ponto>' }
                Deny 'G3' $text ("R34: grave antes a pendência dentro da §7 do .team-project/README.md (R5) e só então chame o formulário. Rode: powershell -NoProfile -File `"$pk`" add -Where `"$wh`" -Point `"$po`" -Text `"<a pergunta, sem o prefixo>`" -Material `"<ponteiro>`" — ele grava 'N. $px <pergunta> — material: … — aaaa-mm-dd hh:mm' no fim da §7, onde a guarda procura.")
            }
        }
    }
}

# G24 (v3.58.3) — R25 (c): entre o pacote e a Review, o time roda a fila sem acionar o stakeholder; o formulário só sai pela
# rota que o run.ps1 imprimiu (fim da fila, bloqueio sem Task elegível, GAP de produto, estado de partida, ambiente sem
# reparo, travamento repetido, comandos dos planos, portão) — gravada em .team-project/.ask-route. Sprint 6 do garden: 12 de
# 22 formulários subiram sem rota (cenário "(teste)" que o roteiro manda marcar sem formulário, nome de teste que é GAP do
# Arquiteto, Task bloqueada com a fila andando — 6 formulários e ~2h30 por uma linha de teste —, "tento de novo?"). Vale só
# para a sessão que conduz o sprint run (a última que rodou run.ps1 next, .run-session): o /team update ou o /po em outra
# sessão não passam por aqui. Interrupção pelo stakeholder é a parada (d): o .active-run sai, e a guarda cala.
function Set-RunSession([object]$ToolInput) {
    $sid = [string]$script:hookInput.session_id
    if (-not $sid) { return }
    if ([string]$ToolInput.command -notmatch '(?i)run\.ps1["'']?\s+(-Action\s+)?next\b') { return }
    $p = Join-Path $script:projectDir '.team-project/.run-session'
    try { [System.IO.File]::WriteAllText($p, (@{ session = $sid; at = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') } | ConvertTo-Json -Compress), (New-Object System.Text.UTF8Encoding($false))) } catch { }
}
# v3.66.0 (R36, matriz de impasses): a G24 vale para TODA sessão principal, não só a que conduz o sprint run. Na preparação
# do sprint 7 do projeto piloto (23/11), 15 de 22 chamadas ao stakeholder eram do time e saíram do prepare e do plan, onde a
# guarda não olhava. Fora do run, a rota vem do impasse.ps1 raise (tipo que sobe na matriz); no run, do run.ps1 e do gate.ps1,
# como antes. stakeholder-request só passa com a frase dele presente numa fala dele na sessão. Fora: o clone-fonte do plugin.
function Test-G24([object]$ToolInput) {
    if ($script:role) { return }                                    # papel não pergunta ao stakeholder (G3/G7 cuidam)
    if ($script:pluginSource) { return }                            # o /review no clone-fonte do plugin
    $run = Get-Marker $script:projectDir '.active-run'
    $rs = Get-Marker $script:projectDir '.run-session'
    $sid = [string]$script:hookInput.session_id
    $inRun = ($null -ne $run -and [string]$run.trilha -eq 'sprint' -and $null -ne $rs -and $sid -and [string]$rs.session -eq $sid)
    $ar = Get-Marker $script:projectDir '.ask-route'
    $q = [string](@($ToolInput.questions) | Select-Object -First 1).question
    if ($q.Length -gt 100) { $q = $q.Substring(0, 100) + '…' }
    $usedNote = ''
    if ($null -ne $ar) {
        $age = 999; try { $age = ((Get-Date) - [datetime]::ParseExact([string]$ar.at, 'yyyy-MM-dd HH:mm:ss', $null)).TotalHours } catch { }
        if ($age -lt 24) {
            # v3.68.2 (F4 · F5, garden S8 05/12 14:24): a rota em espera (ready: false) ainda não é pergunta ao stakeholder — o
            # reparo do alvo, o degrau 1 ou o PO vêm antes; e cada pergunta do formulário precisa da rota dela (no garden, a
            # pendência 234, já vencida, saiu junto com a rota S8-I40, e a guarda só olhava a primeira pergunta).
            if ($ar.PSObject.Properties['ready'] -and $ar.ready -eq $false) {
                $wf = switch ([string]$ar.waitsFor) {
                    'repair' { 'o reparo do alvo (target.ps1 -Target <alvo> -Repair): a pergunta só sai se ele falhar, e o próprio reparo libera a rota' }
                    'ladder' { 'o degrau 1 (o par PO + Arquiteto, R25): a conclusão deles libera a rota com impasse.ps1 ladder -Summary "<o que concluíram>" — causa do time (técnica, prova, plugin) só sobe como -Type accepted-risk -Detail "<o que muda para o usuário>"' }
                    'po' { 'o PO decidir o achado: o que ele subir libera a rota com impasse.ps1 ladder -Summary "<o que o PO subiu>"' }
                    default { [string]$ar.waitsFor }
                }
                Deny 'G24' $q "R36 (matriz de impasses §1d): a rota '$([string]$ar.rota)'$(if ($ar.task) { " ($([string]$ar.task))" }) está em espera — falta $wf. Siga o que o run.ps1 next mandou (o disparo do dono) e rode o next de novo; o formulário passa quando a rota estiver pronta."
            }
            if ($ar.PSObject.Properties['prefix'] -and [string]$ar.prefix) {
                $pfx = [string]$ar.prefix
                $off = @(@($ToolInput.questions) | ForEach-Object { [string]$_.question } | Where-Object { $qt = $_.TrimStart('*', ' ', "`t"); $qt -match '^\[[^\]]+\]' -and -not $qt.StartsWith($pfx) })   # sem prefixo nenhum: a G3 (R34) recusa com o prefixo pronto
                if ($off.Count) {
                    $o1 = $off[0]; if ($o1.Length -gt 100) { $o1 = $o1.Substring(0, 100) + '…' }
                    Deny 'G24' $q "R36 (v3.68.2): cada pergunta do formulário precisa da rota dela. A rota gravada é '$([string]$ar.rota)'$(if ($ar.task) { " ($([string]$ar.task))" }), prefixo $pfx$(if ($ar.PSObject.Properties['pendencia'] -and $ar.pendencia) { " (pendência $([string]$ar.pendencia) da §7)" }); esta pergunta não é dela: '$o1'. Tire-a do formulário — pergunta de outra pendência, ou de uma que já venceu, não vai junto. Se ainda for do stakeholder: $(if ($inRun) { 'o run.ps1 next grava a rota dela' } else { 'pergunte e feche primeiro a da rota gravada; depois, impasse.ps1 raise com o mesmo -Part e -Subject grava a rota desta (o impasse já aberto não é recusado)' })."
                }
            }
            # v3.60.1 (sprint 6 do garden: depois de uma rota legítima, "arquivos soltos" e "pedir ao QA os cenários" passaram
            # pela mesma rota): a rota vale para UM formulário — o primeiro uso grava "usado", e só as refações nos 10 min
            # seguintes (a G3 recusou a forma, o formulário volta corrigido) passam. Pergunta nova pede rota nova do run.ps1.
            $usedAt = $null; if ($ar.PSObject.Properties['usado'] -and $ar.usado) { try { $usedAt = [datetime]::ParseExact([string]$ar.usado, 'yyyy-MM-dd HH:mm:ss', $null) } catch { } }
            if ($null -eq $usedAt) {
                if ([string]$ar.rota -eq 'stakeholder-request' -and -not (Test-ImpasseQuoteInTranscript ([string]$script:hookInput.transcript_path) ([string]$ar.quote))) {
                    Deny 'G24' $q "R36: a rota 'stakeholder-request' ($([string]$ar.impasse)) cita ""$([string]$ar.quote)"", e essa frase não está numa fala do stakeholder nesta sessão. Pedido do stakeholder é o que ele escreveu: cite a frase dele, literal, no -Quote do impasse.ps1 raise — ou, se ele não pediu, declare o impasse com o tipo certo (roles/scrum-master/process/impasse-matrix.md)."
                }
                try {
                    $ar | Add-Member -NotePropertyName usado -NotePropertyValue (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') -Force
                    [System.IO.File]::WriteAllText((Join-Path $script:projectDir '.team-project/.ask-route'), ($ar | ConvertTo-Json -Compress), (New-Object System.Text.UTF8Encoding($false)))   # porta-única: só anota o uso do formulário
                } catch { }
                return
            }
            if (((Get-Date) - $usedAt).TotalMinutes -lt 10) { return }
            $usedNote = "A rota '$([string]$ar.rota)'$(if ($ar.task) { " ($([string]$ar.task))" }) já foi usada por um formulário às $($usedAt.ToString('HH:mm')) — vale uma pergunta por rota. "
        }
    }
    if (-not $inRun) {
        $up = @((Get-ImpasseMatrix $script:projectDir).Types | Where-Object { [string]$_.reachesStakeholder -ne 'never' -and -not $_.scriptOnly } | ForEach-Object { [string]$_.type }) -join ' · '
        Deny 'G24' $q ("R36 (matriz de impasses): $usedNote" + "formulário ao stakeholder só sai com a rota do impasse. Antes de perguntar, declare: powershell -NoProfile -File ""`${CLAUDE_PLUGIN_ROOT}/scripts/checks/impasse.ps1"" raise -Type <tipo> -Part <parte> -Subject <chave> -Origin <papel ou modo> -Consulted ""<§7 N | D-k | none>"" -Text ""<o impasse numa frase>"" [-Detail …]. " +
            "Sobem ao stakeholder só: $up. O resto fica no time e o raise diz o dono — decisão técnica (Arquiteto), desenho (UX), regra de produto (PO), prova (QA), ordem do trabalho (SM), passo do roteiro ('aciono a QA?', 'anoto?', 'sigo?': execute e informe) e registro em documento (o dono do arquivo). Já decidido: o raise mostra a decisão — aplique. " +
            "Se o stakeholder pediu o formulário: -Type stakeholder-request -Quote ""<a frase dele, literal>"". Regra: roles/scrum-master/process/impasse-matrix.md.")
        return
    }
    if ($usedNote) {
        Deny 'G24' $q ("R25 (c): $usedNote" + "Aplique a resposta que o stakeholder deu (run.ps1 prove, mark.ps1, run.ps1 next) e siga a fila; se o run.ps1 next mandar levar outra decisão ao stakeholder, ele grava rota nova e o formulário passa. Se o stakeholder interrompeu e pediu a pergunta, é a parada (d): run.ps1 pause antes.")
        return
    }
    Deny 'G24' $q ("R25 (c): durante o sprint run o formulário ao stakeholder só sai pela rota que o run.ps1 imprime (.team-project/.ask-route ausente ou vencida) — fim da fila, bloqueio sem Task elegível depois do par PO + Arquiteto, GAP de produto, estado de partida, ambiente sem reparo, travamento repetido, comandos dos planos, portão. Esta pergunta não tem rota; decida pelo roteiro, sem formulário: " +
        "cenário que só se prova por teste → '(teste)' na coluna Cenários e linha no run-log; nome de teste (id) que falta → 🔺 GAP ao Arquiteto (ele estende o plano); Task bloqueada (teste vermelho fora dela, premissa errada, conflito de plano) → mark.ps1 -To blocked -Reason ""<motivo>"" -Cause outside -Decision ""<quem concluiu>"" e o par PO + Arquiteto decide — a fila segue nas independentes; " +
        "'sigo?', 'tento de novo?', 'retomo?' → rode run.ps1 next; estado de processo, arquivo ou log → leia você mesmo; devolução de plano externo recusada → diga em uma linha. Se o run.ps1 next mandar levar ao stakeholder, a rota fica gravada e o formulário passa. " +
        "Cenário de tela que não roda neste alvo (estado de partida) e já decidido 'provar por teste' → run.ps1 prove -Task <T-ID>; arquivo alterado por outra Task → não é da Task em curso (o close o ignora desde o start dela), siga; id dinâmico que falta → o Arquiteto declara no código (// testid-dinamico: <padrão>), sem formulário. " +
        "Se o stakeholder interrompeu e pediu a pergunta, é a parada (d): run.ps1 pause antes ($(Get-RunbookRef 'Ordem da fila'), paradas legítimas).")
}

# G19 (v3.51, C1) — a sessão não retoma por SendMessage um papel caro parado há mais de 5 min: o cache do subagente dura
# 5 min, e a retomada regrava todo o contexto dele (P-r6: Arquiteto 7×, US$ 3,4; PO, UX e SM, US$ 1,5). Instância nova
# com o cartão de passagem (run.ps1 handoff) custa menos. Haiku (dev, operator) segue retomável: a regravação é barata.
function Test-G19([object]$ToolInput) {
    if ($script:role) { return }                                   # só a sessão principal retoma agentes
    $to = [string]$ToolInput.to; if (-not $to) { return }
    # v3.52 (R27/R29): no run (sprint ou fix) não há retomada por SendMessage, nem de Haiku — ele volta na hora e a sessão
    # passava a sondar o disco (sunscape-P-r1: as esperas da sessão). Retomada = instância nova com o cartão (v3.52.2: dispare
    # e encerre o turno; o aviso reabre a sessão).
    if ($null -ne (Get-Marker $script:projectDir '.active-run')) {
        Deny 'G19' $to "retomada por SendMessage durante o run: o SendMessage volta na hora, o agente segue sozinho e a sessão ficaria sondando o disco. Abra uma instância NOVA com o cartão de passagem (run.ps1 start -Task <ID> regera o cartão e o prompt do dev; GAP: run.ps1 done -Result gap), dispare e encerre o turno; o aviso reabre a sessão — $(Get-RunbookRef 'Retomada')."
    }
    $u = Join-Path $script:projectDir '.team-project/usage.jsonl'
    if (-not (Test-Path -LiteralPath $u)) { return }
    $last = $null
    foreach ($line in [System.IO.File]::ReadLines($u)) { if ($line.Contains($to)) { try { $o = $line | ConvertFrom-Json; if ([string]$o.agent_id -eq $to) { $last = $o } } catch { } } }
    if ($null -eq $last) { return }
    if ([string]$last.model -match '(?i)haiku' -or [string]$last.role -in @('developer', 'operator')) { return }
    $ts = $null; try { $ts = [datetime]::Parse([string]$last.ts) } catch { return }
    $idle = ((Get-Date) - $ts).TotalMinutes
    if ($idle -gt 5) {
        Deny 'G19' $to ("o $([string]$last.role) ($to) está parado há $([int]$idle) min e o cache dele (5 min) já venceu: retomar regravaria todo o contexto no modelo $([string]$last.model). Abra uma instância NOVA com os caminhos do cartão de passagem (run.ps1 handoff -Task <ID>) e do artefato que motivou a volta ($(Get-RunbookRef 'Retomada')).")
    }
}

# ---------------- Fase 2 — guardas por papel ----------------

# Variáveis atribuídas no próprio comando a um caminho literal (v3.48): $d = "x" · $d = Join-Path (Get-Location) "x" ·
# $d = Join-Path $raiz "x" (com $raiz já resolvida). Outra forma não se resolve — o destino fica de fora, como antes.
# v3.51.4: texto entre aspas duplas com $outra (já resolvida no mesmo comando) se resolve — $job = "$root\.team-project\…"
# (o operator do SunScape teve Add-Content $log negado porque $log saía de $job, que saía de $root).
function Get-CommandVars([string]$Cmd) {
    $vars = @{}
    $q = '(?:''([^'']*)''|"([^"`]*)")'
    $expand = { param($s) $r = [regex]::Replace((Expand-TempVar $s), '\$\{?(\w+)\}?', { param($mm) $k = $mm.Groups[1].Value.ToLowerInvariant(); if ($vars.ContainsKey($k)) { [string]$vars[$k] } else { $mm.Value } }); $r }
    foreach ($m in [regex]::Matches($Cmd, '\$(\w+)\s*=\s*(?:Join-Path\s+(\(Get-Location\)(?:\.Path)?|\$PWD|\$\w+)\s+' + $q + '|' + $q + ')\s*(?=;|\r?\n|$)')) {
        $name = $m.Groups[1].Value.ToLowerInvariant()
        if ($m.Groups[2].Success) {
            $lit = $m.Groups[3].Value + $(if ($m.Groups[4].Success) { & $expand $m.Groups[4].Value } else { '' })
            $base = $m.Groups[2].Value
            if ($base -match '^\$(\w+)$' -and $base -notmatch '^\$PWD$') {
                $bn = $Matches[1].ToLowerInvariant()
                if (-not $vars.ContainsKey($bn)) { continue }
                try { $vars[$name] = (Join-Path $vars[$bn] $lit) } catch { }
            } else { $vars[$name] = $lit }                     # (Get-Location) / $PWD: relativo à pasta corrente
        } elseif ($m.Groups[6].Success) { $vars[$name] = & $expand $m.Groups[6].Value }   # aspas duplas: interpola o que já se conhece
        else { $vars[$name] = $m.Groups[5].Value }
    }
    foreach ($k in @($vars.Keys)) { $vars[$k] = Expand-TempVar ([string]$vars[$k]); if ([string]$vars[$k] -match '\$') { $vars.Remove($k) } }
    return $vars
}

# v3.51.2: $env:TEMP / $env:TMP no começo do caminho vira a pasta temporária — o scratchpad da sessão fica lá.
function Expand-TempVar([string]$Text) {
    if ($Text -notmatch '^(?i)\$env:(TEMP|TMP)\b') { return $Text }
    $tmp = [Environment]::GetEnvironmentVariable($Matches[1]); if (-not $tmp) { $tmp = [System.IO.Path]::GetTempPath() }
    return $tmp.TrimEnd('\', '/') + $Text.Substring($Matches[0].Length)
}

# Alvos de escrita num comando PowerShell (heurística: cmdlets de escrita e redirecionamento). v3.48: o texto entre aspas
# vira marcador antes de procurar cmdlet e ">" — 'ion-item > ion-label' num Select-String não é destino (G8/G9 negavam) —
# e volta ao ser lido como argumento; variável atribuída no mesmo comando a um literal se resolve (Get-CommandVars).
function Get-WriteTargets([string]$Cmd, [hashtable]$Vars = $null) {
    if ($null -eq $Vars) { $Vars = Get-CommandVars $Cmd }
    $qs = New-Object System.Collections.ArrayList
    $masked = [regex]::Replace($Cmd, '"[^"]*"|''[^'']*''', { param($m) [void]$qs.Add($m.Value); "$([char]1)$($qs.Count - 1)$([char]1)" })
    $unmask = { param($s) [regex]::Replace($s, "\x01(\d+)\x01", { param($m) $qs[[int]$m.Groups[1].Value] }) }
    $targets = @()
    foreach ($st in ($masked -split '[;\r\n|]')) {
        $m = [regex]::Match($st, '(?i)\b(Set-Content|Add-Content|Out-File|New-Item|Clear-Content|Remove-Item|Copy-Item|Move-Item)\b(.*)$')
        if ($m.Success) {
            $verb = $m.Groups[1].Value.ToLowerInvariant(); $rest = & $unmask $m.Groups[2].Value
            $flag = if ($verb -in 'copy-item', 'move-item') { 'Destination' } else { 'LiteralPath|Path|FilePath' }
            $fm = [regex]::Match($rest, '(?i)-(?:' + $flag + ')\s+(?:''([^'']*)''|"([^"]*)"|(\S+))')
            if ($fm.Success) { $targets += ($fm.Groups[1].Value + $fm.Groups[2].Value + $fm.Groups[3].Value) }
            else {
                $tokens = @([regex]::Matches($rest, '''([^'']*)''|"([^"]*)"|(\S+)') | ForEach-Object { $_.Groups[1].Value + $_.Groups[2].Value + $_.Groups[3].Value })
                $pos = @(); $skip = $false
                foreach ($tk in $tokens) {
                    if ($skip) { $skip = $false; continue }
                    if ($tk -like '-*') { $skip = $tk -match '^(?i)-(ItemType|Type|Value|Encoding|Filter|Include|Exclude|Name|Width|InputObject|Stream|Delimiter)$'; continue }
                    $pos += $tk
                }
                $idx = if ($verb -in 'copy-item', 'move-item') { 1 } else { 0 }
                if ($pos.Count -gt $idx) { $targets += $pos[$idx] }
            }
        }
        foreach ($rm in [regex]::Matches($st, '>{1,2}(?!&)\s*(\x01\d+\x01|[^\s\x01]+)')) {
            $t = & $unmask $rm.Groups[1].Value
            if ($t -match '^"(.*)"$|^''(.*)''$') { $t = $Matches[1] + $Matches[2] }
            $targets += $t
        }
    }
    # v3.51.4: escrita por .NET ([IO.File]::WriteAllText(<caminho>, …)) — o 1º argumento é destino como o de um cmdlet, e passa
    # pelas mesmas guardas (G5/G8/G9). É a forma natural de gravar UTF-8 sem BOM no 5.1 (o .scn do QA, note.md item 10).
    foreach ($nm in [regex]::Matches($masked, '\[(?:System\.)?IO\.File\]::(?:WriteAll\w+|AppendAll\w+)\s*\(\s*(\x01\d+\x01|\$\{?\w+\}?|[^,\s)]+)')) {
        $t = & $unmask $nm.Groups[1].Value
        if ($t -match '^"(.*)"$|^''(.*)''$') { $t = $Matches[1] + $Matches[2] }
        $targets += $t
    }
    # Variável do mesmo comando ($dir, "$dir\x.log"): troca pelo literal; o que sobrar com $ não se resolve.
    $targets = @($targets | ForEach-Object {
        $t = Expand-TempVar ([string]$_)
        if ($t -match '\$') { $t = [regex]::Replace($t, '\$\{?(\w+)\}?', { param($m) $k = $m.Groups[1].Value.ToLowerInvariant(); if ($Vars.ContainsKey($k)) { $Vars[$k] } else { $m.Value } }) }
        $t
    })
    # v3.44.2: texto com caractere inválido em caminho ("List<T>", "<td>" de uma string) não é arquivo — antes derrubava
    # o IsPathRooted do .NET Framework e o hook falhava aberto sem avaliar G5/G8/G9 (linha "erro" no guards.log).
    $bad = [regex]::Escape(-join [System.IO.Path]::GetInvalidPathChars())
    return @($targets | Where-Object { $_ -and $_ -notmatch '\$' -and $_ -notmatch "[$bad]" })
}

# Alvo num drive do PowerShell que não é de arquivo (Env:, Variable:, HKCU:, Cert:…; letra única = disco): não é arquivo do projeto.
function Test-ProviderDrive([string]$Target) { return $Target -match '^[A-Za-z][\w]+:' }
# Drives da própria sessão: escrever neles não sai do processo (G14 libera).
function Test-SessionDrive([string]$Target) { return $Target -match '^(?i)(env|variable|function|alias):' }

# G5 — arquivo de gate (guards.json → protectedPaths): nenhum subagente altera; a sessão segue o pedido de permissão do harness.
function Test-G5([string]$Rel, [string]$Shown) {
    if (-not $script:role -or -not $Rel) { return }
    if (Test-GlobMatch $Rel $cfg.protectedPaths) {
        Deny 'G5' $Shown "$Rel é arquivo de gate protegido (guards.json → protectedPaths): subagente não altera configuração de gate — gate não se desliga, não se afrouxa, não se contorna (R7; plano §9). Pare e levante 🔺 GAP: o Arquiteto põe o diff em **Arquivos protegidos:** (plano §12) e a sessão principal o aplica, com a permissão do stakeholder (sprint-run.md passo 3)."
    }
}

# Quem escreve código de produto na Task: o dev; e, no perfil executor (v3.47, M2), o Arquiteto com .active-executor.
function Test-CodeWriter {
    if ($script:role -eq 'developer') { return $true }
    return ($script:role -eq 'architect' -and (Test-ExecutorActive $script:projectDir))
}

# G6 — o dev não acrescenta teste ignorado (guards.json → testSkipPatterns).
function Test-G6([object]$ToolInput, [string]$Rel, [string]$Shown) {
    if (-not (Test-CodeWriter) -or -not $Rel) { return }
    if ($Rel -notmatch '(^|/)(tests?|specs?|__tests__)/|(^|/)test_[^/]+$|[._-](test|tests|spec|specs)\.[^/]+$|tests?\.[^/.]+$') { return }
    if ($script:tool -eq 'Edit') { $new = [string]$ToolInput.new_string; $old = [string]$ToolInput.old_string }
    else {
        $new = [string]$ToolInput.content; $old = ''
        $full = Join-Path $script:projectDir $Rel
        if (Test-Path -LiteralPath $full) { $old = [System.IO.File]::ReadAllText($full) }
    }
    foreach ($p in @($cfg.testSkipPatterns)) {
        $pat = [regex]::Escape([string]$p)
        if ([regex]::Matches($new, $pat).Count -gt [regex]::Matches($old, $pat).Count) {
            Deny 'G6' $Shown "a edição acrescenta '$p' em ${Rel}: teste ignorado é gate afrouxado. Não pule o teste — pare e levante 🔺 GAP ao Arquiteto (R7; plano §9)."
        }
    }
}

# G7 — R28: a ferramenta Agent serve só ao operator. v3.52.2 (note.md item 4, C3): o executor de Task (task-runner) conduz a
# Task pelo ciclo do run e dispara só developer, architect, operator e quality-assurance; PO, UX, SM e o próprio executor
# ficam com a sessão que orquestra.
function Test-G7([object]$ToolInput) {
    $target = (([string]$ToolInput.subagent_type) -replace '^.*:', '').ToLowerInvariant()
    $shown = if ($ToolInput.subagent_type) { [string]$ToolInput.subagent_type } else { '(sem subagent_type)' }
    if ($script:role -eq 'task-runner') {
        # v3.66.0 (R36, item H): com o 🔺 GAP aberto da Task (.gap-route, gravado pelo run.ps1 done -Result gap), o pedido que cita
        # essa Task vai só à sequência da causa na matriz (§1a: requisito PO → Arquiteto → dev; tela UX → Arquiteto → dev; cenário
        # QA → dev; desenho, aparência e processo Arquiteto → dev), mais o operator. Libera o PO e o UX do GAP de requisito e de tela
        # (antes, negados ao executor) e barra o que sai da sequência (o GAP técnico levado ao PO, o Arquiteto pulado na tela).
        $gr = Get-GapRoute $script:projectDir
        $gTask = if ($gr) { [string]$gr.task } else { '' }
        if ($gTask -and ([string]$ToolInput.prompt) -match ('(?<![\w-])' + [regex]::Escape($gTask) + '(?![\w-])')) {
            $seqG = @(@($gr.sequence) | ForEach-Object { [string]$_ })
            if ($target -eq 'operator' -or $seqG -contains $target) { return }
            Deny 'G7' $shown "o 🔺 GAP aberto da $gTask (causa $([string]$gr.cause)) vai pela sequência da matriz de impasses: $($seqG -join ' → ') (e o operator, que mede) — $shown está fora dela. Siga o que o run.ps1 done imprimiu; se a causa está errada, rode de novo run.ps1 done -Task $gTask -Result gap -Cause <causa> (roles/scrum-master/process/impasse-matrix.md §1a)."
        }
        if ($target -in 'developer', 'architect', 'operator', 'quality-assurance') { return }
        Deny 'G7' $shown "o executor de Task dispara só developer, architect, operator e quality-assurance (agents/task-runner.md) — $shown fica com a sessão que orquestra. Pare e devolva a linha à sessão (ex.: T-041 🔴 bloqueada: <motivo>)."
    }
    if ($script:role -notin 'architect', 'developer', 'quality-assurance', 'user-experience', 'security-engineer') { return }
    if ($target -ne 'operator') {
        Deny 'G7' $shown "a ferramenta Agent serve só ao operator (R28) — disparar outro papel ($shown) atropela a propriedade dos artefatos. Delegue a execução pesada ao operator; o resto, reporte a quem orquestra."
    }
}

# G7 (v3.57.3, plugin-report do sprint 5 do garden §4 item 15; decisão do stakeholder de 10/11) — o pedido ao operator começa
# com "Chamador: <papel> <ID>", e o papel é quem dispara de fato (a sessão inclusive). A G16 grava esse chamador no
# usage.jsonl; antes, 27 % das instâncias do operator saíam com chamador "?" pelo 5º sprint seguido e não dava para saber se
# delegar ao operator economiza.
function Test-G7Caller([object]$ToolInput) {
    if ((([string]$ToolInput.subagent_type) -replace '^.*:', '').ToLowerInvariant() -ne 'operator') { return }
    $me = if ($script:role) { if ($script:CallerByRole.ContainsKey($script:role)) { $script:CallerByRole[$script:role] } else { $script:role } } else { 'sessão' }
    $pr = [string]$ToolInput.prompt
    $idm = [regex]::Match($pr, '(?<![\w/\\-])(Q-S\d+[a-z]?|T-\d+[a-z]?|F-\d+|B-\d+|S\d+)(?![\w])')
    $want = "Chamador: $me " + $(if ($idm.Success) { $idm.Value } else { '<ID da Task ou do sprint>' })
    $m = [regex]::Match($pr, '(?im)^[ \t>*_-]*Chamador:\**[ \t]*(\S+)')
    if (-not $m.Success) { Deny 'G7' 'operator' "o pedido ao operator começa com a linha ``$want`` (v3.57.3): é ela que diz no consumo quem chamou o operator — no sprint 5 do garden 27 % das instâncias ficaram com chamador '?'. Refaça o Agent com essa linha no início do prompt." }
    $got = Get-CallerToken $m.Groups[1].Value
    if ($got -ne $me) { Deny 'G7' 'operator' "a linha Chamador: do pedido diz '$($m.Groups[1].Value)', mas quem dispara o operator é $me — comece o prompt com ``$want`` (o consumo atribui o operator a quem o chamou)." }
}

# G18 — v3.47 (M3), modo benchmark: guards.json "bench". O experimento roda sem o stakeholder.
#   bench.answers  → JSON { "respostas": [ { "tema", "match" (regex na pergunta+título), "pick" (regex no rótulo da opção) } ] }.
#                    O AskUserQuestion é NEGADO e a resposta volta no motivo: "[bench] resposta do stakeholder: <opção>".
#                    Sem regra que case, vale a opção marcada como recomendada (nunca "Pedir mais contexto"). Tudo vai a
#                    .team-project/benchmark/<bench.arm>/questions.log (tema · origem da resposta · pergunta · resposta).
#   bench.foreground (true) → agente em segundo plano é negado: o claude -p encerra antes da notificação.
#                    v3.52.2: sem efeito — o Agent não tem mais run_in_background (todo agente é assíncrono). O código fica;
#                    o comportamento sob claude -p está a medir (hooks/COVERAGE.md, risco conhecido).
function Test-G18Ask([object]$ToolInput) {
    $answers = Get-BenchAnswers $cfg $script:projectDir $ToolInput              # common.ps1; $null = sem bench ou sem respostas: a G3 segue valendo
    if ($null -eq $answers) { return }
    $reason = Format-BenchAnswers $answers
    Deny 'bench' 'AskUserQuestion' ("$reason. Modo benchmark (guards.json → bench): o stakeholder simulado já respondeu pelo dossiê — trate isto como a decisão dele e siga, sem repetir a pergunta nem pedir mais contexto.")
}
function Test-G18Agent([object]$ToolInput) {
    if ($null -eq $cfg.bench -or $cfg.bench.foreground -ne $true) { return }
    if ($ToolInput.run_in_background -eq $true) {
        $shown = if ($ToolInput.subagent_type) { [string]$ToolInput.subagent_type } else { '(sem subagent_type)' }
        Deny 'bench' $shown 'modo benchmark (guards.json → bench.foreground): dispare o agente em primeiro plano, com run_in_background: false — sob claude -p o processo encerra antes da notificação de agente em segundo plano e a Task fica pela metade. O relógio por Task segue medido pelo burndown.'
    }
}

# G17 — v3.47: o modelo de cada papel é o de .team-project/models.json (stakeholder). Vale para a sessão e para o operator
# disparado por um papel. Sem a chave do papel, nada muda: valem o agente e as exceções do processo (trilha leve, 3ª instância).
function Test-G17([object]$ToolInput) {
    $target = (([string]$ToolInput.subagent_type) -replace '^.*:', '').Trim().ToLowerInvariant()
    if (-not $target) { return }
    $mc = Get-ModelsConfig $script:projectDir
    if ($mc.State -ne 'ok' -or -not $mc.Models.ContainsKey($target)) { return }
    $want = [string]$mc.Models[$target]
    $given = ([string]$ToolInput.model).Trim().ToLowerInvariant()
    $effective = if ($given) { $given } else { Get-AgentDefaultModel $target }
    if ($effective -eq $want) { return }
    $shown = if ($effective) { $effective } else { 'o do agente' }
    Deny 'G17' ([string]$ToolInput.subagent_type) "o modelo de '$target' é '$want' (.team-project/models.json) e o disparo usaria '$shown'. Dispare de novo com model: ""$want"" — a chave vence o modelo do agente e as exceções do processo. Para mudar o modelo, o dono é o stakeholder: edite models.json (ou desligue a G17 em guards.json)."
}

# G8 — matriz de propriedade (hooks/ownership.json, derivado de artifact-ownership.md §1). Primeira regra que casa decide.
function Test-G8([string]$Rel, [string]$Shown) {
    $r = $script:role
    if (-not $r -or $r -eq 'operator' -or -not $Rel) { return }   # operator: G11
    $own = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'ownership.json') -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($null -eq $own.roles.$r) { return }                          # agente fora do time
    # v3.66.0: a regra que casa vem de Find-OwnershipRule (impasse-lib.ps1), a mesma do impasse.ps1 owner.
    $hit = Find-OwnershipRule $Rel -PluginSource:([bool]$script:pluginSource)
    if ($hit) {
        $rule = $hit.Rule
        if (@($rule.writers) -contains $r) { return }
        $who = if (@($rule.writers).Count) { $hit.WriterNames -join ' · ' } else { 'stakeholder / a sessão principal' }
        $row = if ($rule.matriz) { "linha '$($rule.matriz)'" } else { [string]$rule.nota }
        $disp = if (@($rule.writers).Count) { " Peça ao dono: $(Get-AgentDispatchText $script:projectDir ([string]@($rule.writers)[0])) (a sessão dispara; impasse.ps1 owner -Path <arquivo> diz o mesmo)." } else { '' }
        Deny 'G8' $Shown "$Rel não é seu: escreve $who (artifact-ownership.md §1, $row). Quem não é dono lê, cita e pede alteração ao dono — não edita.$disp"
    }
    if ($script:pluginSource) { return }
    $isSource = if (@($cfg.sourceRoots).Count) { Test-GlobMatch $Rel $cfg.sourceRoots } else { $Rel -notmatch '^docs/' }
    if (-not $isSource) { return }
    if ($r -eq 'developer') { return }                                # G9 restringe ao plano
    if ($r -eq 'product-owner' -and $cfg.releaseNotes -and $Rel -eq $cfg.releaseNotes) { return }   # v3.82.0: as novidades da versão são do PO
    if ($r -eq 'architect') {
        if ($null -ne (Get-Marker $script:projectDir '.active-spike')) { return }   # spike declarado pela sessão
        if (Test-ExecutorActive $script:projectDir) { return }                       # v3.47 (M2): perfil executor — a G9 restringe ao plano
        Deny 'G8' $Shown "$Rel é código-fonte: o Arquiteto decide e devolve a resposta a quem pediu — quem escreve é o dev, pelo plano (artifact-ownership.md §1). Para validar um trecho, use uma cópia no scratchpad da sessão (fora do projeto) ou, no sprint, o operator; provar que o teste de regressão falha é o passo 1 do dev. Spike que precisa tocar o código: a sessão grava .team-project/.active-spike antes (roles/architect/README.md §Validar sem escrever no produto). Perfil executor (models.json ""executor"": ""architect""): a sessão grava .team-project/.active-executor antes de disparar o Arquiteto para implementar o plano (sprint-run.md passo 3)."
    }
    Deny 'G8' $Shown "$Rel é código-fonte: escreve o dev, só nos arquivos do Plano de Implementação (artifact-ownership.md §1). Leve a mudança ao Arquiteto, que planeja."
}

# Escopo ativo do dev: .team-project/.active-task → arquivos do plano (Task) ou do mini-plano (trilha fix).
function Get-ActiveScope {
    $p = Join-Path $script:projectDir '.team-project/.active-task'
    if (-not (Test-Path -LiteralPath $p)) { return $null }
    # v3.48: .active-task ilegível derrubava o hook (exceção → falha aberta) e o dev escrevia sem G6/G8/G9.
    try { $a = Get-Content -LiteralPath $p -Raw -Encoding UTF8 | ConvertFrom-Json } catch { $a = $null }
    if ($null -eq $a -or -not $a.id) { return @{ Invalid = $true; Id = ''; Plano = ''; Files = @() } }
    $scope = @{ Id = [string]$a.id; Plano = [string]$a.plano; Files = @(); Moves = @() }
    $plan = Join-Path $script:projectDir $scope.Plano
    if (-not $scope.Plano -or -not (Test-Path -LiteralPath $plan)) { return $scope }
    $text = [System.IO.File]::ReadAllText($plan, (New-Object System.Text.UTF8Encoding($false)))
    $chunks = @()
    if ([string]$a.trilha -eq 'fix') {
        $body = $text
        if ($scope.Id -match '^F-\d+') { $fm = [regex]::Match($text, '(?ms)^## ' + [regex]::Escape($scope.Id) + '\b.*?(?=^## |\z)'); $body = $fm.Value }
        $chunks = @([regex]::Matches($body, '(?m)^\s*-\s*(?:produção|producao|teste):(.*)$') | ForEach-Object { $_.Groups[1].Value })
    } else {
        $m = [regex]::Match($text, '(?s)\*\*Arquivos tocados:\*\*(.*?)(?:\r?\n[ \t]*\r?\n|\r?\n#|\z)')
        if ($m.Success) { $chunks = @($m.Groups[1].Value) }
        # v3.79.0 (D2): "**Movimento:** `<origem>/` → `<destino>/`" — a pasta que a Task move por ferramenta; os dois lados são
        # área dela, como prefixo (a mesma leitura do Get-PlanMoves do lib.ps1).
        foreach ($ml in [regex]::Matches($text, '(?m)^\*\*Movimento:\*\*(.*)$')) {
            foreach ($mp in [regex]::Matches($ml.Groups[1].Value, '`([^`]+)`')) { $x = ((Normalize-PathText $mp.Groups[1].Value.Trim()) -replace '^\./', '').TrimEnd('/'); if ($x) { $scope.Moves += "$x/" } }
        }
    }
    foreach ($c in $chunks) {
        foreach ($t in [regex]::Matches($c, '`([^`]+)`')) { $scope.Files += ((Normalize-PathText $t.Groups[1].Value.Trim()) -replace '^\./', '') }
    }
    return $scope
}

# v3.56.0 (H3): o caminho está ignorado pelo git (git check-ignore -q, a partir da pasta existente mais funda — o repositório
# pode ser uma subpasta do projeto). Arquivo rastreado não conta como ignorado. Sem git, fora de repositório ou erro: $false.
function Test-GitIgnored([string]$ProjectDir, [string]$Rel) {
    if (-not $Rel -or $Rel.StartsWith('.team-project/')) { return $false }
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) { return $false }
    $full = Join-Path $ProjectDir ($Rel -replace '/', '\')
    $dir = Split-Path $full -Parent
    while ($dir -and -not (Test-Path -LiteralPath $dir -PathType Container)) { $dir = Split-Path $dir -Parent }
    if (-not $dir) { return $false }
    try {
        $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
        & git -C $dir check-ignore -q -- $full 2>$null | Out-Null
        $code = $LASTEXITCODE; $ErrorActionPreference = $prev
        return ($code -eq 0)
    } catch { return $false }
}

# G9 — R4 · R8: o dev só escreve no produto o que o escopo ativo lista. Sem escopo ativo, nenhum arquivo de produto.
function Test-G9([string]$Rel, [string]$Shown) {
    if (-not (Test-CodeWriter) -or -not $Rel -or -not $script:teamProject) { return }
    if ($Rel.StartsWith('.team-project/')) { return }                # processo: G8
    $gap = if ($script:role -eq 'architect') { 'Perfil executor: acrescente o arquivo a **Arquivos tocados:** do plano e registre em **Plano corrigido durante a execução:**, depois siga — não escreva fora do plano' } else { 'Pare e levante 🔺 GAP ao Arquiteto' }
    $scope = Get-ActiveScope
    if ($null -eq $scope) {
        Deny 'G9' $Shown "nenhum escopo ativo (.team-project/.active-task ausente): sem plano, sem código (R8). Pare e reporte — quem orquestra grava o escopo antes de disparar o dev."
    }
    if ($scope.Invalid) {
        Deny 'G9' $Shown "escopo ativo ilegível: .team-project/.active-task não é o JSON { ""trilha"": ""sprint"", ""id"": ""<T-ID>"", ""plano"": ""<caminho do plano>"" } (sprint-run.md passo 3; fix-run.md na trilha fix). Pare e reporte — quem orquestra regrava o marcador; sem escopo legível, nenhum arquivo de produto (R8)."
    }
    if ($scope.Files.Count -eq 0) {
        Deny 'G9' $Shown "o plano de $($scope.Id) ($($scope.Plano)) não tem lista de arquivos legível (caminhos entre crases em **Arquivos tocados:** ou em - produção:/- teste:). $gap (R8)."
    }
    if ($scope.Files -contains $Rel) { return }
    foreach ($mv in @($scope.Moves)) { if ($Rel.StartsWith($mv, [System.StringComparison]::OrdinalIgnoreCase)) { return } }   # v3.79.0 (D2): a pasta do **Movimento:**
    # v3.54.1: margem "stub" — teste que já existe e monta um arquivo do plano (o stub da dependência nova). O close exige a
    # linha "- A<k> · stub · `<teste>` · <o que mudou>" em ### Ajustes na margem; sem ela, R7-margem não fecha.
    if (Test-MountingSpec $script:projectDir $Rel $scope.Files) { return }
    # v3.56.0 (H3, sprint 5 do garden #26, #58): saída de build ignorada pelo git (source/dist no .gitignore) não é produto
    # versionado — o dev não podia apagar o APK para forçar o build nem renomear o zip para provar a falha. A G5 (protectedPaths)
    # já rodou antes: segredo ignorado e protegido segue negado. Sem git no projeto, a regra fica como está.
    if (Test-GitIgnored $script:projectDir $Rel) {
        Write-GuardLog $script:projectDir 'G9' $script:hookInput $Shown "G9 liberado (ignorado pelo git): $Rel fora do plano de $($scope.Id), mas é saída não versionada"
        return
    }
    Deny 'G9' $Shown "arquivo fora do plano: $Rel não está na lista de $($scope.Id) ($($scope.Plano)). $gap antes de editar (R4 · R8) — quem orquestra resolve com o Arquiteto, não com o stakeholder (R25)."
}

# G11 — contrato do operator, item 6: escreve só na pasta do próprio job.
function Test-G11([string]$Rel, [string]$Shown) {
    if ($script:role -ne 'operator') { return }
    # v3.48: só o segmento canônico — operator/sprint-1/ escrevia sem aviso e o C1 não achava o job da Task.
    if ($Rel -and $Rel -match '^\.team-project/operator/(\d+|pre-sprint|b-\d+)/[^/]+/.+') { return }
    $hint = if ($Rel -match '^\.team-project/operator/(?:sprint|s)[-_ ]?0*(\d+)/') { " O segmento do sprint é o número: operator/$($Matches[1])/, nunca operator/sprint-$($Matches[1])/." } else { '' }
    Deny 'G11' $Shown "o operator escreve só na pasta do próprio job — .team-project/operator/<n do sprint|pre-sprint|B-nnn>/<job>/ (contrato, item 6).$hint Réplica e rascunho ficam lá dentro; o código do projeto não se toca."
}

# G14 — run sem trava: com .team-project/.active-run (gravado pela sessão no sprint run e no fix run), o que já passou
# pelas guardas e é operacional sai liberado — o harness não pergunta ao stakeholder no meio do run. Comando fora da
# lista é negado com a rota (como a G9: pergunta no meio do run contraria R25), nunca deixado numa pergunta sem resposta.
# v3.55.0: a lista base ($script:runBase), o reparo declarado (Get-RepairCommands) e o casamento por prefixo
# (Test-CommandPrefix) moraram aqui e agora vivem no common.ps1 — o plan.ps1 confere "### Comandos da Task" com os mesmos.
$script:runWriteVerbs = 'set-content', 'add-content', 'out-file', 'new-item', 'clear-content', 'remove-item', 'copy-item', 'move-item'

function Test-UnderTemp([string]$Path) {
    $n = Normalize-PathText $Path
    return $n.StartsWith((Normalize-PathText ([System.IO.Path]::GetTempPath())) + '/') -or $n -match '/appdata/local/temp/'
}

# v3.48: a G14 troca o texto entre aspas por "__q<k>__" antes de partir o comando (separador dentro de aspas não parte);
# o destino de escrita se lê com o texto devolvido — antes o caminho entre aspas virava "" e todo cmdlet de escrita com
# caminho entre aspas era negado.
function Restore-Quoted([string]$Seg) {
    if ($null -eq $script:qmap) { return $Seg }
    return [regex]::Replace($Seg, '"__q(\d+)__"', { param($m) $script:qmap[[int]$m.Groups[1].Value] })
}

# Alvo de escrita resolvido: no projeto (as guardas de escrita já o conferiram) ou no temporário (scratchpad).
function Test-RunTargets([string]$Seg) {
    $targets = @(Get-WriteTargets (Restore-Quoted $Seg) $script:cmdVars)
    if ($targets.Count -eq 0) { return $false }                       # destino em variável: não se resolve
    foreach ($t in $targets) { if (-not (Test-RunPath $t)) { return $false } }
    return $true
}
function Test-RunPath([string]$Target) {
    if (Test-ProviderDrive $Target) { return (Test-SessionDrive $Target) }
    $base = if ($script:hookInput.cwd) { [string]$script:hookInput.cwd } else { $script:projectDir }
    $full = if ([System.IO.Path]::IsPathRooted($Target)) { $Target } else { Join-Path $base $Target }
    return [bool]((Get-RelativePath $script:projectDir $full) -or (Test-UnderTemp $full))
}

# v3.51.4: escrita por .NET ([IO.File]::WriteAllText/AppendAllText…) passa quando TODO destino dela se resolve no projeto
# ou no temporário — o destino já passou pela G5/G8/G9 (Get-WriteTargets o lê). Destino em variável que não se resolve: não.
function Test-NetWrites([string]$Cmd) {
    $calls = [regex]::Matches($Cmd, '\[(?:System\.)?IO\.File\]::(?:WriteAll|AppendAll)\w*\s*\(').Count
    if (-not $calls) { return $true }
    $qs = New-Object System.Collections.ArrayList
    $masked = [regex]::Replace($Cmd, '"[^"]*"|''[^'']*''', { param($m) [void]$qs.Add($m.Value); "$([char]1)$($qs.Count - 1)$([char]1)" })
    $got = 0
    foreach ($nm in [regex]::Matches($masked, '\[(?:System\.)?IO\.File\]::(?:WriteAll\w+|AppendAll\w+)\s*\(\s*(\x01\d+\x01|\$\{?\w+\}?|[^,\s)]+)')) {
        $t = [regex]::Replace($nm.Groups[1].Value, "\x01(\d+)\x01", { param($m) $qs[[int]$m.Groups[1].Value] })
        if ($t -match '^"(.*)"$|^''(.*)''$') { $t = $Matches[1] + $Matches[2] }
        $t = Expand-TempVar $t
        if ($t -match '\$') { $t = [regex]::Replace($t, '\$\{?(\w+)\}?', { param($m) $k = $m.Groups[1].Value.ToLowerInvariant(); if ($script:cmdVars.ContainsKey($k)) { $script:cmdVars[$k] } else { $m.Value } }) }
        if ($t -match '\$' -or -not (Test-RunPath $t)) { return $false }
        $got++
    }
    return ($got -eq $calls)
}

# v3.51.4: script .ps1 que o papel escreveu — no scratchpad (temporário) ou em .team-project/ — roda quando o CONTEÚDO dele
# passaria pela G14 linha a linha e cada destino de escrita dele passa pela G5/G8/G9 (a tabela-ouro do QA e a medição de
# cobertura do operator, note.md item 10). Um nível só: script que chama outro script fica de fora.
# v3.70.4 (garden S9, T-141): a régua de qualidade mexida por fora — as funções que gravam a régua chamadas direto, as
# bibliotecas dela carregadas (dot-source) ou o baseline.json como destino de escrita. A régua só muda pelo portão aprovado,
# pelo fechamento do fix e pelo quality.ps1 -Debt; o QA tentou regravá-la quatro vezes e a G14 negava com "fora da lista".
# Só a CHAMADA (começo de trecho, depois de = ou de &): buscar o nome no código-fonte (Select-String) não é mexer na régua.
$script:g14RulerPattern = '(?im)(^|[;|{(=&])\s*(New-QmBaseline|Save-QmBaseline|Add-QmException|Add-QmAdequacyExceptions|Add-QmGateDebts|Update-QmBaselineOnGate)\b|(^|[\s;{(&])\.\s+["'']?[^;|&\r\n]*quality-(lib|debt)\.ps1'
$script:g14Ruler = $false
function Test-RulerTamper([string]$Text) {
    if ([string]::IsNullOrWhiteSpace($Text)) { return $false }
    if ($Text -match $script:g14RulerPattern) { return $true }
    foreach ($t in @(Get-WriteTargets $Text)) { if ([string]$t -match '(?i)(^|[\\/])quality[\\/]baseline\.json["'']?$') { return $true } }
    return $false
}

function Test-ScriptRun([string]$Seg) {
    if ($script:g14Depth -gt 0) { return $false }
    $s = (Restore-Quoted $Seg).Trim()
    $m = [regex]::Match($s, '^(?i)(?:&\s*)?(?:(?:powershell|pwsh)(?:\.exe)?\s+(?:-(?!file\b)\w+(?:\s+(?!-)[\w.]+)?\s+)*-File\s+)?(?:"([^"]+\.ps1)"|''([^'']+\.ps1)''|([^\s"'']+\.ps1))(\s.*)?$')
    if (-not $m.Success) { return $false }
    if ($s -notmatch '^(?i)(&|powershell|pwsh)' -and $s -notmatch '^(?i)\.{0,2}[\\/]|^[a-z]:[\\/]') { return $false }
    $p = Expand-TempVar ($m.Groups[1].Value + $m.Groups[2].Value + $m.Groups[3].Value)
    if ($p -match '\$') { $p = [regex]::Replace($p, '\$\{?(\w+)\}?', { param($x) $k = $x.Groups[1].Value.ToLowerInvariant(); if ($script:cmdVars.ContainsKey($k)) { $script:cmdVars[$k] } else { $x.Value } }) }
    if ($p -match '\$') { return $false }
    $base = if ($script:hookInput.cwd) { [string]$script:hookInput.cwd } else { $script:projectDir }
    $full = if ([System.IO.Path]::IsPathRooted($p)) { $p } else { Join-Path $base $p }
    $rel = Get-RelativePath $script:projectDir $full
    if (-not ((Test-UnderTemp $full) -or ($rel -and $rel.StartsWith('.team-project/')))) { return $false }
    if (-not (Test-Path -LiteralPath $full -PathType Leaf) -or (Get-Item -LiteralPath $full).Length -gt 65536) { return $false }
    $body = [System.IO.File]::ReadAllText($full, (New-Object System.Text.UTF8Encoding($false)))
    if ($body -match $script:g14Forbidden) { return $false }
    if (Test-RulerTamper $body) { $script:g14Ruler = $true; return $false }   # v3.70.4: a recusa diz o caminho da régua
    foreach ($t in (Get-WriteTargets $body)) {
        if (Test-ProviderDrive $t) { continue }
        $tf = if ([System.IO.Path]::IsPathRooted($t)) { $t } else { Join-Path $base $t }
        $tr = Get-RelativePath $script:projectDir $tf
        if (Test-GuardEnabled $cfg 'G5') { Test-G5 $tr $t }
        if ($t -notmatch '(?i)\.log$') { if (Test-GuardEnabled $cfg 'G8') { Test-G8 $tr $t }; if (Test-GuardEnabled $cfg 'G9') { Test-G9 $tr $t } }
    }
    return (Test-CommandText $body 1)
}

# v3.51.4: cmd /c "<comando>" — a G14 lê o que está dentro (antes negava sempre): cada trecho passa pela lista, e o destino
# de ">" passa pela G5/G8/G9 (log não é produto) e tem de ficar no projeto ou no temporário.
function Test-CmdWrapper([string]$Seg) {
    $m = [regex]::Match($Seg.Trim(), '^(?i)cmd(?:\.exe)?\s+/[ck]\s+"__q(\d+)__"\s*$')
    if (-not $m.Success) { return $null }
    $inner = ([string]$script:qmap[[int]$m.Groups[1].Value]).Trim('"')
    $base = if ($script:hookInput.cwd) { [string]$script:hookInput.cwd } else { $script:projectDir }
    foreach ($t in (Get-WriteTargets $inner)) {
        if (Test-ProviderDrive $t) { return $false }
        $tf = if ([System.IO.Path]::IsPathRooted($t)) { $t } else { Join-Path $base $t }
        $tr = Get-RelativePath $script:projectDir $tf
        if (Test-GuardEnabled $cfg 'G5') { Test-G5 $tr $t }
        if ($t -notmatch '(?i)\.log$') { if (Test-GuardEnabled $cfg 'G8') { Test-G8 $tr $t }; if (Test-GuardEnabled $cfg 'G9') { Test-G9 $tr $t } }
    }
    $saved = $script:qmap
    try {
        $script:qmap = $null
        foreach ($piece in ($inner -split '&&|\|\||&|\|')) { if ($piece.Trim() -and -not (Test-RunSegment $piece $script:g14Allowed)) { return $false } }
        return $true
    } finally { $script:qmap = $saved }
}

# v3.51.2: conferência do próprio plugin (scripts/checks/*.ps1) — sozinha ou como trecho de comando composto
# (Set-Location …; $log = …; powershell -File …), com opção que leva valor (-ExecutionPolicy Bypass). Só vale o script
# dentro da pasta do plugin: antes, qualquer caminho terminado em scripts/checks/*.ps1 passava, inclusive um do projeto.
# v3.53.6 (sprint 5 do garden, item 6): também as formas "& <caminho>\x.ps1 …" e "<caminho>\x.ps1 …" (caminho absoluto ou
# relativo começando por . / \ ou unidade) — o dev chamou "& …\target.ps1 -Target android -Repair" e caiu no Test-ScriptRun,
# que só libera script do scratchpad ou de .team-project/. E $env:CLAUDE_PLUGIN_ROOT no começo do caminho se resolve.
function Test-PluginCheck([string]$Seg) {
    $m = [regex]::Match($Seg.Trim(), '^(?i)(?:(?:&\s*)?(?:powershell|pwsh)(?:\.exe)?\s+(?:-(?!file\b)\w+(?:\s+(?!-)[\w.]+)?\s+)*-File\s+|&\s*|(?=\.{0,2}[\\/]|[a-z]:[\\/]))(?:"([^"]+)"|''([^'']+)''|(\S+))')
    if (-not $m.Success) { return $false }
    $p = Expand-TempVar ($m.Groups[1].Value + $m.Groups[2].Value + $m.Groups[3].Value)
    if ($env:CLAUDE_PLUGIN_ROOT) { $p = [regex]::Replace($p, '^(?i)\$\{?env:CLAUDE_PLUGIN_ROOT\}?', { param($x) $env:CLAUDE_PLUGIN_ROOT.TrimEnd('\', '/') }) }
    # v3.51.4: caminho numa variável do mesmo comando ($acc = '…/scripts/checks/accept.ps1'; powershell -File $acc …).
    if ($p -match '\$' -and $script:cmdVars) { $p = [regex]::Replace($p, '\$\{?(\w+)\}?', { param($x) $k = $x.Groups[1].Value.ToLowerInvariant(); if ($script:cmdVars.ContainsKey($k)) { $script:cmdVars[$k] } else { $x.Value } }) }
    if ($p -match '\$' -or $p -notmatch '(?i)\.ps1$') { return $false }
    try { $full = Normalize-PathText ([System.IO.Path]::GetFullPath($p)) } catch { return $false }
    foreach ($r in @($env:CLAUDE_PLUGIN_ROOT, (Split-Path $PSScriptRoot -Parent))) {
        if ([string]::IsNullOrWhiteSpace($r)) { continue }
        $base = (Normalize-PathText ([System.IO.Path]::GetFullPath($r))).TrimEnd('/') + '/scripts/checks/'
        if ($full.StartsWith($base) -and $full.Substring($base.Length) -notmatch '/') { return $true }
    }
    return $false
}

# v3.64.1 (sprint 6 do projeto piloto, 19/11): o operator chamou "& '<plugin>\3.64.0\accept.ps1'" — sem o scripts\checks\ —, a
# G14 negou com "fora da lista" e a sessão gravou o caminho (com a versão) em runCommands, o que não destrava nada. O script do
# plugin chamado num caminho que não é o das conferências, com um homônimo em <plugin>/scripts/checks/: devolve o caminho certo.
function Get-PluginScriptMisroute([string]$Seg) {
    $m = [regex]::Match($Seg.Trim(), '(?i)(?:"([^"]+\.ps1)"|''([^'']+\.ps1)''|(\S+\.ps1))(?=\s|$)')
    if (-not $m.Success) { return '' }
    $p = $m.Groups[1].Value + $m.Groups[2].Value + $m.Groups[3].Value
    if ($env:CLAUDE_PLUGIN_ROOT) { $p = [regex]::Replace($p, '^(?i)\$\{?env:CLAUDE_PLUGIN_ROOT\}?', { param($x) $env:CLAUDE_PLUGIN_ROOT.TrimEnd('\', '/') }) }
    $name = [System.IO.Path]::GetFileName(($p -replace '/', '\'))
    if (-not $name -or $p -match '\$') { return '' }
    foreach ($r in @($env:CLAUDE_PLUGIN_ROOT, (Split-Path $PSScriptRoot -Parent))) {
        if ([string]::IsNullOrWhiteSpace($r)) { continue }
        $right = Join-Path $r "scripts/checks/$name"
        if (-not (Test-Path -LiteralPath $right -PathType Leaf)) { continue }
        # o nome solto (accept.ps1) ou um caminho que cita a pasta do plugin (ou o cache de plugins) — nunca um script do projeto
        $inPlugin = $false
        try { $full = Normalize-PathText ([System.IO.Path]::GetFullPath($p)); $inPlugin = $full.StartsWith((Normalize-PathText ([System.IO.Path]::GetFullPath($r))).TrimEnd('/') + '/') } catch { }
        if ($inPlugin -or $p -match '(?i)[\\/]plugins[\\/]cache[\\/]' -or $p -eq $name) { return $name }
    }
    return ''
}

# v3.62.2: o detach.ps1 roda um comando do projeto em processo próprio — a G14 confere o comando de DENTRO (-Command "<…>")
# como se ele viesse sozinho; sem isso, o detach seria uma porta para qualquer comando. -Kill sem -Command passa.
function Test-DetachInner([string]$Seg) {
    if ($Seg -match '(?i)(^|\s)-Kill\b' -and $Seg -notmatch '(?i)(^|\s)-Command\b') { return $true }
    $m = [regex]::Match($Seg, '(?i)(?:^|\s)-Command\s+"__q(\d+)__"')
    if (-not $m.Success -or -not $script:qmap -or $script:g14Depth -ge 3) { return $false }
    $q = [string]$script:qmap[[int]$m.Groups[1].Value]
    if ($q.Length -lt 2) { return $false }
    $innerCmd = $q.Substring(1, $q.Length - 2)
    if ($q.StartsWith('"')) { $innerCmd = $innerCmd -replace '`(["`])', '$1' }   # v3.65.9: `" e `` viram o texto que o detach recebe
    $ok = Test-CommandText $innerCmd ($script:g14Depth + 1)
    if (-not $ok -and -not $script:badSegInner) { $script:badSegInner = [string]$script:badSeg }   # a negação cita o trecho de dentro
    return $ok
}

function Test-RunSegment([string]$Seg, [string[]]$Allowed) {
    if (Test-PluginCheck (Restore-Quoted $Seg)) {
        if ((Restore-Quoted $Seg) -match '(?i)[\\/]detach\.ps1\b') { return (Test-DetachInner $Seg) }
        if ($Seg -match '(^|\s)[\d*]?>{1,2}(?!&)\s*[^\s$]') { return (Test-RunTargets $Seg) }   # saída para arquivo
        return $true
    }
    $cw = Test-CmdWrapper $Seg; if ($null -ne $cw) { return $cw }
    if (Test-ScriptRun $Seg) { return $true }
    # v3.53.6 (item 6): "& <script .ps1 entre aspas>" que não é conferência do plugin nem script do papel não passa como
    # "expressão" (o texto entre aspas virava "__q0__" e a regra de expressão o liberava).
    if ((Restore-Quoted $Seg).Trim() -match '^(?i)&\s*(?:"[^"]+\.ps1"|''[^'']+\.ps1'')') { return $false }
    $s = $Seg.Trim()
    # v3.51.4: palavra-chave, atribuição e conversão em cadeia ($pct = if …, [xml]$x = Get-Content …, else) — antes só a
    # primeira de cada saía, e "$pct = if" ou "if" sozinho virava trecho recusado.
    do {
        $prev = $s
        $s = $s -replace '^(?i)(if|elseif|else|foreach|for|while|switch|try|catch|finally|return|do|until|begin|process|end|param)\b\s*', ''
        $s = $s -replace '^(\[[^\]]+\]\s*)+(?=\$)', ''
        $s = $s -replace '^\$[\w:.]+\s*[-+*/]?=\s*', ''
        $s = $s.Trim()
    } while ($s -ne $prev)
    # v3.48: método estático de leitura do .NET — [Math]::Min, [regex]::Replace, [IO.File]::ReadAllText; v3.51.4: [array],
    # [Text.Encoding], [xml], leitura de pasta e escrita por .NET com destino resolvido (Test-NetWrites).
    if ($s -match '^(?i)\[(System\.)?(Math|String|Char|Convert|Int32|Int64|Double|Decimal|DateTime|TimeSpan|Guid|Text\.RegularExpressions\.Regex|Regex|IO\.Path|Linq\.Enumerable|Array|Text\.Encoding|Xml|Xml\.XmlDocument)\]::\w+\s*$') { return $true }
    if ($s -match '^(?i)\[(System\.)?IO\.File\]::(ReadAllText|ReadAllLines|ReadAllBytes|ReadLines|Exists)\s*$') { return $true }
    if ($s -match '^(?i)\[(System\.)?IO\.Directory\]::(Exists|GetFiles|GetDirectories|EnumerateFiles|EnumerateDirectories)\s*$') { return $true }
    if ($s -match '^(?i)\[(System\.)?IO\.File\]::(WriteAll|AppendAll)\w*\s*$') { return [bool]$script:netWriteOk }
    if ($s -match '^(?i)\[(System\.)?Environment\]::(GetEnvironmentVariable|NewLine|CurrentDirectory)\s*$') { return $true }
    $s = $s -replace '^(\[[^\]]+\]\s*)+', '' -replace '^\$[\w:.]+\s*[-+]?=\s*', '' -replace '^&\s*', ''
    $s = $s.Trim()
    if (-not $s -or $s -match '^[\$@''"\-\d\[,!=+*/%<>]' -or $s -match '^\w+\s*=\s') { return $true }   # expressão, não comando
    # Propriedade do resultado entre parênteses — (Get-Content f).Count — é leitura; método chega aqui como __metodo_<nome>.
    # v3.51.4: com o resto dos argumentos do comando de fora — Get-Content (Get-ChildItem x).FullName -Encoding UTF8.
    if ($s -match '^\.[A-Za-z_]\w*(\.[A-Za-z_]\w*)*(\s*\[[^\]]*\])?(\s.*)?$') {
        if ($s -match '(^|\s)[\d*]?>{1,2}(?!&)\s*[^\s$]') { return (Test-RunTargets $s) }
        return $true
    }
    $s = $s -replace '^(?i)git\s+(-C\s+\S+\s+|--no-pager\s+)+', 'git '
    $s = $s -replace '^(?i)(npm|npx)\s+--prefix(?:\s+|=)\S+\s+', '$1 '    # v3.48: npm --prefix source run x = npm run x na pasta

    $low = $s.ToLowerInvariant()
    if ($low -match '^git branch(\s|$)') {                               # listar sim; criar, apagar, renomear, copiar não
        $tok = @($low -split '\s+' | Select-Object -Skip 2)
        if ($tok | Where-Object { $_ -match '^(-[dmcfu]|--(delete|move|copy|force|set-upstream-to|unset-upstream|edit-description|track|no-track|create-reflog)\b)' }) { return $false }
        if ($tok.Count -eq 0 -or ($tok | Where-Object { $_ -match '^(-[arlv]+|--(all|remotes|list|verbose|contains|no-contains|merged|no-merged|show-current|points-at|sort|format)\b)' })) { return $true }
        return $false
    }
    if ($low -match '^[\w.-]+\s+(--version|-version)$') { return $true }   # versão de ferramenta (R26)
    # v3.51.4: função definida no próprio comando — a definição e a chamada passam; o corpo é conferido trecho a trecho.
    if ($low -match '^function\s+[\w-]+$') { return $true }
    # v3.51.4: objeto .NET para ler ou codificar (New-Object Text.UTF8Encoding($false)); COM fica de fora.
    if ($low -match '^new-object\s+(-typename\s+)?(system\.)?(text\.|io\.(stringreader|memorystream)|collections\.|xml\.)' -and $low -notmatch '-comobject') { return $true }
    $verb = ($low -split '\s+')[0]
    if ($script:fnNames -and $script:fnNames -contains $verb) {
        if ($low -match '(^|\s)[\d*]?>{1,2}(?!&)\s*[^\s$]') { return (Test-RunTargets $s) }
        return $true
    }
    # v3.51.4: o operator encerra o processo que ele mesmo deixou preso (accept.ps1 parado) — só pelo número do processo.
    if ($script:role -eq 'operator' -and $low -match '^stop-process\s+(-id\s+)?\d+(\s*,\s*\d+)*(\s+-force)?(\s+-erroraction\s+\w+)?$') { return $true }
    if ($script:runWriteVerbs -contains $verb) { return (Test-RunTargets $s) }
    # v3.53.6 (item 6): a entrada com texto entre aspas (o reparo declarado, por exemplo) casa com o trecho de aspas devolvidas.
    $lowR = (Restore-Quoted $s).ToLowerInvariant()
    foreach ($p in $Allowed) {
        if (Test-CommandPrefix $low $lowR $p) {
            if ($low -match '(^|\s)[\d*]?>{1,2}(?!&)\s*[^\s$]') { return (Test-RunTargets $s) }   # redirecionamento para arquivo
            return $true
        }
    }
    # v3.57.3 (plugin-report do sprint 5 do garden, §3 item 9; decisão do stakeholder de 10/11): depois de um Set-Location para
    # uma pasta DENTRO do projeto, o caminho relativo do trecho vale a partir dela — "Set-Location source; node scripts/x.mjs"
    # é o "node source/scripts/x.mjs" que o runCommands libera. O diretório não persiste entre chamadas da ferramenta, então o
    # script do projeto só rodava com o rótulo da raiz. Nada novo é liberado: só o mesmo comando escrito a partir da pasta.
    if ($script:cwdRel) {
        $alt = ConvertTo-ProjectRooted $lowR $script:cwdRel
        if ($alt -and $alt -ne $lowR) {
            foreach ($p in $Allowed) {
                if (Test-CommandPrefix $alt $alt $p) {
                    if ($low -match '(^|\s)[\d*]?>{1,2}(?!&)\s*[^\s$]') { return (Test-RunTargets $s) }
                    return $true
                }
            }
        }
    }
    return $false
}

# v3.57.3: a pasta (relativa à raiz do projeto) em que o trecho deixa o comando composto — Set-Location/cd/Push-Location para
# uma pasta dentro do projeto; fora dele, na raiz ou sem resolver (variável), $null; Pop-Location volta a $null.
function Get-SegmentLocation([string]$Seg, $Cur) {
    $s = (Restore-Quoted $Seg).Trim()
    if ($s -match '^(?i)(pop-location|popd)\s*$') { return $null }
    $m = [regex]::Match($s, '^(?i)(?:set-location|cd|sl|chdir|push-location|pushd)\s+(?:-(?:literal)?path\s+)?["'']?([^"'';|&]+?)["'']?\s*$')
    if (-not $m.Success) { return $Cur }
    $d = $m.Groups[1].Value.Trim()
    if ($d -match '[$%]') { return $null }
    $base = if ($Cur) { Join-Path $script:projectDir $Cur } else { $script:projectDir }
    $full = if ([System.IO.Path]::IsPathRooted($d)) { $d } else { Join-Path $base $d }
    $rel = Get-RelativePath $script:projectDir $full
    if ($rel) { return $rel.Trim('/') }
    return $null
}
# O trecho (minúsculo) com os caminhos relativos reescritos a partir da raiz: "node scripts/x.mjs" em source → "node source/scripts/x.mjs".
# Só o que parece caminho: com / ou \ (sem unidade nem raiz), ou nome de arquivo com extensão depois do primeiro token.
function ConvertTo-ProjectRooted([string]$Low, [string]$Rel) {
    $pre = ($Rel -replace '\\', '/').Trim('/').ToLowerInvariant() + '/'
    $tk = @($Low -split '\s+' | Where-Object { $_ -ne '' })
    for ($i = 0; $i -lt $tk.Count; $i++) {
        $t = $tk[$i]; $q = ''
        if ($t -match '^(["''])(.*)\1$') { $q = $Matches[1]; $t = $Matches[2] }
        if ($t -match '^[a-z]:|^[\\/]|^-|^\$|^~') { continue }
        $isPath = ($t -match '^[^<>|]+[\\/][^<>|]+$') -or ($i -ge 1 -and $t -match '^[\w.@-]+\.[a-z0-9]{1,5}$')
        if (-not $isPath) { continue }
        $tk[$i] = $q + $pre + (($t -replace '\\', '/') -replace '^\./', '') + $q
    }
    return ($tk -join ' ')
}

# Confere um texto de comando (o da ferramenta ou o de um script do papel) trecho a trecho. Devolve $true/$false e deixa o
# trecho recusado em $script:badSeg. v3.51.4: texto entre aspas duplas com $( … ) vira "__q<k>__" e cada subexpressão um
# trecho próprio — antes o texto inteiro voltava ao comando e "tests=", ":", "brotas" ou "node:" viravam trechos recusados.
function Test-CommandText([string]$Cmd, [int]$Depth = 0) {
    $saved = @{ vars = $script:cmdVars; qmap = $script:qmap; fn = $script:fnNames; net = $script:netWriteOk; depth = $script:g14Depth; cwd = $script:cwdRel }
    try {
        $script:g14Depth = $Depth
        $script:cwdRel = $null   # v3.57.3: a pasta do Set-Location dentro do projeto, trecho a trecho
        $script:cmdVars = Get-CommandVars $Cmd
        # v3.65.9 (garden S6, 19:18): o comando de dentro do detach (-Command "…") herda as variáveis do de fora — entre aspas
        # duplas o PowerShell expande "$root/…" antes de o detach receber o texto.
        if ($Depth -gt 0 -and $saved.vars) { foreach ($k in @($saved.vars.Keys)) { if (-not $script:cmdVars.ContainsKey($k)) { $script:cmdVars[$k] = $saved.vars[$k] } } }
        $script:fnNames = @([regex]::Matches($Cmd, '(?im)\bfunction\s+([\w-]+)') | ForEach-Object { $_.Groups[1].Value.ToLowerInvariant() })
        $script:netWriteOk = Test-NetWrites $Cmd
        $script:qmap = New-Object System.Collections.ArrayList
        # v3.65.9: dentro de aspas duplas, a crase escapa o caractere seguinte (`" não fecha o texto) — o operator passou
        # -Command "powershell -File `"$root/…/quality.ps1`" -Id S6" ao detach e o texto se partia na primeira `".
        $flat = [regex]::Replace($Cmd, '"((?:`[\s\S]|[^"`])*)"|''[^'']*''', { param($m)
            [void]$script:qmap.Add($m.Value); $tok = '"__q' + ($script:qmap.Count - 1) + '__"'
            if (-not ($m.Value.StartsWith('"') -and $m.Groups[1].Value.Contains('$('))) { return $tok }
            $inner = $m.Groups[1].Value; $subs = @(); $i = 0
            # v3.67.3: "$(" sem o ")" que fecha levava $i além do fim e o IndexOf lançava; o hook saía com exit 1 e o comando
            # passava sem G14/G8/G9 (garden, 31/10 a 23/11: dev, operator e Arquiteto). O resto do texto vira o trecho.
            while ($i -lt $inner.Length -and ($i = $inner.IndexOf('$(', $i)) -ge 0) {
                $depthP = 0; $j = $i + 1
                for (; $j -lt $inner.Length; $j++) { if ($inner[$j] -eq '(') { $depthP++ } elseif ($inner[$j] -eq ')') { $depthP--; if ($depthP -eq 0) { break } } }
                $sub = $inner.Substring($i + 2, [Math]::Max(0, $j - $i - 2))
                $sub = [regex]::Replace($sub, '''[^'']*''', { param($q) [void]$script:qmap.Add($q.Value); '"__q' + ($script:qmap.Count - 1) + '__"' })
                $subs += $sub; $i = $j + 1
            }
            return $tok + ' ; ' + ($subs -join ' ; ') + ' ; ' })
        # Chamada de método sobre o resultado — (Get-Item f).Delete() — vira um segmento próprio, que nenhuma lista libera.
        $flat = [regex]::Replace($flat, '\)\s*\.\s*([A-Za-z_]\w*)\s*\(', { param($m) ') ; __metodo_' + $m.Groups[1].Value + ' (' })
        foreach ($seg in ($flat -split '\$\(|;|&&|\|\||\||\r?\n|[{}()]')) {
            if (-not (Test-RunSegment $seg $script:g14Allowed)) { $script:badSeg = (Restore-Quoted $seg).Trim(); return $false }
            $script:cwdRel = Get-SegmentLocation $seg $script:cwdRel
        }
        return $true
    } finally {
        $script:cmdVars = $saved.vars; $script:qmap = $saved.qmap; $script:fnNames = $saved.fn; $script:netWriteOk = $saved.net; $script:g14Depth = $saved.depth; $script:cwdRel = $saved.cwd
    }
}

# v3.51.4: o que a G14 nunca libera, no comando e no conteúdo de script do papel. A escrita por .NET (WriteAll/AppendAll)
# saiu daqui: passa quando o destino se resolve (Test-NetWrites) e a G5/G8/G9 o conferiram.
$script:g14Forbidden = '(?i)--no-verify|\bInvoke-Expression\b|\biex\b|-EncodedCommand|\bStart-Process\b|\[(System\.)?IO\.(File|Directory)\]::(Delete|Move|Copy|Replace|Create\w*)'

# G22 (v3.52, note.md itens 3 e 7) — a sessão que orquestra não espera pagando: com run ativo (sprint ou fix), a sessão
# principal não roda comando em segundo plano nem Start-Sleep. Medido no sunscape-P-r1: 48 esperas da sessão (US$ 3,68), cada
# uma relendo ~300 mil tokens — sondando o delivery/ depois de retomar o dev por SendMessage, ou a saída de um aceite que ela
# mesma rodou em segundo plano. Agente (v3.52.2, note.md item 2): dispare e encerre o turno; o aviso reabre a sessão.
# Comando longo: operator (R28).
function Test-G22([object]$ToolInput) {
    if ($null -eq (Get-Marker $script:projectDir '.active-run')) { return }
    $cmd = [string]$ToolInput.command
    $short = if ($cmd.Length -gt 100) { $cmd.Substring(0, 100) + '…' } else { $cmd }
    if ($ToolInput.run_in_background -eq $true) {
        Deny 'G22' $short "comando em segundo plano pela sessão durante o run ($short): a sessão passaria a sondar a saída, e cada sondagem relê o contexto inteiro dela. Comando longo (aceite, lote, build, verificação) vai ao operator (R28) — dispare e encerre o turno; o aviso reabre a sessão. Conferência curta, em primeiro plano."
    }
    if ($cmd -match '(?i)\bStart-Sleep\b|\bsleep\s+\d|\btimeout\s+/t\b') {
        Deny 'G22' $short "espera da sessão durante o run ($short): cada espera relê o contexto inteiro da sessão. Agente: dispare e encerre o turno; o aviso reabre a sessão (retomada: instância nova com o cartão de passagem) — não retome por SendMessage para depois sondar o disco. Alvo: target.ps1 -Target <alvo> -Repair espera sozinho. Comando longo: operator (R28)."
    }
}

# G23 (v3.53.1, plugin-report do sprint 4 do garden, item 15) — teto de contexto por instância do dev: com run ativo, o dev
# cuja última chamada passou de guards.json → devContextCap (padrão 100 mil; 0 desliga) não roda mais comando nem escreve
# código; só grava o ponto de retomada no delivery/ (ou no bloco de fix) e volta. Medido: 6 instâncias de dev com 61 a 159
# chamadas, pico até 242 mil, 34 % do US$ dos subagentes — cada chamada relia o contexto acumulado (≈ 107 mil de cache por
# chamada na de 157). Instância nova parte de ≈ 18 mil com o cartão. No Haiku 5.5, acima de 100 mil de prompt o preço é 5×.
function Test-G23([object]$ToolInput) {
    if ($script:role -ne 'developer' -or [int]$cfg.devContextCap -le 0) { return }
    if ($null -eq (Get-Marker $script:projectDir '.active-run')) { return }
    if ($script:tool -match '^(Edit|Write)$') {
        $rel = Get-RelativePath $script:projectDir ([string]$ToolInput.file_path)
        if ($rel -and $rel -match '^\.team-project/(sprints/[^/]+/delivery/|fixes/b-\d+/)') { return }   # o ponto de retomada
    }
    $ctx = Get-LastContext (Get-AgentTranscript $script:hookInput)
    if ($ctx -lt [int]$cfg.devContextCap) { return }
    $k = [int][Math]::Round($ctx / 1000); $cap = [int][Math]::Round([int]$cfg.devContextCap / 1000)
    Deny 'G23' "$k mil" "teto de contexto desta instância do dev ($k mil, teto $cap mil — guards.json → devContextCap): cada chamada a mais relê todo o contexto acumulado. Não rode mais comando nem edite código nesta instância. Grave AGORA, com o Write ou o Edit, a seção nova no fim do seu delivery/<T-ID>.md (no fix, o relatório do bloco) com ### Parei no passo — o que já está provado (com a saída), o que falta, os próximos comandos e o estado do alvo — e volte com 'TETO' na primeira linha. O executor abre instância nova (run.ps1 done -Result teto), que segue desse ponto pelo cartão."
}

# v3.57.2 (note.md item 20, ocorrências 1, 11 e 15 do sprint 5 do garden): o "núcleo" de cada comando de suíte e de cobertura
# declarado em guards.json (verify.suite, verify.coverage, quality.coverage): os primeiros tokens de cada trecho, sem o
# Set-Location e sem argumentos — "npm run test:cobertura:suite", "npm run gate:cobertura". Um núcleo igual ao do
# verify.focused não entra (não daria para separar o teste focado da suíte). @( @('npm','run','x'), … ).
function Get-SuiteCores([string]$ProjectDir) {
    $g = Join-Path $ProjectDir '.team-project/guards.json'
    if (-not (Test-Path -LiteralPath $g)) { return @() }
    $j = $null; try { $j = [System.IO.File]::ReadAllText($g) | ConvertFrom-Json } catch { return @() }
    $coreOf = { param([string]$c) @(($c -split ';|&&') | ForEach-Object { $_.Trim() } | Where-Object { $_ -and $_ -notmatch '^(?i)(Set-Location|cd|pushd|\$env:|\[Environment\])\b' } | ForEach-Object {
        $tk = @(($_ -split '\s+') | Where-Object { $_ }); $o = @(); foreach ($x in $tk) { if ($x -like '-*' -or $x -match '[{}"'']' -or $o.Count -ge 3) { break }; $o += $x.ToLowerInvariant() }; ,$o }) }
    $vals = { param($v) @(foreach ($x in @($v)) { if ($x -is [string]) { $x } elseif ($x -and $x.PSObject.Properties['command']) { [string]$x.command } }) }
    $src = @(); $foc = @()
    if ($j.PSObject.Properties['verify'] -and $j.verify) {
        foreach ($k in 'suite', 'coverage') { if ($j.verify.PSObject.Properties[$k]) { $src += & $vals $j.verify.$k } }
        if ($j.verify.PSObject.Properties['focused']) { $foc += & $vals $j.verify.focused }
    }
    if ($j.PSObject.Properties['quality'] -and $j.quality -and $j.quality.PSObject.Properties['coverage']) { $src += & $vals $j.quality.coverage }
    $focK = @($foc | ForEach-Object { & $coreOf $_ } | ForEach-Object { $_ -join ' ' })
    return ,@($src | ForEach-Object { & $coreOf $_ } | Where-Object { $_.Count -ge 2 -and $focK -notcontains ($_ -join ' ') })
}
# O trecho do comando que começa por um núcleo de suíte/cobertura ($null se nenhum).
function Find-SuiteSegment([string]$Cmd, $Cores) {
    foreach ($seg in @(($Cmd -split ';|&&|\|\|') | ForEach-Object { $_.Trim() } | Where-Object { $_ })) {
        $tk = @(($seg -replace '^&\s*', '' -split '\s+') | Where-Object { $_ } | ForEach-Object { $_.ToLowerInvariant() })
        foreach ($c in @($Cores)) { if ($tk.Count -ge $c.Count -and (($tk[0..($c.Count - 1)]) -join ' ') -eq ($c -join ' ')) { return $seg } }
    }
    return $null
}

function Test-G14([object]$ToolInput) {
    if ($null -eq (Get-Marker $script:projectDir '.active-run')) { return $false }
    if ($script:tool -match '^(Edit|Write)$') {
        $path = [string]$ToolInput.file_path
        # v3.57.2 (note.md item 23, decisão do stakeholder de 09/11: contexto enxuto): plano que já existe muda por delta. No sprint
        # 5 do garden o Arquiteto (Opus) foi 69 % do custo dos subagentes, e planos foram refeitos inteiros (T-071 ×5, T-074 ×3,
        # T-077 ×3) — cada Write regrava e relê o plano todo. Durante o run, o Arquiteto edita o trecho que a decisão muda (Edit);
        # o Write fica para o plano novo (ou o pequeno, até 2 KB).
        if ($script:tool -eq 'Write' -and $script:role -eq 'architect') {
            $relP = Get-RelativePath $script:projectDir $path
            if ($relP -and $relP -match '^\.team-project/sprints/[^/]+/plan/[^/]+\.md$' -and (Test-Path -LiteralPath $path -PathType Leaf) -and (Get-Item -LiteralPath $path).Length -gt 2048) {
                Deny 'G14' $relP "plano que já existe regravado inteiro ($relP): durante o run, a mudança no plano é por delta — use o Edit no trecho que a decisão muda (o passo, a premissa, o teste ou o arquivo superado), sem reescrever o resto. No sprint 5 do garden, planos refeitos inteiros (T-071 cinco vezes) estavam entre os maiores custos do Arquiteto."
            }
        }
        if ((Get-RelativePath $script:projectDir $path) -or (Test-UnderTemp $path)) { return $true }
        Deny 'G14' $path "escrita fora do projeto durante o run ($path). Rascunho vai no scratchpad da sessão; o resto, reporte a quem orquestra."
    }
    $cmd = [string]$ToolInput.command
    if ([string]::IsNullOrWhiteSpace($cmd)) { return $false }
    # Comando em segundo plano: o Claude Code o ENCERRA quando o papel dá a resposta final, sem aviso (v3.62.2: vale também
    # para o operator, que antes podia — garden, Q-S6d). Comando longo roda em processo próprio pelo detach.ps1 (ou pelo verify).
    if ($ToolInput.run_in_background -eq $true) {
        Deny 'G14' 'run_in_background' "comando em segundo plano durante o run: o Claude Code o encerra quando você der a resposta final, e nenhum aviso vem. Rode em primeiro plano com timeout. Comando que pode passar de ~2 min: ``powershell -NoProfile -File `"`${CLAUDE_PLUGIN_ROOT}/scripts/checks/detach.ps1`" -Dir <pasta do job> -Command `"<comando>`"`` — roda em processo próprio; exit 3 = ainda rodando: rode o MESMO comando de novo, no mesmo turno. Suíte, cobertura e build da Task: verify.ps1 (já roda assim)."
    }
    # v3.62.2: o detach.ps1 passa pela conferência dos trechos (abaixo), que lê o comando de dentro — não pelo atalho das conferências.
    $isDetach = $cmd -match '(?i)[\\/]scripts[\\/]checks[\\/]detach\.ps1\b'
    # Conferências C1–C4 (scripts/checks/*.ps1); v3.48: com 2>&1, *> arquivo ou | Out-String no fim (a regex excluía "&").
    # v3.51.2: só o script dentro da pasta do plugin (Test-PluginCheck); composto com ele passa pelos trechos, abaixo.
    if (-not $isDetach -and $cmd -match '^\s*(?i)(powershell|pwsh)(\.exe)?\s+(-\w+\s+)*-File\s+"?[^";|&]*[\\/]scripts[\\/]checks[\\/][\w-]+\.ps1"?([^;|&]|[*\d]?>&1)*(\|\s*Out-String\s*)?$' -and (Test-PluginCheck $cmd)) { return $true }
    # v3.57.2 (note.md item 20): a suíte e a cobertura do projeto só pelo verify.ps1 para o dev e o executor. No sprint 5 do
    # garden o dev rodou "npm run test:cobertura:suite" direto (liberado pelo runCommands): sem verify.lock, o done, o start e o
    # next não viram a espera — 3 devs e 3 suítes completas ao mesmo tempo na Q-S5b, Chrome órfão, resumo de cobertura
    # sobrescrito, 391 rodadas vazias do executor. O verify tem trava única por Task, retoma do ponto e é o que a espera enxerga.
    if ($script:role -in 'developer', 'task-runner') {
        # v3.62.2: o comando de dentro do detach.ps1 também — a suíte por ele escaparia da trava única do verify.
        $suiteScan = $cmd
        if ($isDetach) { $im = [regex]::Match($cmd, '(?i)-Command\s+(?:"([^"]*)"|''([^'']*)'')'); if ($im.Success) { $suiteScan = $cmd + ' ; ' + $im.Groups[1].Value + $im.Groups[2].Value } }
        $sseg = Find-SuiteSegment $suiteScan (Get-SuiteCores $script:projectDir)
        if ($sseg) {
            $sshow = if ($sseg.Length -gt 80) { $sseg.Substring(0, 80) + '…' } else { $sseg }
            Deny 'G14' $sshow "suíte ou cobertura do projeto fora do verify.ps1 (``$sshow``): rodada assim, o next, o start e o done não veem a espera e disparam outro dev — no sprint 5 do garden foram 3 suítes completas ao mesmo tempo na mesma Task. Rode ``powershell -NoProfile -File `"`${CLAUDE_PLUGIN_ROOT}/scripts/checks/verify.ps1`" -Task <ID> -Mode full`` (trava única, retoma do ponto, a espera enxerga) — ou ``-Mode focused -Tests <arquivos>`` para os testes do bloco. Ele roda em processo próprio: exit 3 = ainda rodando, rode o MESMO comando de novo no mesmo turno (nunca encerre o turno para esperar)."
        }
    }
    $why = 'fora da lista operacional do run'
    $rulerWhy = "régua de qualidade mexida por fora — a régua (.team-project/quality/baseline.json) só muda pelo portão aprovado, pelo fechamento do fix ou por ``powershell -NoProfile -File `"`${CLAUDE_PLUGIN_ROOT}/scripts/checks/quality.ps1`" -Debt DT-<n> -Rule Q<n> -Path <arquivo, módulo, ciclo 'a ↔ b', aresta 'a → b' ou par 'a ⇄ b'>``. Achado antigo, fora do diff da Task: registre como achado da régua; o PO decide o DT e o -Debt grava a exceção (Q1, Q6 e Q25–Q28 a leem, v3.70.4). Não regrave a régua"
    $fm = [regex]::Match($cmd, $script:g14Forbidden)
    if (Test-RulerTamper $cmd) { $why = $rulerWhy }
    elseif ($fm.Success) {
        $hint = if ($fm.Value -match '(?i)IO\.(File|Directory)') { ' — para gravar arquivo use o Edit/Write ou [IO.File]::WriteAllText(<caminho resolvido>, …); apagar, mover e copiar vão pelo cmdlet (Remove-Item, Move-Item, Copy-Item) com o caminho literal' } else { '' }
        $why = "construção que a G14 não libera (``$($fm.Value)``)$hint"
    }
    else {
        $script:g14Allowed = @($script:runBase) + @($cfg.runCommands) + @(Get-RepairCommands $script:projectDir)
        $script:badSeg = ''; $script:badSegInner = ''; $script:g14Ruler = $false
        if (Test-CommandText $cmd 0) { return $true }
        $badSeg = if ($script:badSegInner) { [string]$script:badSegInner } else { [string]$script:badSeg }
        if ($script:g14Ruler) { $why = $rulerWhy }   # v3.70.4: o script do papel que mexe na régua
        else {
        # projeto sem runCommands: o harness decide, como antes — EXCETO as esperas e os atalhos que a G14 nega com rota
        # (v3.65.0, A1-03: o COVERAGE, o roteiro do dev e o do watcher dizem que a G14 nega Start-Sleep com a rota; sem
        # runCommands o comando caía no pedido de permissão do harness, que é a trava que a G14 existe para evitar).
        $misroute = Get-PluginScriptMisroute (Restore-Quoted $badSeg)   # v3.64.1: antes do corte
        # v3.65.0: o script do plugin no caminho errado também — sem runCommands, ia ao harness sem o caminho certo.
        if (@($cfg.runCommands).Count -eq 0 -and -not $misroute -and $badSeg -notmatch '^(?i)(start-sleep|wait-process|robocopy|xcopy|(\S*[\\/])?adb(\.exe)?)\b') { return $false }
        # v3.53.6 (item 6): também nas formas "& <caminho>" e "<caminho>" direto.
        $plugCheck = ($badSeg -match '(?i)[\\/]scripts[\\/]checks[\\/][\w-]+\.ps1') -and ($badSeg -match '^(?i)(&|powershell|pwsh|["'']?(\.{0,2}[\\/]|[a-z]:[\\/]))')   # antes do corte
        $isPs1 = $badSeg -match '(?i)\.ps1\b'                            # v3.64.1: antes do corte (o caminho longo perdia o .ps1)
        if ($badSeg.Length -gt 80) { $badSeg = $badSeg.Substring(0, 80) + '…' }
        # v3.52.3 (note.md item 3): a ferramenta move para segundo plano o comando que passa de 600 s, e o aviso de conclusão
        # CHEGA ao papel — negado o sono, o dev do garden passou a sondar o log (Get-Date + Get-Content a cada ~5 s, 51 chamadas).
        if ($badSeg -match '^(?i)(start-sleep|wait-process)\b') { $why = "espera com $(($badSeg -split '\s')[0]) durante o run (``$badSeg``) — o papel fica parado consumindo contexto. Comando longo: o verify.ps1 e o detach.ps1 o rodam em processo próprio e voltam com exit 3 enquanto ele roda — rode o MESMO comando de novo, no mesmo turno, sem espera à mão (v3.62.2: o Claude Code encerra o comando que moveu para segundo plano quando o papel dá a resposta final, e o aviso não vem). Esperar o alvo (emulador, servidor): ``target.ps1 -Target <alvo> -Repair``, que espera ele ficar pronto. O accept.ps1 volta com exit 3 (parcial) e continua do ponto na chamada seguinte" }
        elseif ($badSeg -match '^(?i)(\S*[\\/])?adb(\.exe)?\b') { $why = "``adb`` direto (``$badSeg``) — o alvo se confere e se repara pelo ``target.ps1 -Target android`` (com ``-Repair`` reinicia e espera o emulador; ``-StopApp`` fecha o app e ``-RestartApp`` fecha e abre do zero — v3.68.1, no lugar de ``am force-stop``), e os cenários rodam pelo ``accept.ps1``; inspeção da tela é do operator pela pasta do job" }
        elseif ($badSeg -match '^(?i)(robocopy|xcopy)\b') { $why = "cópia em massa (``$badSeg``) — réplica do projeto para medir ou provar é trabalho do operator, na pasta do job (R28)" }
        elseif ($badSeg -match '^(?i)cmd(\.exe)?\s+/[ck]\b') { $why = "``cmd /c`` (``$badSeg``) — a G14 lê o comando de dentro quando ele vem entre aspas duplas (cmd /c ""<comando> > <log>""); o trecho de dentro não está na lista ou o destino não se resolve no projeto" }
        elseif ($misroute) { $why = "caminho errado do script do plugin (``$badSeg``) — o $misroute fica em ``scripts/checks/``: rode ``& `"`${CLAUDE_PLUGIN_ROOT}/scripts/checks/$misroute`" …`` (ou ``powershell -File`` com o mesmo caminho), que a G14 já libera. Não peça run allow: script do plugin não vai a runCommands (v3.64.1)" }
        elseif ($plugCheck) { $why = "script de conferência fora da pasta do plugin (``$badSeg``) — só os de `${CLAUDE_PLUGIN_ROOT}/scripts/checks/ passam; use o caminho que o roteiro cita" }
        elseif ($badSeg -match '(?i)-ExecutionPolicy\b') { $why = "``-ExecutionPolicy`` (``$badSeg``) — a opção só passa na forma ``powershell -File `${CLAUDE_PLUGIN_ROOT}/scripts/checks/<script>.ps1``, e esses scripts já rodam os comandos do projeto com Bypass por dentro (verify.ps1, accept.ps1, target.ps1, run.ps1: não repita a opção). Script do próprio papel, no scratchpad ou em .team-project/: rode ``powershell -File <script>`` sem ``-ExecutionPolicy``. Comando longo vai ao operator (R28); o que falta na lista volta à sessão como '<ID> 🔺 comando: <prefixo>'" }
        elseif ($isPs1) { $why = "script (``$badSeg``) — passa o script que o próprio papel gravou no scratchpad ou em .team-project/, quando cada linha dele passaria pela G14 e cada destino de escrita é dele; o trecho do script que não passaria é o motivo — rode-o sozinho para ver" }
        elseif ($badSeg -match '^__metodo_(\w+)') { $why = "fora da lista operacional do run — chamada de método .$($Matches[1])() sobre o resultado de um comando; a G14 só libera propriedade (.Count, .Length, .Lines) — para escrever ou apagar, use o cmdlet" }
        else { $why = "fora da lista operacional do run — o trecho recusado é ``$badSeg``" + $(if ($badSeg -ne $cmd.Trim()) { ' (os outros trechos do comando composto passaram; rode esse trecho sozinho ou troque a forma)' } else { '' }) }
        }
    }
    $short = if ($cmd.Length -gt 120) { $cmd.Substring(0, 120) + '…' } else { $cmd }
    if ($why -eq $rulerWhy) { Deny 'G14' $short "comando com $why ($short)." }
    Deny 'G14' $short "comando $why ($short). Durante o run, o harness não pode parar para perguntar ao stakeholder: rode comandos simples, um por chamada, da lista (hooks/COVERAGE.md G14 + guards.json → runCommands). Comando de build/teste/lint do projeto que escapou da declaração do plano ('### Comandos da Task') e falta na lista: devolva à sessão a linha '<ID> 🔺 comando: <prefixo do comando>' — a sessão abre o mesmo formulário único do run.ps1 next (v3.55.0) e, liberado, o run.ps1 allow grava o prefixo em runCommands; dev → termine o turno com essa linha, sem 🔺 GAP de desenho. Instalação, rede, push ou destrutivo não entram no run: bloqueio da Task (degrau 1)."
}

# v3.78.1: a conferência do plano (regra 32, Get-PlanCommandGaps da lib.ps1) lê o comando por ESTA função — a mesma
# Test-CommandText da G14, no projeto e no papel do dev. Devolve os trechos que a lista não libera (vazio = a G14 o deixa
# passar). Antes a conferência tinha um corte próprio dos trechos e levava ao stakeholder o que a G14 já libera (garden S9:
# o quality.ps1 do plugin na T-144, com o "run.ps1 allow" recusando gravá-lo — laço de formulários; o "(Get-Content … |
# ConvertFrom-Json).duplicates" da T-187 gravado como "(Get-Content" e "ConvertFrom-Json).duplicates" no runCommands).
# Cada trecho recusado entra como liberado na volta seguinte, até a G14 passar o comando todo ou repetir o mesmo trecho.
function Get-RunListMisses([string]$ProjectDir, [string]$Cmd, [string]$Role = 'developer') {
    $keep = @{ dir = $script:projectDir; role = $script:role; allowed = $script:g14Allowed }
    $cfg = Get-GuardConfig $ProjectDir   # local: os ajudantes da G14 o leem pela cadeia de chamadas
    $miss = @(); $extra = @()
    try {
        $script:projectDir = $ProjectDir; $script:role = $Role
        for ($i = 0; $i -lt 12; $i++) {
            $script:g14Allowed = @($script:runBase) + @($cfg.runCommands) + @(Get-RepairCommands $ProjectDir) + $extra
            $script:badSeg = ''; $script:badSegInner = ''
            $ok = $false; $b = ''
            try { $ok = Test-CommandText $Cmd 0; $b = if ($script:badSegInner) { [string]$script:badSegInner } else { [string]$script:badSeg } }
            catch { $b = $Cmd }   # escrita que a G5/G8/G9 negariam: o comando inteiro fica de fora
            if ($ok) { break }
            $b = ($b.Trim() -replace '\s+', ' ')
            if (-not $b) { $b = $Cmd.Trim() }
            if ($miss -contains $b) { break }
            $miss += $b; $extra += $b
        }
    } finally { $script:projectDir = $keep.dir; $script:role = $keep.role; $script:g14Allowed = $keep.allowed }
    return $miss
}

if ($script:PreToolAsLibrary) { return }   # v3.78.1: carregado como biblioteca — só as funções

try {
    $script:hookInput = Read-HookInput
    if ($null -eq $script:hookInput) { exit 0 }
    $script:projectDir = Get-ProjectDir $script:hookInput
    $cfg = Get-GuardConfig $script:projectDir
    $tool = [string]$script:hookInput.tool_name
    $script:tool = $tool
    $ti = $script:hookInput.tool_input
    $script:role = Get-AgentRole $script:hookInput
    $script:teamProject = Test-Path -LiteralPath (Join-Path $script:projectDir '.team-project')
    $script:pluginSource = Test-PluginSource $script:projectDir
    $phase2 = $script:role -and ($script:teamProject -or $script:pluginSource)   # sessão principal e projeto sem o time: fora
    $allow = $false

    switch -Regex ($tool) {
        '^(PowerShell|Bash)$'   {
            if (Test-GuardEnabled $cfg 'G1') { Test-G1 $ti }   # G1 vale sem guards.json (D5)
            if (-not $script:role -and $script:teamProject -and (Test-GuardEnabled $cfg 'G22')) { Test-G22 $ti }   # só a sessão principal
            if ($script:teamProject -and (Test-GuardEnabled $cfg 'G23')) { Test-G23 $ti }   # v3.53.1: só o dev
            if (-not $script:role -and $script:teamProject) { Set-RunSession $ti }   # v3.58.3 (G24): quem roda o next conduz o run
            if ($phase2) {
                $base = if ($script:hookInput.cwd) { [string]$script:hookInput.cwd } else { $script:projectDir }
                foreach ($t in (Get-WriteTargets ([string]$ti.command))) {
                    if (Test-ProviderDrive $t) { continue }                        # Env:X, HKCU:… — não é arquivo (G9 negava Env:)
                    $full = if ([System.IO.Path]::IsPathRooted($t)) { $t } else { Join-Path $base $t }
                    $rel = Get-RelativePath $script:projectDir $full
                    $isLog = $t -match '(?i)\.log$'                                # log redirecionado (R28) não é produto
                    if (Test-GuardEnabled $cfg 'G5') { Test-G5 $rel $t }
                    if ((Test-GuardEnabled $cfg 'G8') -and -not $isLog) { Test-G8 $rel $t }
                    if ((Test-GuardEnabled $cfg 'G9') -and -not $isLog) { Test-G9 $rel $t }
                }
            }
        }
        '^(Edit|Write)$'        {
            if (Test-GuardEnabled $cfg 'G2') { Test-G2 $ti }
            if ($script:teamProject -and (Test-GuardEnabled $cfg 'G23')) { Test-G23 $ti }   # v3.53.1: só o dev; o delivery/ passa
            if ($phase2) {
                $path = [string]$ti.file_path
                $rel = Get-RelativePath $script:projectDir $path
                if (Test-GuardEnabled $cfg 'G11') { Test-G11 $rel $path }
                if (Test-GuardEnabled $cfg 'G5')  { Test-G5 $rel $path }
                if (Test-GuardEnabled $cfg 'G6')  { Test-G6 $ti $rel $path }
                if (Test-GuardEnabled $cfg 'G8')  { Test-G8 $rel $path }
                if (Test-GuardEnabled $cfg 'G9')  { Test-G9 $rel $path }
            }
        }
        '^AskUserQuestion$'     {
            if ($script:teamProject -and (Test-GuardEnabled $cfg 'G18')) { Test-G18Ask $ti }   # modo benchmark responde antes da G3
            if ($script:teamProject -and (Test-GuardEnabled $cfg 'G24')) { Test-G24 $ti }     # v3.58.3: rota antes da forma
            if (Test-GuardEnabled $cfg 'G3') { Test-G3 $ti }
        }
        '^Agent$'               {
            if ($script:teamProject -and (Test-GuardEnabled $cfg 'G18')) { Test-G18Agent $ti }
            if ($phase2 -and (Test-GuardEnabled $cfg 'G7')) { Test-G7 $ti }
            if ($script:teamProject -and (Test-GuardEnabled $cfg 'G7')) { Test-G7Caller $ti }   # v3.57.3: a sessão também
            if ($script:teamProject -and (Test-GuardEnabled $cfg 'G17')) { Test-G17 $ti }   # vale também para a sessão principal
            # v3.51 (G20): agente disparado fica registrado até voltar, sem depender do .active-run (gravado na mesma resposta,
            # chegava depois — garden item 5). O kanban.md mostra todos em "## Agora". v3.52.2 (note.md itens 2-4): TODO Agent em
            # projeto com o time — da sessão e de papel (o executor de Task e os filhos dele, para a retomada) —, com a sessão
            # (session_id) e quem disparou (parent = agent_id do papel; '' = sessão principal). Sem "bg": todo agente é assíncrono.
            if ($script:teamProject -and $ti.subagent_type) {
                $desc = ([string]$ti.description + ' ' + $(if ($ti.prompt) { ([string]$ti.prompt).Substring(0, [Math]::Min(400, ([string]$ti.prompt).Length)) } else { '' })).Trim()
                $parent = if ($script:role) { [string]$script:hookInput.agent_id } else { '' }
                Add-ActiveAgent $script:projectDir ([string]$ti.subagent_type) $desc ([string]$script:hookInput.session_id) $parent
            }
        }
        '^SendMessage$'         {
            if ($script:teamProject -and (Test-GuardEnabled $cfg 'G19')) { Test-G19 $ti }
        }
    }

    # G14 — depois de todas as negações: só papel do time, em projeto com o time, com run ativo.
    if ($phase2 -and $script:teamProject -and $tool -match '^(PowerShell|Bash|Edit|Write)$' -and (Test-GuardEnabled $cfg 'G14')) {
        $allow = Test-G14 $ti
    }

    # Sonda (guards.json "probe": true): agent_type recebido e tempo do script — verifica a fase 2 e mede o custo do hook.
    if ($cfg.probe) {
        $agent = if ($script:hookInput.agent_type) { [string]$script:hookInput.agent_type } else { '(ausente)' }
        Write-GuardLog $script:projectDir 'probe' $script:hookInput '' ("agent_type=$agent; agent_id=" + [string]$script:hookInput.agent_id + "; script_ms=" + $sw.ElapsedMilliseconds + $(if ($allow) { '; G14 allow' } else { '' }))
    }
    # v3.51.4: a última ação do subagente vai ao .active-agents e ao "## Agora" do kanban.md (sinal de vida, note.md item 15).
    if ($script:role -and $script:teamProject) {
        $act = switch -Regex ($tool) { '^(PowerShell|Bash)$' { [string]$ti.command } '^(Edit|Write)$' { "$tool $(Split-Path ([string]$ti.file_path) -Leaf)" } default { $tool } }
        try { Update-ActiveAgent $script:projectDir ([string]$script:hookInput.agent_id) ([string]$script:hookInput.agent_type) $act ([string]$script:hookInput.session_id) } catch { }
    }
    if ($allow) { Write-Allow 'operação do run, já conferida pelas guardas (.team-project/.active-run)' }
    exit 0
} catch {
    try { Write-GuardLog $script:projectDir 'erro' $script:hookInput 'pre-tool.ps1' $_.Exception.Message } catch { }
    exit 1
}
