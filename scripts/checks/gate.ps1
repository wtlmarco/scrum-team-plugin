# Portão do QA por marcos (v3.63.0) — o passo 3 do run.ps1 next, carregado por ele (usa as variáveis e funções do run.ps1:
# $Root, $S, $n, $tasks, $E, $plugin, $todoMk, Out, Say, Get-AgentLine, Get-VerdictOf, Test-PoDebt, Add-RunLog).
# Origem: sprint 6 do projeto piloto (15–17/11/2026) — 3 rodadas reprovadas, quase todas por ambiente; cada rodada refez a
# qualidade inteira e os 49 cenários; o validation.md citava prova que a rodada seguinte apagou.
#   A · o accept que parou no ambiente não é medição: reparo e repetição (-Resume); a 2ª vez, ou a configuração do alvo, vai
#       ao stakeholder — nunca ao QA, a uma Q-S<n> ou ao Arquiteto.
#   C · cada frente tem base: a árvore de produção (sem teste nem quality.toolingPaths) e o conjunto de cenários.
#   D · a rodada nova mede só o que venceu e o QA julga só as frentes vencidas e os achados abertos.
#   E/F · validation.md com a tabela de achados (ID S<n>-F<k>, Cause, State); a causa decide o dono, na ordem fixa
#       requirement → screen → design → scenario → code. Sem a tabela, o caminho de antes (Q-S<n> pelos "Volta para: dev").
#   H · a prova que o QA julga é copiada para sprints/<n>/proof/S<n>/round-<k>/ antes de cada rodada.
# v3.63.1 (sprint 6 do projeto piloto, 18/11): toda falha de cenário do aceite passa pelo diagnóstico do operator (AMBIENTE ·
#   APP · PLANO) antes de virar ambiente ou de ir ao QA; o alvo preso por outro processo espera (o dono anda) ou vai ao
#   stakeholder na primeira vez (parado), com o target.ps1 -Kill; o mesmo result.json pedindo reparo pela 3ª vez também.
# v3.64.0 (sprint 6 do projeto piloto, 18/11): o portão preso no formato antigo — a rodada focada pede a tabela com Cause e a
#   conversão dos achados antigos; nenhuma Q-S<n> nova com outra aberta (os achados vão a ela, e o Arquiteto emenda o plano);
#   "**Corrige:** <Q-S>" substitui a antiga; Q-S em 🔴 vai à rota do bloqueio, não a "esperar"; o diagnóstico do operator mais
#   novo que o veredito pede a rodada focada; checkpoint das Tasks abertas antes de medir; a suíte só reaproveitada por inputs
#   roda de fato (verify -Fresh) antes da qualidade; outro projeto com a máquina (trava pesada) → esperar.
# v3.64.1 (sprint 6 do projeto piloto, 18/11): Task em 🔴 segura a medição (rota do bloqueio dela, sem operator), e a rota do
#   bloqueio da correção em 🔴 vem antes da rodada focada.
# v3.65.5 (sprint 6 do projeto piloto, 21/11): a resolução vale até a rodada seguinte (o achado que segue aberto volta ao dono);
#   a parte do .scn de uma resolução code vai ao QA quando a Q-S fecha, antes da rodada nova; a Q-S fechada só pede rodada
#   focada uma vez (gate.json → judged.qs).
# v3.69.0 (régua de qualidade): o quality.ps1 do portão grava também measure.json e growth.md (o relatório de crescimento,
#   copiado para a prova da rodada); o portão passado vira a nova régua (.team-project/quality/baseline.json).
# Sai com exit quando há o que fazer; volta sem sair com o portão passado (✅, ou ⚠️ com a decisão do PO).

. (Join-Path $PSScriptRoot 'quality-lib.ps1')
. (Join-Path $PSScriptRoot 'quality-debt.ps1')   # v3.69.2: o debt do portão vira exceção da régua com o DT

function Invoke-GateStep {
    $sid = "S$n"
    $qDir = (Get-VerifyDir $Root $sid) -replace '[\\/]verify[\\/]', '/quality/'
    $aDir = (Get-VerifyDir $Root $sid) -replace '[\\/]verify[\\/]', '/accept/'
    $qr = Join-Path $qDir 'result.json'; $ar = Join-Path $aDir 'result.json'
    $tcfg = Get-TargetsConfig $Root; $hasTarget = [bool]$tcfg
    $tn = if ($tcfg) { @($tcfg.PSObject.Properties | ForEach-Object { $_.Name } | Where-Object { $_ -in 'android', 'web' })[0] } else { '' }
    $readJ = { param($p) if (Test-Path -LiteralPath $p) { try { return (Read-Text $p | ConvertFrom-Json) } catch { } }; return $null }
    $qj = & $readJ $qr; $aj = if ($hasTarget) { & $readJ $ar } else { $null }
    $prodNow = Get-ProductionTree $Root
    $scnNow = Get-ScenarioSetHash (Get-SprintScenarioFiles $Root)
    $tree = Get-WorkTree $Root
    # Base de um result.json: a árvore de produção (v3.63.0); o result.json anterior a ela compara a árvore inteira, como antes.
    $sameBase = { param($j) if (-not $j) { return $false }; if ($j.PSObject.Properties['prod'] -and $j.prod) { return ([string]$j.prod -eq [string]$prodNow) }; return (-not $tree -or -not $j.tree -or [string]$j.tree -eq $tree) }
    $qFresh = & $sameBase $qj
    # v3.69.7 (garden S8, 06/12 16:51): a régua foi gravada (quality.ps1 -Baseline -Init) depois da medição das 11:58. Com a
    # mesma produção, a medição seguia "fresca", o QA a chamou de prova velha e o portão não media de novo. A régua mais nova
    # que a medição da qualidade a torna velha (a Q25–Q29 e o growth.md comparam com ela).
    $qBaseP = Join-Path $Root '.team-project/quality/baseline.json'
    $qBaseNew = $false
    if ($qFresh -and $qj -and (Test-Path -LiteralPath $qBaseP)) { try { if ((Get-Item -LiteralPath $qBaseP).LastWriteTime -gt [datetime]::Parse([string]$qj.at)) { $qFresh = $false; $qBaseNew = $true } } catch { } }
    $aCfg = if ($aj -and $aj.PSObject.Properties['configuration'] -and $aj.configuration) { [string]$aj.configuration } else { '' }
    $aEnv = if ($aj -and -not $aCfg -and $aj.environment) { [string]$aj.environment } else { '' }
    $aScnOk = (-not $aj) -or -not ($aj.PSObject.Properties['scenariosHash'] -and $aj.scenariosHash) -or ([string]$aj.scenariosHash -eq $scnNow)
    # v3.63.1 (sprint 6 do projeto piloto, pedido 1): o diagnóstico do operator sobre a falha de cenário desta rodada do aceite.
    $diagRel = ".team-project/operator/$n/$sid-alvo/diagnostico.md"
    $need = if ($hasTarget -and $aj -and (& $sameBase $aj) -and $aScnOk) { Get-AcceptDiagnosisNeed $aj } else { $null }
    $diag = if ($need -and $need.Need) { Read-AcceptDiagnosis (Join-Path $Root $diagRel) $ar } else { $null }
    # A interrupção que o diagnóstico atribuiu ao app ou ao plano não é ambiente: a rodada vale como medição e vai ao QA.
    if ($aEnv -and $diag -and $diag.Verdict -in 'APP', 'PLANO') { $aEnv = '' }
    # v3.65.10: o accept recusou o app do aparelho (de antes do código) — a rodada não é medição.
    $aStale = if ($hasTarget -and $aj -and $aj.PSObject.Properties['staleApp'] -and $aj.staleApp) { [string]$aj.staleApp } else { '' }
    # v3.65.11 (garden S6, 21/11 21:13 → 22/11 02:21): o aceite do portão rodou com o app 731dfab5, de antes da correção da
    # Q-S6h. As correções Q-S6i, j e k não mudaram a produção (prod f564a31 nas quatro rodadas) e cada uma provou o SC-161 com o
    # app novo (eb971aea). O portão só media de novo quando a produção mudava, e o QA julgou a mesma rodada das 21:13 três vezes,
    # com três correções inúteis. Com a MESMA produção, uma correção fechada que passou um cenário que falhou no aceite do portão:
    #   · app diferente, a correção mais nova → a medição é velha: o operator mede de novo (aBehind), sem correção nova;
    #   · app diferente, o portão mais novo → o aparelho voltou a um app que não é o provado: o caminho do app velho (v3.65.10);
    #   · o mesmo app → contradição (estado, massa, oscilação, cenário): o Arquiteto decide a causa antes de outra correção.
    $aBehind = $null; $aContra = $null
    if ($hasTarget -and $aj -and -not $aStale -and $aj.PSObject.Properties['prod'] -and $aj.prod -and [string]$aj.app -match '^apk:[0-9a-f]') {
        $failG = @(@($aj.results) | Where-Object { [string]$_.status -ne 'PASSOU' } | ForEach-Object { [string]$_.id })
        $best = $null
        foreach ($q in @($tasks | Where-Object { $_.Id -match "^Q-S$n[a-z]?$" -and $_.Mark -eq $E.Done })) {
            $qa = & $readJ (Join-Path ((Get-VerifyDir $Root $q.Id) -replace '[\\/]verify[\\/]', '/accept/') 'result.json')
            if (-not $qa -or [string]$qa.target -ne 'android' -or [string]$qa.app -notmatch '^apk:[0-9a-f]' -or [string]$qa.prod -ne [string]$aj.prod) { continue }
            if (($qa.PSObject.Properties['staleApp'] -and $qa.staleApp) -or $qa.environment) { continue }
            $sc = @(@($qa.results) | Where-Object { [string]$_.status -eq 'PASSOU' -and $failG -contains [string]$_.id } | ForEach-Object { [string]$_.id })
            if (-not $sc.Count) { continue }
            if (-not $best -or [string]$qa.at -gt [string]$best.At) { $best = [pscustomobject]@{ Q = $q.Id; App = [string]$qa.app; At = [string]$qa.at; Sc = $sc } }
        }
        if ($best -and $best.App -ne [string]$aj.app) {
            if ($best.At -gt [string]$aj.at) { $aBehind = $best }
            else { $aStale = "o aceite do portão ($([string]$aj.at)) rodou com o app $([string]$aj.app), mas a $($best.Q) provou $($best.Sc -join ', ') com o app $($best.App), da mesma produção — o aparelho não tem o app provado" }
        } elseif ($best) { $aContra = $best }
    }
    # v3.65.11 (item 2 da revisão do QA; garden S6: a Q-S6i fechou com a árvore idêntica à da medição do portão, e20d96b): a
    # correção que fechou sem mudar nada — a árvore de agora é a da medição, e uma Q-S fechou depois dela sem rodada que a
    # julgasse — não corrigiu nada; a falha pode não se reproduzir. O operator mede de novo uma vez por Q-S (com o mesmo app, o
    # -Resume só repete o que falhou), em vez de o QA julgar a mesma prova.
    $gate0 = Get-GateState $S
    $judged0 = if ($gate0.judged -and $gate0.judged.Contains('qs')) { @(([string]$gate0.judged.qs) -split ',' | Where-Object { $_ }) } else { @() }
    $noopDone = if ($gate0.Contains('noop') -and $gate0.noop) { @(([string]$gate0.noop) -split ',' | Where-Object { $_ }) } else { @() }
    $aNoop = @()
    if ($hasTarget -and $aj -and -not $aStale -and -not $aBehind -and $tree -and $aj.tree -and [string]$aj.tree -eq $tree -and $gate0.judged) {
        # v3.81.5 (garden S9, 30/12: 04:24, 14:11 e 19:47): "depois dela" passa a ser conferido. A correção que já estava fechada
        # quando o portão mediu está na medição — remedir dava o mesmo resultado, com o aparelho ocupado. O relatório de entrega
        # é a última coisa que o fechamento grava; sem ele, não há hora, e vale a regra de antes.
        $ajAt = [datetime]::MinValue; $null = [datetime]::TryParse([string]$aj.at, [ref]$ajAt)
        $aNoop = @($tasks | Where-Object { $_.Id -match "^Q-S$n[a-z]?$" -and $_.Mark -eq $E.Done -and $judged0 -notcontains $_.Id -and $noopDone -notcontains $_.Id } | Where-Object {
            $dvQ = Join-Path $S "delivery/$($_.Id).md"
            -not (Test-Path -LiteralPath $dvQ) -or (Get-Item -LiteralPath $dvQ).LastWriteTime -gt $ajAt
        } | ForEach-Object { $_.Id })
    }
    $aFresh = (-not $hasTarget) -or ($aj -and (& $sameBase $aj) -and $aScnOk -and -not $aEnv -and -not $aCfg -and -not $aStale -and -not $aBehind -and -not $aNoop.Count)
    $gate = Get-GateState $S
    $val = Join-Path $S 'validation.md'; $vv = Get-VerdictOf $val
    # v3.52.2 (C6): ⚠️ com "**Decisão do PO:** aceito com dívida — …" passa o portão; ❌ nunca.
    $poDebt = ($vv -eq $E.Warn) -and (Test-PoDebt $val)
    if ($vv -eq $E.Done -or $poDebt) {
        # v3.69.0: a medida que o portão aprovou vira a régua (uma vez por medida; a falha aqui não segura o sprint).
        try { $rg = Update-QmBaselineOnGate $Root $n; if ($rg) { Add-RunLog $S $n $sid "portão: $rg (standards/implementation-principles.md §4.9)" "medida de quality/$n/$sid/measure.json" 'quality/baseline.json' } } catch { }
        # v3.69.2 (C3): o achado aceito como débito (Resolution: debt com DT-<nnn> e a regra da régua) vira exceção com o DT.
        try { $dbt = @(Add-QmGateDebts $Root $S $n); if ($dbt.Count) { Add-RunLog $S $n $sid "portão: exceção da régua para o débito aceito — $($dbt -join '; ')" 'gate/<ID>.md (Resolution: debt)' 'quality/baseline.json' } } catch { }
        return
    }
    $short = { param($t) $x = (([string]$t -replace '["|]', "'") -replace '\s+', ' ').Trim(); if ($x.Length -gt 200) { $x.Substring(0, 200) + '…' } else { $x } }
    $accRel = ".team-project/$(($aDir.Substring($Root.Length).TrimStart('\', '/')) -replace '\\', '/' -replace '^\.team-project/', '')"
    $diagAsk = {
        param([string]$Why)
        Out "PRÓXIMA AÇÃO: validação do sprint $n — diagnosticar a falha do aceite antes de $Why (operator; v3.63.1: toda falha de cenário passa pelo diagnóstico — AMBIENTE · APP · PLANO)"
        Say 'Revisão final: um teste no aparelho falhou; estou vendo nas capturas e no registro do aparelho se o problema é do app, do teste ou do aparelho.'
        Out "  $(Get-AgentLine 'operator')"
        Out "  prompt: `"$(Get-AcceptDiagPrompt "sessão $sid" $sid $accRel $diagRel $tn $plugin $need)`""
        Out '  depois: run.ps1 next — o next lê o veredito: AMBIENTE → reparo e retomada do aceite · APP → o QA registra o achado como code (vai ao dev) · PLANO → o QA registra como scenario (Dono QA: o .scn) ou design (Dono Arquiteto), com o elemento e onde ele fica na tela'
        exit 0
    }
    $diagTxt = if ($diag) { ", o diagnóstico do operator $diagRel (veredito $($diag.Verdict)$(if ($diag.Element) { "; elemento: $($diag.Element)" })$(if ($diag.Where) { "; onde: $($diag.Where)" }): APP → achado com Cause code; PLANO → Cause scenario (Dono QA) ou design (Dono Arquiteto), com o elemento e onde ele fica na tela na coluna Onde; AMBIENTE → Cause environment)" } else { '' }

    $qsRows = @($tasks | Where-Object { $_.Id -match "^Q-S$n([a-z]?)$" })
    # v3.64.0 (item 8 B; sprint 6 do projeto piloto, 18/11): a correção que outra substituiu (o plano da nova declara
    # **Corrige:** <a antiga>) conta como encerrada — no piloto, a Q-S6d em 🔴, que a Q-S6e corrige, segurava o portão.
    $supersededBy = Get-SupersededCorrections $S $n $qsRows   # v3.81.2: na lib.ps1, a mesma regra do quadro
    $redQ = [char]::ConvertFromUtf32(0x1F534)
    # O motivo do 🔴 de uma Task: a última linha dela em "Bloqueios e riscos abertos" (kanban.md, ou o quadro antigo).
    $blockWhy = {
        param([string]$Id)
        foreach ($f in @((Join-Path $S 'kanban.md'), (Join-Path $S 'sprint-backlog.md'))) {
            if (-not (Test-Path -LiteralPath $f)) { continue }
            foreach ($t in (Get-Tables (Read-Text $f))) {
                $ni = -1; $ti = -1; for ($i = 0; $i -lt $t.Header.Count; $i++) { if ($t.Header[$i] -match '^Natureza') { $ni = $i }; if ($t.Header[$i] -match '^Task') { $ti = $i } }
                if ($ni -lt 0 -or $ti -lt 0) { continue }
                $hit = @($t.Rows | Where-Object { (Get-Cell $_ $ti) -match "(?<![\w-])$([regex]::Escape($Id))(?![\w-])" })
                if ($hit.Count) { return (& $short (Clean-Cell (Get-Cell $hit[-1] $ni))) }
            }
        }
        return 'motivo não registrado em Bloqueios e riscos abertos'
    }
    # A rota do bloqueio das Tasks em 🔴 (v3.64.0 item 8 B; v3.64.1 também antes de medir).
    # v3.68.2 (F2, garden S8 05/12 14:24: seis Tasks, três causas, uma pergunta ao stakeholder por palavra-chave): cada Task
    # vai ao dono da causa dela (mark.ps1 -Cause, matriz §1c), um grupo por chamada:
    #   1. causa do time (technical · proof · plugin-failure) e linha antiga sem causa (triagem) → o dono, sem rota; o mesmo
    #      grupo levado 2 vezes ao dono e ainda em 🔴 vai ao degrau 1;
    #   2. causa de degrau (blocked · product-gap) → o par PO + Arquiteto, com a rota EM ESPERA (impasse.ps1 ladder a libera);
    #   3. só então a causa do stakeholder (environment · starting-state · target-configuration), com a rota pronta.
    $redRoute = {
        param($Red, [string]$Ctx)
        $mxR = Get-ImpasseMatrix $Root
        $bi = Get-BlockInfo $S
        $rows = @(foreach ($t in $Red) {
            $inf = if ($bi.ContainsKey($t.Id)) { $bi[$t.Id] } else { $null }
            $bcR = if ($inf -and $inf.Cause) { Get-BlockCause $inf.Cause $mxR } else { $null }
            $sent = [int]$gate.redSent["$($t.Id)|$(if ($bcR) { $bcR.Cause } else { 'triage' })"]
            $grp = if (-not $bcR) { 'architect' }
                elseif ($bcR.Reaches -eq 'never') { if ($bcR.Owner -eq 'operator') { 'architect' } else { $bcR.Owner } }   # plugin-failure: o operator mede, não decide — o Arquiteto decide o contorno
                elseif ($bcR.Reaches -eq 'afterLadder') { 'ladder' } else { 'stakeholder' }
            if ($grp -notin 'ladder', 'stakeholder' -and $sent -ge 2) { $grp = 'ladder' }
            [pscustomobject]@{ T = $t; Id = $t.Id; Why = $(& $blockWhy $t.Id); BC = $bcR; Group = $grp; Key = "$($t.Id)|$(if ($bcR) { $bcR.Cause } else { 'triage' })" }
        })
        $ids = ($Red | ForEach-Object { $_.Id }) -join ', '
        $whyOf = { param($R) (($R | ForEach-Object { "$($_.Id) ($(if ($_.BC) { "causa $($_.BC.Cause)" } else { 'sem causa gravada' })): $($_.Why)" }) -join '; ') }
        $team = @($rows | Where-Object { $_.Group -notin 'ladder', 'stakeholder' })
        if ($team.Count) {
            $own = [string]$team[0].Group
            $g = @($team | Where-Object { $_.Group -eq $own })
            foreach ($r in $g) { $gate.redSent[$r.Key] = 1 + [int]$gate.redSent[$r.Key] }
            Set-GateState $S $gate
            Set-AskRoute $Root '' -Because "as Tasks paradas voltaram ao dono da causa ($(Get-ImpasseOwnerName $own))"
            $gids = ($g | ForEach-Object { $_.Id }) -join ', '
            $w = & $whyOf $g
            Add-RunLog $S $n $gids "portão: Task em 🔴 → $(Get-ImpasseOwnerName $own), o dono da causa (matriz §1c); sem formulário (v3.68.2)" (& $short $w) "sprints/$n/kanban.md"
            Out "PRÓXIMA AÇÃO: destravar $gids (🔴) pelo dono da causa — $(Get-ImpasseOwnerName $own) (instância nova); $Ctx$w"
            Say "A revisão final espera $(@($Red).Count) $(if (@($Red).Count -eq 1) { 'parte parada' } else { 'partes paradas' }). $(if ($own -eq 'quality-assurance') { 'A qualidade' } else { 'O arquiteto' }) está cuidando de $(if ($g.Count -eq 1) { 'uma delas' } else { "$($g.Count) delas" }) — a causa é do time, não precisa de você."
            Out "  $(Get-AgentLine $own)"
            $exits = "Cada Task sai de 🔴 por uma destas: a causa já não existe (versão nova do plugin, prazo estendido, ambiente de volta) → $plugin/mark.ps1 -Task <ID> -To build -Reopen resume; muda o que o plano manda → $plugin/mark.ps1 -Task <ID> -To build -Reopen replan -Decision `"<a decisão>`"; a decisão não é do time (configuração do stakeholder, conviver sem a prova, escopo) → $plugin/mark.ps1 -Task <ID> -To blocked -Reason `"<o que precisa ser decidido>`" -Cause outside -Decision `"<o que você concluiu e por quê>`" (vai ao degrau 1 e, sem solução, ao stakeholder). Não abra outra Q-S$n."
            $task = switch ($own) {
                'quality-assurance' { "as Tasks $gids pararam pela ferramenta de prova do plugin (o executor), não pelo app: $w. Registre cada uma com $plugin/impasse.ps1 occurrence -Part <T-ID> -Text `"<o sintoma>`" (o script grava em .team-project/note.md e não repete); confira no CHANGELOG do plugin instalado se a versão já corrigiu; senão contorne no .scn só o cenário citado, sem perder o que ele prova ($plugin/accept.ps1 -ParseOnly)." }
                default { "as Tasks $gids estão em 🔴 com causa do time (ou sem causa gravada, que você classifica): $w. Leia a linha de cada uma em Bloqueios e riscos abertos (.team-project/sprints/$n/kanban.md), o relatório sprints/$n/delivery/<ID>.md e o result.json do verify/accept dela. Decida a causa de verdade e o que muda; prazo de comando (teto) é decisão técnica sua — o perfil do comando, fatiar a suíte ou pedir a chave do guards.json (que é do stakeholder: aí a saída é a do degrau 1, abaixo); falha do plugin vai também a $plugin/impasse.ps1 occurrence -Part <T-ID> -Text `"<o sintoma>`"." }
            }
            Out "  prompt: `"$(if ($own -eq 'quality-assurance') { '/qa' } else { '/arc question' }) — degrau do dono no portão do sprint ${n}: $task $exits Volte em até 10 linhas: por Task, a causa e a saída que usou.`""
            Out '  depois: run.ps1 next'
            exit 0
        }
        $lad = @($rows | Where-Object { $_.Group -eq 'ladder' })
        if ($lad.Count) {
            $lids = ($lad | ForEach-Object { $_.Id }) -join ','
            $w = & $whyOf $lad
            $cur = Get-AskRoute $Root
            $same = $cur -and [string]$cur.task -eq $lids -and $cur.PSObject.Properties['ready']
            if ($same -and $cur.ready -eq $true) {
                Out "PRÓXIMA AÇÃO: formulário ao stakeholder — $lids (🔴): o degrau 1 concluiu ($([string]$cur.evidence)) e a decisão é dele"
                Say 'A revisão final está esperando uma decisão sua sobre partes que o time não conseguiu destravar.'
                if ($cur.PSObject.Properties['prefix'] -and $cur.prefix) { $script:AskRoutePending = [pscustomobject]@{ N = $cur.pendencia; Prefix = [string]$cur.prefix; Existing = $true } }
                Out "  $(Get-AskFormLine)"
                Out "  a resposta decide como cada Task sai de 🔴: $plugin/mark.ps1 -Task <ID> -To build -Reopen resume | -Reopen replan -Decision `"<a resposta>`". Não abra outra Q-S$n."
                exit 0
            }
            if (-not $same) { Set-AskRoute $Root 'bloqueio' $lids "Task em 🔴 no portão: $w" -WaitsFor 'ladder' }
            Add-RunLog $S $n (($lad | ForEach-Object { $_.Id }) -join ', ') "portão: Task em 🔴 → degrau 1 (PO + Arquiteto); a rota ao stakeholder espera a conclusão deles (v3.68.2)" (& $short $w) "sprints/$n/kanban.md"
            Out "PRÓXIMA AÇÃO: destravar $(($lad | ForEach-Object { $_.Id }) -join ', ') (🔴) — degrau 1: PO + Arquiteto (instância nova do Arquiteto, que consulta o PO); $Ctx$w"
            Say 'A revisão final está esperando partes paradas. O arquiteto e o dono do produto vão tentar destravar antes de qualquer pergunta a você.'
            Out "  $(Get-AskFormLine $Root)"
            Out "  $(Get-AgentLine 'architect')"
            $riskHint = ''
            if (@($lad | Where-Object { $_.BC -and $_.BC.Reaches -eq 'never' }).Count) { $riskHint = ' -Type accepted-risk -Detail "<o que muda para o usuário>" (a causa é do time: só sobe como risco aceito — matriz §1d)' }
            Out "  prompt: `"/arc question — degrau 1 (R25) do portão do sprint ${n}, com o PO (leia a História e, se a decisão é de produto, dispare o /po): $w. Decida por Task. Resolvido pelo time → $plugin/mark.ps1 -Task <ID> -To build -Reopen resume (ou -Reopen replan -Decision `"<a decisão>`"). Sem solução no time → $plugin/impasse.ps1 ladder -Summary `"<o que vocês concluíram e por que não fecha>`"$riskHint — a rota ao stakeholder só sai assim. Volte em até 10 linhas.`""
            Out '  depois: run.ps1 next'
            exit 0
        }
        $stk = @($rows | Where-Object { $_.Group -eq 'stakeholder' })
        $first = $stk[0].BC
        $sameType = @($stk | Where-Object { $_.BC.Type.type -eq $first.Type.type })
        $route = @($first.Type.legacyRoutes)[0]; if (-not $route) { $route = [string]$first.Type.type }
        $sids = ($sameType | ForEach-Object { $_.Id }) -join ','
        $w = & $whyOf $sameType
        Set-AskRoute $Root $route $sids "Task em 🔴 no portão: $w" -Evidence "bloqueio gravado com causa $($first.Cause) depois do caminho do run (reparo, diagnóstico): $(($sameType | ForEach-Object { "$($_.Id): $(if ($bi.ContainsKey($_.Id)) { $bi[$_.Id].Degrau } else { '' })" }) -join '; ')"
        Out "PRÓXIMA AÇÃO: destravar $(($sameType | ForEach-Object { $_.Id }) -join ', ') (🔴) — $Ctx$w"
        Say $(switch ($first.Cause) { 'environment' { 'A revisão final está parada porque uma correção parou num problema do ambiente de teste que o reparo não resolveu. Preciso de você para resolver o ambiente; depois ela retoma de onde parou.' } 'starting-state' { 'A revisão final está parada porque o teste no aparelho não tem como começar do estado certo. Preciso de uma decisão sua.' } default { 'A revisão final está parada numa configuração do aparelho de teste, que é sua.' } })
        Out "  a resposta decide como a Task sai de 🔴: reparo fora do repositório (máquina, emulador, configuração dele) → $plugin/mark.ps1 -Task <ID> -To build -Reopen resume e run.ps1 next (o executor retoma pelo cartão); decisão que muda o que o plano manda → $plugin/mark.ps1 -Task <ID> -To build -Reopen replan -Decision `"<a resposta>`" (o Arquiteto emenda o plano antes do dev, v3.64.2). Não abra outra Q-S$n."
        exit 0
    }

    # ---------- v3.64.1 · Task em 🔴 segura a medição ----------
    # Sprint 6 do projeto piloto (18/11): a Q-S6e parou em 🔴 pelo Karma (verify full), o $open do run.ps1 não conta Task em
    # 🔴, a fila parecia vazia e o portão mediu de novo o aceite (21 cenários) sobre o código parcial da correção — a regra da
    # rota do bloqueio só vinha depois do veredito. Medir com uma Task parada não traz informação ao portão: com o que venceu
    # e uma Task em 🔴 (que nenhuma outra substitui), vai à rota do bloqueio dela, sem operator. A Task com "prova no alvo
    # pendente" fica de fora: o run.ps1 next a reabre sozinho quando o alvo volta (v3.53.6), e o aceite do portão com o alvo
    # fora já vai ao reparo e ao stakeholder (A).
    $tpHold = @(Get-TargetPendingIds $S)
    $redHold = @($tasks | Where-Object { $_.Mark -eq $redQ -and -not $supersededBy.ContainsKey($_.Id) -and $tpHold -notcontains $_.Id } | Sort-Object Id -Unique)
    if ($redHold.Count -and (-not $qFresh -or -not $aFresh)) {
        & $redRoute $redHold 'a medição do portão do sprint espera: medir com Task em 🔴 roda o aceite sobre código que não fechou. '
    }

    # ---------- v3.63.1 · o alvo preso por outro processo (pedidos 5 e 7) ----------
    # Sprint 6 do projeto piloto (18/11): o operator travou, o watchdog o encerrou e o accept que ele disparou seguiu vivo segurando
    # o alvo. O reparo recusava ("em uso por accept S6"), o accept recusava sem gravar result.json, e o next repetia "reparar e
    # repetir" para sempre. Com o alvo em uso: o dono que anda → esperar (watcher); parado, ou processo que não é do plugin →
    # stakeholder na PRIMEIRA vez, com o target.ps1 -Kill (que encerra o dono da trava e a árvore dele).
    if ($hasTarget) {
        $tb = Get-TargetBusy $Root
        if ($tb -and ($tb.Plugin -or ($tb.PSObject.Properties['Heavy'] -and $tb.Heavy)) -and -not $tb.Pulse.Stalled) {   # v3.64.0: outro projeto com a máquina, andando → esperar
            Set-NextVerdict $Root 'esperar' $sid "alvo em uso: $($tb.Text)"
            Out "PRÓXIMA AÇÃO: esperar — o alvo $($tb.Target) está em uso por $($tb.Text). Não dispare reparo nem outro aceite: os dois recusam o alvo em uso (e dois automatizadores no mesmo alvo quebram os dois)."
            Out (Get-WatcherLine)
            exit 3
        }
        # v3.69.7 (garden S8, 06/12): o script do plugin deste projeto, parado, é do time — a sessão o encerra (target.ps1 -Kill,
        # a árvore dele) e o aceite retoma com -Resume, que reaproveita os cenários que passaram. Ao stakeholder só o mesmo dono
        # parado de novo depois do -Kill, o aparelho de outro projeto ou o processo que não é do plugin.
        if ($tb -and $tb.Plugin -and -not $tb.Foreign -and -not ($tb.PSObject.Properties['Heavy'] -and $tb.Heavy)) {
            $kk = "$($tb.Pid)|$($tb.Desde)"
            $prevK = if ($gate.Contains('stuckKill')) { [string]$gate['stuckKill'] } else { '' }
            $killN = if ($gate.Contains('stuckKillN')) { [int]$gate['stuckKillN'] } else { 0 }
            # o mesmo dono ainda vivo depois do -Kill (não encerrou) ou o terceiro dono parado no portão → stakeholder
            if ($prevK -ne $kk -and $killN -lt 2) {
                $gate['stuckKill'] = $kk; $gate['stuckKillN'] = $killN + 1; Set-GateState $S $gate
                $whyK = & $short "alvo $($tb.Target) preso por $($tb.Text)"
                Add-RunLog $S $n $sid "portão: o script do plugin parado no alvo é do time → a sessão encerra (target.ps1 -Kill) e retoma; sem stakeholder (v3.69.7)" $whyK "accept/$n/$sid/"
                Out "PRÓXIMA AÇÃO: encerrar o dono parado do alvo e retomar — $plugin/target.ps1 -Target $($tb.Target) -Kill (encerra o dono da trava e a árvore dele; o aceite retoma com -Resume e reaproveita o que passou), depois run.ps1 next. Não leve ao stakeholder (v3.69.7)."
                Say 'A revisão final ficou parada num teste preso no aparelho. Estou encerrando esse teste e retomando de onde parou; você não precisa fazer nada.'
                Out "  preso: $whyK"
                exit 0
            }
        }
        if ($tb) {
            $whyB = & $short "alvo $($tb.Target) preso por $($tb.Text)"
            Set-AskRoute $Root 'ambiente' $sid $whyB
            Add-RunLog $S $n $sid "portão: alvo preso por '$($tb.Owner)' (PID $($tb.Pid)) → stakeholder na primeira vez (formulário); sem reparo nem aceite repetidos" $whyB "accept/$n/$sid/"
            Out "PRÓXIMA AÇÃO: formulário ao stakeholder — o alvo $($tb.Target) está preso por $($tb.Text)"
            Out "  não repare nem repita o aceite: os dois recusam o alvo em uso (v3.63.1). Opções ao stakeholder: $(if ($tb.Foreign) { "o aparelho está com OUTRO projeto ($($tb.Project)) — esperar ele terminar; parado, encerrá-lo pela sessão daquele projeto ($plugin/target.ps1 -Target $($tb.Target) -Kill -Root '$($tb.Project)'); para rodar os dois ao mesmo tempo, cada projeto declara o seu aparelho em guards.json → targets.android.serial (v3.63.2)" } elseif ($tb.Plugin) { "encerrar o processo parado — $plugin/target.ps1 -Target $($tb.Target) -Kill (encerra o dono da trava e a árvore dele) e run.ps1 next (o aceite retoma com -Resume)" } else { "o processo não é um script do plugin reconhecível pela trava — ele o encerra à mão e a sessão roda $plugin/target.ps1 -Target $($tb.Target) -Unlock e run.ps1 next" }); ou seguir esperando."
            Say $(if ($tb.Foreign) { 'A revisão final parou porque o aparelho de teste está sendo usado por outro projeto e o teste dele parece parado. Preciso de você para decidir se espero ou encerro aquele teste.' } else { 'A revisão final parou porque um teste anterior ficou preso no aparelho de teste. Preciso de você para decidir se encerro esse teste e retomo.' })
            exit 0
        }
    }

    # ---------- v3.65.10 · o app no aparelho é de antes do código ----------
    # Garden S6 (20–21/11): as rodadas 6 a 12 do aceite rodaram sobre o APK da Q-S6f, e a Q-S6h passou a ✅ sem a mudança no
    # aparelho. O accept agora recusa (exit 2, staleApp no result.json): reconstruir e reinstalar, depois medir. O mesmo app
    # recusado de novo depois do pedido vai ao stakeholder (o build é do projeto e não regerou o APK).
    # v3.65.12 (garden S6, 22/11 08:18–08:35): o operator reconstruiu, o APK saiu igual, ele devolveu a linha sem repetir o
    # aceite — o result.json ficou o mesmo, a conta não subiu e o next pediu a mesma reconstrução de novo. A sessão parou e
    # levou ao stakeholder cache, volume e hash. O pedido já feito para este aceite (asked) conta como a 2ª vez; a 2ª vez vai
    # ao Arquiteto (o build é do time: causa, conserto, nova geração e o aceite), e o stakeholder só se o mesmo aceite
    # continuar recusado depois dele — com uma escolha em palavras simples, sem detalhe de build.
    if ($aStale -and (& $sameBase $aj)) {
        $sa = [string]$aj.app; $at = [string]$aj.at
        $prevSa = $gate.staleApp
        $same = $prevSa -and [string]$prevSa.app -eq $sa
        $times = if ($same -and [string]$prevSa.at -ne $at) { [int]$prevSa.times + 1 } elseif ($same) { [int]$prevSa.times } else { 1 }
        $asked = if ($same) { [string]$prevSa.asked } else { '' }
        $arc = if ($same) { [string]$prevSa.arc } else { '' }
        $again = $times -ge 2 -or $asked -eq $at   # recusado de novo, ou o pedido deste aceite já foi feito e nada mudou
        $whyS = & $short $aStale
        if ($again -and $arc) {
            # v3.69.7 (garden S8, 06/12 15:18): a recusa era de um result.json das 08:15 (APK de 05/12 20:21); o APK já tinha sido
            # regerado às 12:12 e o aceite que o Arquiteto disparou foi encerrado no meio (o alvo "preso"), sem gravar resultado
            # novo. O portão leu "o mesmo aceite recusado depois do Arquiteto" e perguntou ao stakeholder — e a rodada seguinte deu
            # 64/64. O APK do projeto mais novo que a recusa é trabalho do time ainda não medido: o operator repete o aceite (uma
            # vez por APK); ao stakeholder só quando o APK não mudou, ou o mesmo APK já foi medido de novo e segue recusado.
            $apkNow = Get-ProjectApk $Root
            $apkAt = $null; if ($apkNow -and (Test-Path -LiteralPath $apkNow)) { $apkAt = (Get-Item -LiteralPath $apkNow).LastWriteTime }
            $atD = $null; try { $atD = [datetime]::Parse($at) } catch { }
            $apkH = if ($apkAt) { Get-FileHash12 $apkNow } else { '' }
            $prevRerun = if ($same -and $prevSa.Contains('rerun')) { [string]$prevSa['rerun'] } else { '' }
            if ($apkAt -and $atD -and $apkAt -gt $atD -and $apkH -and $prevRerun -ne $apkH) {
                $gate['staleApp'] = [ordered]@{ app = $sa; at = $at; times = $times; asked = $asked; arc = $arc; rerun = $apkH }; Set-GateState $S $gate
                $apkRel = ([string]$apkNow).Replace($Root, '').TrimStart('\', '/') -replace '\\', '/'
                Add-RunLog $S $n $sid "portão: o APK foi regerado depois da recusa ($apkRel, $($apkAt.ToString('yyyy-MM-dd HH:mm:ss'))) e o aceite não mediu ele → operator repete o aceite; sem stakeholder (v3.69.7)" $whyS "accept/$n/$sid/result.md"
                Out "PRÓXIMA AÇÃO: validação do sprint $n — repetir o aceite com o APK regerado depois da recusa (operator; a recusa é do app anterior, o APK novo ainda não foi medido — v3.69.7). Não leve ao stakeholder."
                Say 'A revisão final vai rodar de novo com a versão nova do app, que o time já gerou. Você não precisa fazer nada.'
                Out "  recusado antes: $whyS"
                Out "  $(Get-AgentLine 'operator')"
                Out "  prompt: `"Chamador: sessão $sid — O aceite do portão recusou o app anterior ($whyS); o APK do projeto foi regerado depois ($apkRel, hash $apkH). Rode $plugin/accept.ps1 -Task $sid -Resume (ele instala o APK declarado e recusa sozinho o app velho; não decida por ele). Devolva o hash do APK, o caminho do result.md e a linha de resumo.`""
                Out "  depois: run.ps1 next"
                exit 0
            }
            if ($arc -eq $at -or $times -ge 3) {
                $gate['staleApp'] = [ordered]@{ app = $sa; at = $at; times = $times; asked = $asked; arc = $arc }; Set-GateState $S $gate
                Set-AskRoute $Root 'ambiente' $sid $whyS
                Add-RunLog $S $n $sid 'portão: o app recusado continua depois do Arquiteto → stakeholder (formulário, texto simples)' $whyS "accept/$n/$sid/result.md"
                Out "PRÓXIMA AÇÃO: formulário ao stakeholder — o Arquiteto já tratou a geração do app e o aceite do portão do sprint $n continua recusando o app ($whyS)"
                Out "  o formulário parte da linha PARA O STAKEHOLDER, sem build, cache, hash nem arquivo. Opções: seguir esperando; ou ver com o time agora."
                Say 'A revisão final está parada: a versão do app usada nos testes não está saindo com as últimas correções, e o time já tentou resolver. Preciso que você diga se seguimos esperando ou se quer ver isso com o time agora.'
                exit 0
            }
        }
        if ($again) {
            $gate['staleApp'] = [ordered]@{ app = $sa; at = $at; times = $times; asked = $asked; arc = $at }; Set-GateState $S $gate
            Add-RunLog $S $n $sid 'portão: a reconstrução pedida não deu um app com o código da árvore → Arquiteto (o build é do time, não do stakeholder — v3.65.12)' $whyS "accept/$n/$sid/result.md"
            Out "PRÓXIMA AÇÃO: validação do sprint $n — a reconstrução pedida não deu um app com o código da árvore → /arc question (instância nova); não leve ao stakeholder (v3.65.12)"
            Say 'A revisão final parou porque a versão nova do app não saiu com as últimas correções. O arquiteto vai achar a causa e gerar o app de novo; você não precisa fazer nada.'
            Out "  recusado: $whyS"
            Out "  $(Get-AgentLine 'architect')"
            $lApk = Get-ProjectApk $Root
            $lTxt = if ($lApk) { "o APK local é $(([string]$lApk).Replace($Root, '').TrimStart('\', '/') -replace '\\', '/') (hash $(Get-FileHash12 $lApk))" } else { 'não há APK local' }
            Out "  prompt: `"/arc question — portão do sprint ${n}: o aceite recusou o app ($whyS) e a reconstrução pedida ao operator não deu um app novo (.team-project/accept/$n/$sid/result.md, $at); $lTxt. Primeiro confira se a recusa procede: o conteúdo do arquivo citado no motivo, e de tudo o que entra no app, mudou depois do APK? (git: a cópia de trabalho contra o último commit, e os commits posteriores ao APK; arquivo de teste não entra no app.) (1) NÃO mudou: o app está certo e a recusa é alarme falso da conferência do plugin. Grave .team-project/apk-attest.json, um objeto JSON com os campos hash (o hash acima), by (architect), why (a prova em uma frase) e at (agora) — vale só para esses bytes — e rode $plugin/accept.ps1 -Task $sid -Resume (ele instala o APK declarado e registra sozinho a ocorrência de plugin). (2) MUDOU: ache a causa no caminho da fonte ao APK — a fonte que o build lê é a da árvore (build em container: a pasta montada; cópia de pasta), saída reaproveitada (cache do build, pasta de saída antiga), o APK copiado de outro, a declaração targets.android.apk/apkSources no guards.json. Conserte o que for do ambiente do build (limpar a saída ou o cache, refazer a cópia), com o operator para os comandos longos; o que for mudança de código do projeto vira Plano, não conserto. Depois gere o APK e rode $plugin/accept.ps1 -Task $sid -Resume (ele instala o APK declarado e recusa sozinho o app velho). Nos dois casos, nada vai ao stakeholder. Volte em até 10 linhas: qual dos dois, a prova, o que mudou, o hash do APK e a linha de resumo do accept.`""
            Out "  depois: run.ps1 next"
            exit 0
        }
        $gate['staleApp'] = [ordered]@{ app = $sa; at = $at; times = $times; asked = $at; arc = $arc }; Set-GateState $S $gate
        Out "PRÓXIMA AÇÃO: validação do sprint $n — reconstruir e reinstalar o app, depois repetir o aceite (operator; o aceite recusou o app do aparelho, não é veredito — v3.65.10)"
        Say 'A revisão final parou porque o app instalado no aparelho de teste é de antes das últimas correções. Estou gerando o app de novo e retomando os testes.'
        Out "  recusado: $whyS"
        Out "  $(Get-AgentLine 'operator')"
        Out "  prompt: `"Chamador: sessão $sid — O aceite recusou o app do aparelho: $whyS. $(([string](Get-ApkBuildHint $Root)) -replace '^g', 'G'), instale-o no aparelho e rode $plugin/accept.ps1 -Task $sid -Resume, mesmo com o hash igual ao de antes (o accept confere o app pelo conteúdo das fontes e recusa sozinho o velho; não decida por ele). Devolva o caminho do APK, o hash, o caminho do result.md e a linha de resumo.`""
        Out "  depois: run.ps1 next"
        exit 0
    }
    if ($gate.staleApp -and $aj -and -not $aStale) { $gate.staleApp = $null; Set-GateState $S $gate }

    # ---------- A · o accept que parou no ambiente não é medição ----------
    if ($hasTarget -and $aj -and ($aCfg -or $aEnv) -and (& $sameBase $aj) -and $aScnOk) {
        # v3.63.1: a interrupção com sinal do app (reiniciado, WebView recriada, sem foco, fechado) ou cenário que falhou antes
        # dela vai ao diagnóstico ANTES do reparo — "app não ficou na frente" sozinho não é prova de ambiente.
        if (-not $aCfg -and $need -and $need.Need -and -not $diag) { & $diagAsk 'tratar como ambiente' }
        if (-not $aCfg -and [string]$gate.env.at -ne [string]$aj.at) { $gate.env.attempts = [int]$gate.env.attempts + 1; $gate.env.at = [string]$aj.at; Set-GateState $S $gate }
        # v3.70.3: o mesmo result.json pedindo reparo de novo (o aceite não rodou depois do pedido) é laço — a R-B (v3.70.1) o leva
        # ao Arquiteto na 3ª vez; o contador próprio da v3.63.1 (pedido 7) saiu.
        $why = & $short $(if ($aCfg) { "CONFIGURAÇÃO DO ALVO: $aCfg" } else { $aEnv })
        if ($aCfg -or [int]$gate.env.attempts -ge 2) {
            $how = if ($aCfg) { '(configuração do alvo)' } else { "pela $($gate.env.attempts)ª vez seguida, depois do reparo" }
            Set-AskRoute $Root 'ambiente' $sid $why
            if ([string]$gate.env.asked -ne [string]$aj.at) {
                Add-RunLog $S $n $sid "portão: o aceite parou no ambiente $how → stakeholder (formulário); sem QA, sem Q-S$n, sem Arquiteto" $why "accept/$n/$sid/result.md"
                $gate['env']['asked'] = [string]$aj.at; Set-GateState $S $gate
            }
            Out "PRÓXIMA AÇÃO: formulário ao stakeholder — o aceite do portão do sprint $n parou no ambiente ${how}: $why"
            Out "  não é veredito: o QA não julga, nenhuma Q-S$n abre e o Arquiteto não entra (v3.63.0). Opções ao stakeholder: ele repara o alvo ou ajusta guards.json / a massa de dados e a sessão roda run.ps1 next (o aceite retoma com -Resume); ou segue esperando."
            Say "A revisão final parou porque o aparelho de teste não funcionou$(if ($aCfg) { ' como está configurado' } else { ' duas vezes seguidas' }). Não é defeito do app: preciso de você para decidir como seguir."
            exit 0
        }
        Out "PRÓXIMA AÇÃO: validação do sprint $n — reparar o alvo e repetir o aceite (operator; o aceite parou no ambiente, não é veredito — v3.63.0)"
        Say 'A revisão final parou porque o aparelho de teste falhou. Estou religando o aparelho e retomando os testes de onde pararam.'
        Out "  parou: $why"
        Out "  $(Get-AgentLine 'operator')"
        Out "  prompt: `"Chamador: sessão $sid — Rode na raiz: $plugin/target.ps1 -Target $tn -Repair e, pronto, $plugin/accept.ps1 -Task $sid -Resume (retoma: os cenários que já passaram com o mesmo app instalado não rodam de novo). Devolva o caminho do result.md e a linha de resumo.`""
        Out "  depois: run.ps1 next"
        exit 0
    }
    if ([int]$gate.env.attempts) { $gate.env.attempts = 0; $gate.env.at = ''; Set-GateState $S $gate }

    # ---------- v3.65.8 · a medição que já roda não é medida de novo ----------
    # Garden S6 (21/11, 19:18 → 19:32): o quality.ps1 do portão rodava e o next mandava medir outra vez, porque só olhava o
    # result.json; a sonda dizia "terminou" (a espera não tinha Task) e a G20 barrava o turno. A sessão, sem caminho, abriu
    # formulário ao stakeholder — e a medição terminou sozinha. Estado de processo tem resposta do next, sem stakeholder:
    # andando → esperar (watcher); POSSÍVEL TRAVAMENTO → encerrar e retomar sozinho na 1ª vez (regra 5), formulário na 2ª.
    if (-not $qFresh -or -not $aFresh) {
        $mw = Get-TaskWait $Root $sid
        if ($mw -and -not $mw.Pulse.Stalled) {
            Set-NextVerdict $Root 'esperar' $sid "medição do portão em curso: $($mw.Text)"
            Out "PRÓXIMA AÇÃO: esperar — a medição do portão do sprint $n já roda: $($mw.Text)"
            Say 'Revisão final: a medição ainda está rodando. O time espera ela terminar e segue sozinho, sem precisar de você.'
            Out "  não dispare outra medição nem encerre esta: medir por cima duplica o trabalho, e o resultado desta chega sozinho (v3.65.8)."
            Out (Get-WatcherLine)
            exit 3
        }
        if ($mw) {
            if ([int]$gate.stall -lt 1) {
                $gate.stall = [int]$gate.stall + 1; Set-GateState $S $gate
                Set-NextVerdict $Root ''
                Add-RunLog $S $n $sid 'portão: POSSÍVEL TRAVAMENTO da medição → encerrada e retomada sem formulário (protocolo de espera, regra 5: 1ª vez)' $mw.Text "sprints/$n/gate.json"
                Out "PRÓXIMA AÇÃO: encerrar e retomar — POSSÍVEL TRAVAMENTO na medição do portão do sprint ${n}: $($mw.Text)"
                Say 'Revisão final: a medição travou. O time vai encerrá-la e recomeçar sozinho, sem precisar de você.'
                Out "  primeira vez neste portão: sem formulário (regra 5 — uma tentativa automática; a segunda vai ao stakeholder)."
                Out "  1. encerre só a medição travada: $plugin/$($mw.Kill)"
                Out "  2. run.ps1 next (ele manda medir de novo; o aceite retoma com -Resume)"
                exit 0
            }
            Set-AskRoute $Root 'travamento' $sid $mw.Text
            Set-NextVerdict $Root 'esperar' $sid "medição do portão parada: $($mw.Text)"
            Out "PRÓXIMA AÇÃO: formulário ao stakeholder — a medição do portão do sprint $n travou de novo: $($mw.Text)"
            Say 'Revisão final: a medição travou pela segunda vez. Preciso de você para decidir se encerro e recomeço, ou espero mais.'
            Out "  já houve um encerramento automático neste portão (regra 5): leve ao stakeholder num formulário (R22) — encerrar ($plugin/$($mw.Kill)) e run.ps1 next, ou seguir esperando."
            exit 3
        }
    } elseif ([int]$gate.stall) { $gate.stall = 0; Set-GateState $S $gate }

    # ---------- C/D · medir só o que venceu ----------
    if (-not $qFresh -or -not $aFresh) {
        $cmds = @(); $whyM = @()
        # v3.64.0 (item 7 C, decisão D7): a suíte desta árvore só existe reaproveitada por "inputs" → a revisão final a roda de
        # fato antes da qualidade (a Q11 não aceita a reaproveitada).
        if (-not $qFresh -and $tree) {
            $realS = $false; $inpS = $false
            foreach ($vf0 in @(Get-ChildItem -LiteralPath (Join-Path $Root '.team-project/verify') -Recurse -Filter 'result.json' -File -ErrorAction SilentlyContinue)) {
                try { $vj0 = Read-Text $vf0.FullName | ConvertFrom-Json } catch { continue }
                if (-not $vj0.full -or [string]$vj0.full.tree -ne $tree) { continue }
                foreach ($c0 in @($vj0.full.commands | Where-Object { [string]$_.key -match '^suite\d*$' -and [int]$_.exit -eq 0 })) { if ($c0.PSObject.Properties['reusedBy'] -and [string]$c0.reusedBy -eq 'inputs') { $inpS = $true } else { $realS = $true } }
            }
            if ($inpS -and -not $realS) { $cmds += "$plugin/verify.ps1 -Task $sid -Mode full -Fresh"; $whyM += 'suíte: só reaproveitada por inputs nesta árvore (a revisão final roda de fato)' }
        }
        # v3.70.2 (R-C): a rodada anterior que não terminou (registro runs/<id>.json) é o motivo, sem deduzir
        $qInt = Get-RunInterruptedNote $Root "quality $sid"; $aInt = Get-RunInterruptedNote $Root "accept $sid"
        if (-not $qFresh) { $cmds += "$plugin/quality.ps1 -Id $sid"; $whyM += $(if ($qInt) { "qualidade: $qInt" } elseif ($qBaseNew) { 'qualidade: a régua (quality/baseline.json) foi gravada depois da medição' } elseif ($qj) { 'qualidade: o código de produção mudou' } else { 'qualidade: sem medição' }) }
        if (-not $aFresh) {
            $cmds += "$plugin/accept.ps1 -Task $sid -Resume"
            $whyM += $(if ($aInt) { "aceite: $aInt" } elseif (-not $aj) { 'aceite: sem medição' } elseif (-not $aScnOk) { 'aceite: os cenários mudaram' } elseif ($aBehind -and (& $sameBase $aj)) { "aceite: o app mudou desde a medição — a $($aBehind.Q) provou $($aBehind.Sc -join ', ') com o app $($aBehind.App) ($($aBehind.At)), e o aceite do portão ($([string]$aj.at)) rodou com $([string]$aj.app), da mesma produção (v3.65.11)" } elseif ($aNoop.Count) { "aceite: a $($aNoop -join ', ') fechou sem mudar nada desde a medição ($([string]$aj.at)) — a falha pode não se reproduzir; medir de novo uma vez, sem QA sobre a mesma prova (v3.65.11)" } else { 'aceite: o código de produção mudou' })
        }
        if ($aNoop.Count -and -not $aBehind) {
            $gate['noop'] = (@($noopDone) + @($aNoop) | Select-Object -Unique) -join ','; Set-GateState $S $gate
            Add-RunLog $S $n $sid "portão: a $($aNoop -join ', ') fechou sem mudar nada desde a medição → a falha não se reproduz? o operator mede de novo uma vez, sem rodada do QA nem correção nova (v3.65.11)" "árvore $tree igual à da medição de $([string]$aj.at)" "accept/$n/$sid/result.json"
        }
        # v3.64.0 (item 6 C): antes de medir, o código das Tasks não fechadas vai num checkpoint (só o escopo de cada plano), e o
        # que sobrar pendente aparece — no piloto, o portão mediu as ferramentas da Q-S6d sem commit (achado S6-F4-2).
        foreach ($ot in @($tasks | Where-Object { $_.Mark -ne $E.Done })) { $ckG = Save-TaskCheckpoint $Root $S $ot 'antes da medição do portão'; if ($ckG) { Out "  $ckG" } }
        $pendG = @(Get-GitPendingFiles $Root | Where-Object { $_ -notmatch '^docs/' })
        if ($pendG.Count) { Out "  atenção: pendente sem commit no disco, que a medição inclui: $(($pendG | Select-Object -First 5) -join ', ')$(if ($pendG.Count -gt 5) { " e mais $($pendG.Count - 5)" }) — commit da dona, chore, ou guards.json → treeIgnore" }
        if (-not $aFresh) {
            $adnG = Get-ApkDeclarationNote $Root
            # v3.65.11: com o APK sem declaração e uma pasta só de APKs no disco, a declaração se infere — a sessão a grava antes
            # de medir, sem formulário (o valor é onde o build do projeto deixa o APK); sem ela, o aceite usa o app que estiver
            # no aparelho e a medição pode julgar um app de antes da correção.
            $infG = if ($adnG -and $tn -eq 'android') { Get-ApkCandidateText $Root } else { '' }
            if ($infG) {
                Add-RunLog $S $n $sid 'portão: APK do projeto sem declaração e inferível do disco → a sessão declara antes de medir, sem formulário (v3.65.11)' $infG '.team-project/guards.json'
                Out "PRÓXIMA AÇÃO: validação do sprint $n — declarar o APK do projeto antes de medir o aceite (a sessão; sem formulário — v3.65.11)"
                Say 'Antes de testar de novo, o time anota onde fica a versão do app gerada neste projeto, para o teste sempre instalar a versão certa.'
                Out "  sem declaração: $adnG"
                Out "  1. a sessão grava em .team-project/guards.json, dentro de targets.android, as chaves do $infG (Edit só dessas chaves; o resto do arquivo fica como está)"
                Out "  2. diz ao stakeholder, em uma linha, o que gravou e como desfazer (apagar as duas chaves)"
                Out "  3. depois: run.ps1 next — o aceite passa a instalar e conferir o APK do build"
                exit 0
            }
            if ($adnG) { Out "  atenção (guards.json, do stakeholder; v3.65.10): $adnG" }
        }
        Out "PRÓXIMA AÇÃO: validação do sprint $n — medir (operator, comandos longos fora das instâncias caras; C3): $($whyM -join ' · ')"
        $behindNow = $aBehind -and $qFresh -and (& $sameBase $aj) -and $aScnOk
        Say $(if (-not $qj -and -not $aj) { 'Todas as partes do sprint estão prontas. Começou a revisão final: rodando todos os testes do app.' } elseif ($behindNow) { 'Revisão final: a correção já passou no teste dela com a versão nova do app; estou repetindo a revisão com essa mesma versão.' } elseif ($aNoop.Count -and $qFresh) { 'Revisão final: a correção terminou sem precisar mudar nada; estou repetindo o teste que falhou para ver se o problema ainda acontece.' } else { 'Revisão final: medindo de novo só o que a correção mudou.' })
        if ($behindNow) { Add-RunLog $S $n $sid "portão: a $($aBehind.Q) provou $($aBehind.Sc -join ', ') com outro app ($($aBehind.App)) que o da medição ($([string]$aj.app)), na mesma produção → o operator mede de novo, sem correção nova nem formulário (v3.65.11)" "medição de $([string]$aj.at) × $($aBehind.Q) de $($aBehind.At)" "accept/$n/$sid/result.json" }
        Out "  $(Get-AgentLine 'operator')"
        # v3.65.9 (garden S6, 19:18): o quality passa dos 2 min da ferramenta — direto, ele ia para segundo plano e o operator
        # devolvia com a medição ainda viva. Pelo detach.ps1 ele roda em processo próprio e a chamada volta com exit 3.
        $qDet = if (-not $qFresh) { " O quality.ps1 passa de 2 min: rode-o pelo $plugin/detach.ps1 -Dir .team-project/operator/$n/$sid-quality -Command com o quality entre aspas escapadas por crase (exit 3 = ainda roda: chame o MESMO comando de novo, no mesmo turno; exit 5 'em uso por' = já há uma medição viva: devolva a linha)." } else { '' }
        Out ("  prompt: `"Chamador: sessão $sid — Rode na raiz: " + ($cmds -join ' e ') + $(if (-not $aFresh) { ' (o -Resume reaproveita os cenários que já passaram com o mesmo app instalado e o mesmo texto de cenário)' } else { '' }) + $(if ($aBehind) { " — o app a medir é o que a $($aBehind.Q) provou ($($aBehind.App)): com targets.android.apk declarado, o accept instala o APK do build; se o result.json novo trouxer outro app, devolva a linha (não instale à mão)" } else { '' }) + ".$qDet Exit 4 = ambiente: rode target.ps1 -Repair uma vez e repita — salvo quando a linha do accept traz 'sinal do app' ou 'em uso por' (não repita: devolva a linha; o next leva ao diagnóstico ou ao stakeholder). Devolva os caminhos dos result.md e as linhas de resumo.`"")
        Out "  depois: run.ps1 next"
        exit 0
    }

    # v3.63.1 (pedido 1): cenário que falhou nesta rodada do aceite → o diagnóstico antes do QA julgar; o veredito vai ao prompt
    # do QA, que registra o achado com a causa que ele aponta (APP → code; PLANO → scenario ou design, com o elemento e onde).
    if ($need -and $need.Need -and -not $diag) { & $diagAsk 'o julgamento do QA' }

    # A rodada em curso e a prova que o QA vai julgar (H).
    $verdicts = if (Test-Path -LiteralPath $val) { @([regex]::Matches((Read-Text $val), '(?m)^\*\*Veredito[^*\r\n]*:\*\*')).Count } else { 0 }
    $roundNow = $verdicts + 1
    $proofRel = "sprints/$n/proof/$sid/round-$roundNow"
    $copyProof = {
        $pd = Join-Path $S "proof/$sid/round-$roundNow"
        $k = Copy-Proof $qDir (Join-Path $pd 'quality'); if ($hasTarget) { $k += Copy-Proof $aDir (Join-Path $pd 'accept') }
        $gate.proof = $roundNow
        $gate.round = $roundNow
        # v3.65.5: as Q-S fechadas que esta rodada já julga — "Q-S fechada" só é novidade para a rodada seguinte se não estiver aqui.
        $gate.judged = [ordered]@{ prod = [string]$prodNow; scn = [string]$scnNow; accept = $(if ($aj) { [string]$aj.at } else { '' }); quality = $(if ($qj) { [string]$qj.at } else { '' }); qs = (@($qsRows | Where-Object { $_.Mark -eq $E.Done } | ForEach-Object { $_.Id }) -join ',') }
        Set-GateState $S $gate
        return $k
    }
    # v3.69.1 (B7): o growth.md (crescimento por módulo × a régua, Q25–Q29) vai com o result.md da qualidade.
    $proofTxt = ".team-project/$proofRel/quality/result.md" + $(if (Test-Path -LiteralPath (Join-Path $qDir 'growth.md')) { " e .team-project/$proofRel/quality/growth.md" } else { '' }) + $(if ($hasTarget) { " e .team-project/$proofRel/accept/result.md (com as capturas em .team-project/$proofRel/accept/)" } else { '' })
    $dpRel = if (Test-Path -LiteralPath (Join-Path $S 'device-pending.md')) { ", a lista de prova no aparelho pendente .team-project/sprints/$n/device-pending.md (cada linha: o cenário passou no accept do sprint ou fica como dívida no validation.md, com a Task e o motivo)" } else { '' }
    $fmt = "o modelo sprint-validation (v3.63.0): a tabela ## Frentes (Front functional|measured|review|security · State pass|fail · Round · Proof) e a tabela ## Achados (ID S$n-F<k> · Task · Achado · Onde · Cause code|design|scenario|screen|requirement|environment · Owner · State open). Prova que não vale (o app do aceite não é o que a correção provou, ou a medição é de antes dela) é Cause environment com 'prova velha' no Achado — nunca code, e nunca só no texto do veredito, que o script não lê (v3.65.11)"

    if ($null -eq $vv -or $vv -eq '') {
        $k = & $copyProof
        Out "PRÓXIMA AÇÃO: validação do sprint $n — julgar (QA, rodada 1; portão da Review)"
        Say 'Revisão final: a qualidade está avaliando tudo o que foi entregue no sprint.'
        Out "  prova da rodada: .team-project/$proofRel/ ($k arquivo(s), sem logs brutos)"
        Out "  $(Get-AgentLine 'quality-assurance')"
        Out "  prompt: `"/qa sprint $n — leia $proofTxt$dpRel$diagTxt, os planos e o diff do sprint. Julgue SOLID, clean code, aderência à arquitetura e aos planos, padrões e segurança, citando standards/ (Q<n>); o que ferramenta não mede: cada peça nova contra a frase '· responsabilidade:' do new: na §2a do plano, substituição e segregação de interface (§4.8) e nomes (§4.1)$(if (Test-Path -LiteralPath (Join-Path $qDir 'growth.md')) { '; o que escapou às Tasks no growth.md (duplicação entre Tasks, módulo que cresceu somando várias) é achado com causa' }). Escreva .team-project/sprints/$n/validation.md com o veredito e $fmt — cada achado com UMA causa, que decide o dono; cite a prova pelos caminhos de proof/. Não rode build nem o app. Volte em até 15 linhas.`""
        exit 0
    }

    $vf = Read-ValidationFindings $val
    $valAt = (Get-Item -LiteralPath $val).LastWriteTime
    $boardTxt = if (Test-Path -LiteralPath (Join-Path $S 'sprint-backlog.md')) { Read-Text (Join-Path $S 'sprint-backlog.md') } else { '' }
    # A correção substituída (acima) não cobre achado: o que só ela citava vai à correção aberta.
    $qsOf = { param($fid) @($qsRows | Where-Object { -not $supersededBy.ContainsKey($_.Id) } | Where-Object { $q = $_; @(($boardTxt -split "`r?`n") | Where-Object { $_ -match '^\s*\|' -and $_.Contains($q.Id) -and $_.Contains($fid) }).Count }) }
    $qsOpen = @($qsRows | Where-Object { $_.Mark -ne $E.Done -and -not $supersededBy.ContainsKey($_.Id) })
    # v3.65.5 (sprint 6 do projeto piloto, 21/11): a Q-S fechada que uma rodada já julgou não é novidade — no piloto, a Q-S6h
    # fechada fazia toda chamada do next abrir outra rodada focada (rodadas 9 e 10 sem nada mudado). A fonte é o gate.json
    # (judged.qs, gravado a cada rodada); o gate.json anterior à v3.65.5 não tem a lista, e vale o relatório de entrega da Q-S
    # (delivery/<ID>.md) mais velho que o validation.md.
    $qsJudged = { param($q) Test-CorrectionJudged $S $gate $q.Id $valAt }   # v3.81.2: na lib.ps1, a mesma regra do quadro
    # A correção que ainda vale para o achado: aberta, ou fechada e ainda não julgada.
    $qsLive = { param($fid) @(& $qsOf $fid | Where-Object { $_.Mark -ne $E.Done -or -not (& $qsJudged $_) }) }
    # v3.65.5: a resolução vale até a rodada seguinte. O achado que segue aberto num validation.md mais novo que o gate/<ID>.md
    # foi julgado depois dela e não se resolveu (no piloto, o "done" do S6-F7 segurou o achado por duas rodadas). Ela passa a
    # "stale" e o achado volta ao dono. A exceção é a resolução code com a parte do cenário ainda não aplicada: a correção não
    # foi inteira, e quem a testou testou só a metade.
    $effRes = { param([string]$Id) Get-EffectiveResolution $S $Id $valAt }   # v3.81.2: na lib.ps1, a mesma regra do quadro
    $resolved = { param([string]$Id) $r = & $effRes $Id; [bool]($r -and $r.value -and -not $r.stale) }
    # v3.65.9 (garden S6, 19:44: S6-F10 e S6-F15 com routed 4 depois de 2 disparos reais do QA, e cada rodada caindo num ponto
    # diferente). O contador do dono conta DISPAROS, não passagens do next: a mesma rodada do validation.md com a mesma
    # resolução é o mesmo disparo (o next repetido pela G20, pelo wait ou pelo /clear não soma). E conta repetição, não
    # progresso: a falha dos cenários do achado (SC citados, status e detalhe do passo no result.json do aceite) que mudou
    # desde o disparo anterior zera a conta para 1 — a correção avançou e a falha nova é outra.
    $failSig = {
        param($f)
        if (-not $aj -or -not $f) { return '' }
        $ids = @([regex]::Matches("$($f.text) $($f.task)", 'SC-\d+') | ForEach-Object { $_.Value } | Sort-Object -Unique)
        if (-not $ids.Count) { return '' }
        return (@($ids | ForEach-Object {
            $sc = $_; $rr = @(@($aj.results) | Where-Object { [string]$_.id -eq $sc }) | Select-Object -First 1
            if (-not $rr) { "$sc=?" } else { $d = ((([string]$rr.detail) -replace '\d+', '#') -replace '\s+', ' ').Trim(); if ($d.Length -gt 160) { $d = $d.Substring(0, 160) }; "$sc=$([string]$rr.status):$d" }
        }) -join ' | ')
    }
    $bumpRouted = {
        param([string]$Key, $f)
        $fid = ($Key -split '/')[0]; $rz = Get-FindingResolution $S $fid
        $disp = "$($valAt.ToString('s'))|$(if ($rz -and $rz.at) { ([datetime]$rz.at).ToString('s') })"
        if ([string]$gate.routedAt[$Key] -eq $disp) { return }
        $fs = & $failSig $f
        $cur = [int]$(if ($gate.routed.Contains($Key)) { $gate.routed[$Key] } else { 0 })
        $moved = $fs -and $gate.routedFail.Contains($Key) -and [string]$gate.routedFail[$Key] -and [string]$gate.routedFail[$Key] -ne $fs
        $gate.routed[$Key] = $(if ($moved) { 1 } else { $cur + 1 })
        if ($moved -and $gate.escalated.Contains($Key)) { $gate.escalated.Remove($Key) }
        if ($moved -and $gate.escalated.Contains("$Key/po")) { $gate.escalated.Remove("$Key/po") }   # v3.65.13: o degrau 2 também recomeça
        $gate.routedAt[$Key] = $disp; $gate.routedFail[$Key] = $fs
    }
    foreach ($k in $supersededBy.Keys) { if (@($qsRows | Where-Object { $_.Id -eq $k -and $_.Mark -ne $E.Done }).Count) { Out "  nota: a $k conta como substituída pela $($supersededBy[$k]) (o plano dela declara **Corrige:** $k) — não segura o portão" } }
    # v3.64.0 (item 8 B): achados novos para uma correção já aberta — a linha dela ganha os IDs e o Arquiteto emenda o plano
    # (o plano foi escrito para outros achados: no piloto, a Q-S6e só podia tocar a ferramenta do alvo, e os achados de código
    # pediam o app). Nunca uma Q-S nova ao lado da aberta.
    $toOpenQ = {
        param([string]$What, [string]$IdsTxt)
        $q = @($qsOpen | Sort-Object { $_.Id } -Descending)[0]
        $planQ = if ($q.Plan -and $q.Plan -notmatch '^plan/?$') { ".team-project/sprints/$n/$($q.Plan)" } else { '(sem plano ainda)' }
        Out "PRÓXIMA AÇÃO: incluir $What na $($q.Id) — a correção do portão já aberta ($($q.Mark)); não abra outra Q-S$n (v3.64.0)"
        Say 'A revisão final encontrou problemas no app; eles vão para a correção que já está aberta, e o arquiteto ajusta o plano dela.'
        Out "  1. a sessão acrescenta $IdsTxt na coluna Task da linha da $($q.Id) no quadro (é por eles que o portão sabe o que ela corrige)"
        Out "  2. $(Get-AgentLine 'architect') — prompt: `"/arc question — emende o plano $planQ da $($q.Id) para cobrir $IdsTxt (leia .team-project/sprints/$n/validation.md, só esses achados$(if ($diag) { ", e o diagnóstico $diagRel" })): passos, **Arquivos tocados:** e **Cenários:** (só os cenários citados nesses achados — o de outro achado fica no portão, v3.65.14); registre a inclusão no bloco **Decisão do stakeholder (<data> · portão):**, com **Origem:** e **Lição:** como na decisão de GAP — não em **Plano corrigido durante a execução:**, que é só erro do próprio plano (v3.65.0). Depois rode $plugin/plan.ps1 -Plan $planQ e volte em até 10 linhas.`""
        Out "  3. depois: run.ps1 next$(if ($q.Mark -eq $redQ) { " — a $($q.Id) está 🔴 ($(& $blockWhy $q.Id)): o next leva ao destravamento dela" })"
        exit 0
    }

    # A rodada focada (D): o que mudou desde a última rodada disparada — só essas frentes e os achados abertos vão ao QA.
    $revise = {
        param([string]$Reason)
        $j = $gate.judged
        $stale = @(); $kept = @()
        $codeStale = -not $j -or [string]$j.prod -ne [string]$prodNow -or [string]$j.quality -ne $(if ($qj) { [string]$qj.at } else { '' })
        $funcStale = $hasTarget -and (-not $j -or [string]$j.accept -ne $(if ($aj) { [string]$aj.at } else { '' }) -or [string]$j.scn -ne [string]$scnNow)
        if ($funcStale) { $stale += 'functional' } elseif ($hasTarget) { $kept += 'functional' }
        foreach ($fr in 'measured', 'review', 'security') { if ($codeStale) { $stale += $fr } else { $kept += $fr } }
        $openF = @($vf.Findings.Values | Where-Object { $_.state -eq 'open' } | ForEach-Object { $_.id })
        $k = & $copyProof
        # v3.65.11 (item 4 da revisão do QA; garden S6: 15 rodadas, cada instância nova relendo as 324 linhas do validation.md):
        # a rodada focada lê o resumo dos achados abertos e o último veredito, não o arquivo inteiro.
        $sumRel = "$proofRel/abertos.md"
        $lastV = @([regex]::Matches((Read-Text $val), '(?m)^\*\*Veredito[^\r\n]*$'))
        $sumMd = "# Rodada $roundNow — o que julgar`n`n**Último veredito:** $(if ($lastV.Count) { ($lastV[$lastV.Count - 1].Value -replace '^\*\*Veredito[^*]*:\*\*\s*', '').Trim() } else { '—' })`n`n## Achados abertos`n`n| ID | Task | Achado | Cause | Resolução do dono |`n|---|---|---|---|---|`n"
        foreach ($fo in @($vf.Findings.Values | Where-Object { $_.state -eq 'open' })) {
            $rz = Get-FindingResolution $S $fo.id
            $sumMd += "| $($fo.id) | $($fo.task) | $(([string]$fo.text) -replace '\|', '/') | $($fo.cause) | $(if ($rz -and $rz.value) { "$($rz.value): $((& $short $rz.text) -replace '\|', '/') (gate/$($fo.id).md)" } else { '—' }) |`n"
        }
        if (-not $openF.Count) { $sumMd += "| — | — | nenhum achado aberto | — | — |`n" }
        New-Item -ItemType Directory -Force (Join-Path $S "proof/$sid/round-$roundNow") | Out-Null
        [System.IO.File]::WriteAllText((Join-Path $S "proof/$sid/round-$roundNow/abertos.md"), $sumMd, (New-Object System.Text.UTF8Encoding($false)))
        Out "PRÓXIMA AÇÃO: validação do sprint $n — revisar o veredito (QA, instância nova, rodada $roundNow focada): $Reason"
        Say 'Revisão final: a qualidade está conferindo só o que a correção mudou.'
        Out "  frentes a julgar: $(if ($stale.Count) { $stale -join ', ' } else { 'nenhuma (só os achados)' }) · ficam como estavam: $(if ($kept.Count) { $kept -join ', ' } else { '—' }) · achados abertos: $(if ($openF.Count) { $openF -join ', ' } else { 'nenhum' })"
        Out "  prova da rodada: .team-project/$proofRel/ ($k arquivo(s)) · resumo dos achados abertos: .team-project/$sumRel"
        Out "  $(Get-AgentLine 'quality-assurance')"
        $resTxt = if (Test-Path -LiteralPath (Join-Path $S 'gate')) { ', as resoluções dos donos em .team-project/sprints/' + $n + '/gate/' } else { '' }
        Out "  prompt: `"/qa sprint $n — rodada $roundNow, focada: leia .team-project/$sumRel (os achados abertos, as resoluções e o último veredito — não releia o validation.md inteiro: para acrescentar a rodada, leia só as últimas 30 linhas dele), $proofTxt$resTxt$diagTxt e o diff das Tasks Q-S$n. Julgue SÓ as frentes $(if ($stale.Count) { $stale -join ', ' } else { '(nenhuma — a base de todas é a mesma)' }) e os achados $(if ($openF.Count) { $openF -join ', ' } else { '(nenhum aberto)' }); $(if ($kept.Count) { "as frentes $($kept -join ', ') ficam como estavam (a base delas não mudou) — não as reabra" } else { 'todas as frentes venceram' }). Acrescente no fim de .team-project/sprints/$n/validation.md a seção ## Rodada $roundNow com a tabela | ID | Task | Achado | Onde | Cause | Owner | State | Fecha com | Evidência | (Fecha com: em cada achado environment, o comando ou a prova que o fecha — quality.ps1 -Id S$n para a régua ou a medição, accept.ps1 -Task S$n -Resume ou target.ps1 -Repair para o alvo, ou o comando do projeto; o next roteia por ela, v3.70.2; ID S$n-F<k>; Cause code|design|scenario|screen|requirement|environment|executor (executor = a ferramenta de prova do plugin falhou, não o app nem o .scn), UMA por achado, na coluna — não dentro do ID; State open|fixed|debt|wontfix; prova que não vale — o app do aceite não é o que a correção provou, ou a medição é de antes dela — é Cause environment com 'prova velha' no Achado, nunca code nem só no texto do veredito, v3.65.11)$(if (-not $vf.HasTable) { " — o validation.md ainda está no formato anterior à v3.63.0 (achados sem a coluna Cause): reescreva nessa tabela CADA achado antigo ainda aberto, com ID S$n-F<k> novo e uma causa (o que já foi resolvido fica como está)" }) e a linha **Veredito (rodada $roundNow):** ✅ | ⚠️ | ❌ — não apague a rodada anterior. Não rode build nem o app. Volte em até 15 linhas.`""
        Out "  depois: run.ps1 next"
        exit 0
    }

    # ---------- validation.md no formato anterior à v3.63.0: o caminho de antes ----------
    # v3.64.0 (item 8 C): o diagnóstico do operator sobre o aceite também é informação nova para o veredito — no piloto, o das
    # 20:16 separava APP e PLANO, e o validation.md das 15:38 seguia valendo porque só o result.json contava.
    $diagAbs = Join-Path $Root $diagRel
    $measFiles = @($qr, $ar, $diagAbs | Where-Object { Test-Path -LiteralPath $_ })
    $newestMeas = { @($measFiles | ForEach-Object { [pscustomobject]@{ At = (Get-Item -LiteralPath $_).LastWriteTime; Diag = ($_ -eq $diagAbs) } } | Sort-Object At -Descending) }
    if (-not $vf.HasTable) {
        $nm = @(& $newestMeas)
        if ($nm.Count -and $nm[0].At -gt $valAt) { & $revise $(if ($nm[0].Diag) { 'o diagnóstico do aceite é mais novo que o validation.md' } else { 'a medição é mais nova que o validation.md' }) }
        # v3.64.0 (item 8 B): com uma correção aberta, os achados vão para ela.
        if ($qsOpen.Count) { & $toOpenQ "os achados 'Volta para: dev' do validation.md" "os números dos achados 'Volta para: dev' da última rodada do validation.md" }
        $qs = @($qsRows | ForEach-Object { $_.Id })
        $qid = if (-not $qs.Count) { "Q-S$n" } else { $sfx = @($qs | ForEach-Object { if ($_ -match '([a-z])$') { [int][char]$Matches[1] } else { [int][char]'a' } } | Sort-Object -Descending)[0]; "Q-S$n" + [char]($sfx + 1) }
        Out "PRÓXIMA AÇÃO: abrir $qid — correção do portão (validation.md: veredito $vv, sem decisão do PO; formato anterior à v3.63.0, sem a tabela de achados com Cause)"
        Say $(if ($vv -eq $E.Warn) { 'A revisão final encontrou pontos a melhorar. O dono do produto decide se aceita como pendência para depois; se não, abro uma tarefa de correção.' } else { 'A revisão final encontrou problemas que precisam de correção antes da apresentação; abrindo uma tarefa de correção.' })
        Out "  1. a sessão grava a linha da $qid no quadro, seção '## Correção do portão — sprint $n' (a tabela das Histórias: ID, Task, Est., Dono, Depende de, Plano, Evidência, Cenários…), marcador $todoMk, com os achados 'Volta para: dev' do validation.md"
        Out "  2. achado com 'Volta para: Arquiteto' → /arc question (instância nova) com o caminho do validation.md"
        Out "  3. depois: run.ps1 next — o Arquiteto escreve o plano de correção (template fix-plan ou plano enxuto) e o executor de Task conduz a $qid; fechada, o operator mede de novo e o QA revisa o veredito. O ✅ das Tasks originais não muda (R25)"
        if ($vv -eq $E.Warn) { Set-AskRoute $Root 'portao' $sid 'veredito ⚠️ do portão: o PO aceita como dívida (formulário)'; Out "  ⚠️ que o PO aceita como dívida (formulário): a sessão grava no validation.md **Decisão do PO:** aceito com dívida — <motivo e onde a dívida está registrada>; com ela o portão passa (❌ nunca passa)" }
        exit 0
    }

    # ---------- F · rota por causa ----------
    $open = @($vf.Findings.Values | Where-Object { $_.state -eq 'open' })
    $bad = @($open | Where-Object { -not $_.cause -or $_.cause.StartsWith('?') -or $script:Causes -notcontains $_.cause -or $_.cause -in 'appearance', 'process' })
    if ($bad.Count) {
        Out "PRÓXIMA AÇÃO: validação do sprint $n — o QA classifica $(($bad | ForEach-Object { "$($_.id) ($(if ($_.cause) { $_.cause } else { 'sem causa' }))" }) -join ', ') (instância nova; sem a causa não há dono)"
        Out "  $(Get-AgentLine 'quality-assurance')"
        Out "  prompt: `"/qa sprint $n — em .team-project/sprints/$n/validation.md, os achados $(($bad | ForEach-Object { $_.id }) -join ', ') estão sem causa válida. Dê a cada um UMA causa na coluna Cause da tabela de achados: code (o app não faz o que a especificação diz), design (o plano está errado), scenario (o .scn está errado), screen (a tela não previa o caso), requirement (o critério está confuso ou mudou), environment (alvo, massa, configuração), executor (a ferramenta de prova do plugin falhou: o toque recusado, 'Position out of bounds', o elemento na tela que o executor não alcança). Só isso: não refaça o julgamento nem rode nada. Volte em até 5 linhas.`""
        exit 0
    }
    # Ambiente que o QA ainda registrou (A): reparo e repetição do aceite — nunca Q-S<n>.
    $envF = @($open | Where-Object { $_.cause -eq 'environment' -and -not (& $resolved $_.id) })
    # v3.69.7 (garden S8, 06/12): o S8-F7 era a régua de qualidade nunca gravada (Cause environment, dono operator). O portão
    # mandava reparar o alvo e repetir o aceite — três vezes, o aceite 64/64 e o achado aberto. O ambiente da MEDIÇÃO (a régua,
    # o quality.ps1, o growth.md) se resolve medindo: gravar a régua se falta e medir a qualidade contra ela.
    # v3.70.2 (R-C): o achado vai pelo que o QA escreveu na coluna **Fecha com** — quality.ps1 (ou a régua) mede, accept.ps1 ou
    # target.ps1 repara e repete, outro comando o operator roda. v3.70.3: a expressão da v3.69.7 sobre o texto saiu; sem a coluna, o
    # achado de ambiente vai ao reparo, e o reparo que não anda é laço (R-B: Arquiteto na 3ª vez).
    $isQm = { param($f) [bool]($f.closes -and $f.closes -match '(?i)quality\.ps1|baseline') }
    $envQ = @($envF | Where-Object { & $isQm $_ })
    if ($envQ.Count) {
        $idsQ = ($envQ | ForEach-Object { $_.id }) -join ', '
        foreach ($it in $envQ) { & $bumpRouted $it.id $it }; Set-GateState $S $gate
        $hasBase = Test-Path -LiteralPath $qBaseP
        if (@($envQ | Where-Object { [int]$gate.routed[$_.id] -gt 2 }).Count) {
            Add-RunLog $S $n $sid "portão: $idsQ (régua de qualidade) voltou depois de 2 medições → Arquiteto (degrau 1), antes do stakeholder (v3.69.7)" (& $short (($envQ | ForEach-Object { "$($_.id): $($_.text)" }) -join '; ')) "sprints/$n/gate.json"
            Out "PRÓXIMA AÇÃO: validação do sprint $n — $idsQ (régua de qualidade) voltou depois de 2 medições → /arc question (degrau 1, instância nova; v3.69.7)"
            Say 'Revisão final: a medição da qualidade continua com um ponto aberto. O arquiteto vai olhar a causa antes de qualquer pergunta a você.'
            Out "  $(Get-AgentLine 'architect')"
            Out "  prompt: `"/arc question — degrau 1 do portão do sprint ${n}: $idsQ (ambiente da medição de qualidade) seguem abertos depois de 2 medições. Leia os achados em .team-project/sprints/$n/validation.md, .team-project/quality/baseline.json, .team-project/quality/$n/$sid/result.md e o quality.measure do guards.json. Decida: a régua ou a medida estão erradas (conserte a configuração e rode $plugin/quality.ps1 -Id $sid), ou o achado é outra causa. Grave **Resolution:** done|debt — <a decisão> em cada gate/<ID>.md. Volte em até 10 linhas.`""
            Out "  depois: run.ps1 next"
            exit 0
        }
        Add-RunLog $S $n $sid "portão: $idsQ de ambiente da medição (régua de qualidade) → operator mede a qualidade$(if (-not $hasBase) { ' depois de gravar a régua' }); sem reparo do alvo nem aceite (v3.69.7)" (& $short (($envQ | ForEach-Object { "$($_.id): $($_.text)" }) -join '; ')) "quality/$n/$sid/"
        Out "PRÓXIMA AÇÃO: validação do sprint $n — $idsQ de ambiente da medição: $(if (-not $hasBase) { 'gravar a régua e ' })medir a qualidade contra ela (operator); sem reparo do alvo nem aceite, não abre Q-S$n (v3.69.7)"
        Say 'Revisão final: falta medir a qualidade do código contra a régua do projeto. O time está fazendo isso; você não precisa fazer nada.'
        Out "  $(Get-AgentLine 'operator')"
        Out "  prompt: `"Chamador: sessão $sid — Rode na raiz: $(if (-not $hasBase) { "$plugin/quality.ps1 -Baseline -Init e depois " })$plugin/quality.ps1 -Id $sid (passa de 2 min: rode-o pelo $plugin/detach.ps1 -Dir .team-project/operator/$n/$sid-quality -Command com o quality entre aspas escapadas por crase; exit 3 = ainda roda: chame o MESMO comando de novo). Depois grave .team-project/sprints/$n/gate/<ID>.md para $idsQ com a linha **Resolution:** done — <a régua usada e a linha de resumo da medição>. Devolva o caminho do result.md e a linha de resumo.`""
        Out "  depois: run.ps1 next"
        exit 0
    }
    # v3.70.2: o "Fecha com" que não é medição nem reparo do alvo (seed, migração, um script do projeto) — o operator roda o que ele diz
    $envO = @($envF | Where-Object { $_.closes -and -not (& $isQm $_) -and $_.closes -notmatch '(?i)accept\.ps1|target\.ps1|-Repair\b' })
    if ($envO.Count) {
        $idsO = ($envO | ForEach-Object { $_.id }) -join ', '
        foreach ($it in $envO) { & $bumpRouted $it.id $it }; Set-GateState $S $gate
        Add-RunLog $S $n $sid "portão: $idsO de ambiente → operator roda o que a coluna Fecha com diz; sem reparo do alvo (v3.70.2)" (& $short (($envO | ForEach-Object { "$($_.id): $($_.closes)" }) -join '; ')) "sprints/$n/validation.md"
        Out "PRÓXIMA AÇÃO: validação do sprint $n — $idsO de ambiente: rodar o que a coluna Fecha com diz (operator); não abre Q-S$n (v3.70.2)"
        Say 'Revisão final: falta um passo de preparo que o time já sabe qual é. O time está fazendo isso; você não precisa fazer nada.'
        Out "  $(Get-AgentLine 'operator')"
        Out "  prompt: `"Chamador: sessão $sid — Rode na raiz, para cada achado, o que a coluna Fecha com de .team-project/sprints/$n/validation.md diz: $(($envO | ForEach-Object { "$($_.id) → $($_.closes)" }) -join '; '). Comando que passa de 2 min: pelo $plugin/detach.ps1. Depois grave .team-project/sprints/$n/gate/<ID>.md de cada um com a linha **Resolution:** done — <o que rodou e a linha de resumo>. Devolva o resumo de cada um.`""
        Out "  depois: run.ps1 next"
        exit 0
    }
    if ($envF.Count -and $hasTarget) {
        Out "PRÓXIMA AÇÃO: validação do sprint $n — $(($envF | ForEach-Object { $_.id }) -join ', ') de ambiente: reparar o alvo e repetir o aceite (operator); não abre Q-S$n"
        Out "  $(Get-AgentLine 'operator')"
        Out "  prompt: `"Chamador: sessão $sid — Rode na raiz: $plugin/target.ps1 -Target $tn -Repair e $plugin/accept.ps1 -Task $sid -Resume. Depois grave .team-project/sprints/$n/gate/<ID>.md para $(($envF | ForEach-Object { $_.id }) -join ', ') com a linha **Resolution:** done — <o que o reparo resolveu e o resumo do accept>. Devolva o caminho do result.md e a linha de resumo.`""
        Out "  depois: run.ps1 next"
        exit 0
    }
    # v3.66.0 (R36, item G): o dono, o comando e o rótulo de cada causa vêm da matriz de impasses (hooks/impasses.json → causes e
    # roles) — antes, este mapa e o do run.ps1 eram dois lugares da mesma regra.
    $owners = @{}; foreach ($ck in 'requirement', 'screen', 'design', 'scenario', 'executor') { $ro = Resolve-ImpasseOwner $ck; if ($ro) { $owners[$ck] = @($ro.Role, $ro.Command, $ro.Label) } }
    # v3.65.13 (garden SC-142: o teste não voltava ao topo da lista, e a sessão perguntou ao stakeholder qual passo usar). Os
    # contornos de um cenário que não chega ao elemento, em ordem — "não há como" só depois de passar por eles, citando os verbos
    # de standards/scenario-language.md que conferiu.
    $contornos = "Antes de dizer que não há como, passe por estes contornos, em ordem: (1) abra a captura *-falha.png e a mensagem do passo — o elemento está fora da tela, coberto, desabilitado ou em outra tela? (2) volte a tela ao estado inicial antes do passo (restart; back; tocar em outra aba e voltar) — o estado vem dos passos anteriores; (3) reordene os passos, ou divida o cenário em dois, cada um partindo da tela inicial; (4) prepare o estado com seed, em vez de navegar até ele. Quem disser que a linguagem não permite cita os verbos de standards/scenario-language.md que conferiu"
    # Escolher entre passos de teste não é pergunta do stakeholder: o que não muda o produto, o time decide (R9).
    $toPoLine = "Se nenhuma saída técnica serve e a decisão é de produto (aceitar o caso sem prova como dívida, adiar, mudar a tela), não leve ao stakeholder: grave em gate/<ID>.md a linha **Para o PO:** <a decisão e as opções> — o portão leva ao PO, que decide ou sobe só o que muda o produto"
    foreach ($c in @($script:CauseOrder | Where-Object { $_ -ne 'code' })) {
        $items = @($open | Where-Object { $_.cause -eq $c -and -not (& $resolved $_.id) })
        if (-not $items.Count) { continue }
        $o = $owners[$c]
        foreach ($it in $items) { & $bumpRouted $it.id $it }
        Set-GateState $S $gate
        $again = @($items | Where-Object { [int]$gate.routed[$_.id] -gt 2 })
        if ($again.Count) {
            # v3.65.9 (garden S6, 19:44): esgotado o dono, o degrau 1 é o Arquiteto (uma vez por achado), com o histórico das
            # resoluções e o diagnóstico — ele pode trocar a causa. O stakeholder só entra se o achado voltar depois disso, e
            # o achado de desenho (o dono já é o Arquiteto) ou de requisito (o PO já é o degrau 1) vai direto a ele.
            # o mesmo disparo do Arquiteto (next repetido antes de ele gravar) reimprime o dele, não o formulário
            $toArc = @($again | Where-Object { $c -notin 'design', 'requirement' -and (-not $gate.escalated.Contains($_.id) -or [string]$gate.escalated[$_.id] -eq [string]$gate.routedAt[$_.id]) })
            if ($toArc.Count) {
                foreach ($it in $toArc) { $gate.escalated[$it.id] = [string]$gate.routedAt[$it.id] }
                Set-GateState $S $gate
                $ids9 = ($toArc | ForEach-Object { $_.id }) -join ', '
                $hist = ($toArc | ForEach-Object { "$($_.id): .team-project/sprints/$n/gate/$($_.id).md" }) -join '; '
                Add-RunLog $S $n $sid "portão: $ids9 ($($o[2])) voltou depois de 2 resoluções de $($o[1]) → Arquiteto (degrau 1), antes do stakeholder" (& $short (($toArc | ForEach-Object { "$($_.id): $($_.text)" }) -join '; ')) "sprints/$n/gate.json"
                Out "PRÓXIMA AÇÃO: validação do sprint $n — $ids9 ($($o[2])) voltou depois de 2 resoluções de $($o[1]) → /arc question (degrau 1, instância nova; o stakeholder só se voltar de novo — v3.65.9)"
                Say 'Revisão final: um teste continua falhando depois de duas correções. O arquiteto vai olhar a causa de novo antes de qualquer pergunta a você.'
                Out "  $(Get-AgentLine 'architect')"
                Out "  prompt: `"/arc question — degrau 1 do portão do sprint ${n}: $ids9 ($($o[2])) voltou abertos depois de 2 resoluções de $($o[1]). Leia o histórico das resoluções ($hist), os achados em .team-project/sprints/$n/validation.md, a prova em .team-project/sprints/$n/proof/$sid/ e o diagnóstico do operator $diagRel, se houver. Decida a causa de verdade (a do validation.md pode estar errada: ambiente, código, desenho, cenário ou executor — a ferramenta de prova do plugin; executor vai também a $plugin/impasse.ps1 occurrence -Part <ID do achado> -Text `"<o sintoma>`") e o que muda. $(if ($c -in 'scenario', 'executor') { "$contornos. " })Grave, sem apagar o que já está lá, a linha **Resolution:** done|code — <a decisão e o porquê> em cada gate/<ID>.md; com code, a linha **Scenario:** se o .scn também muda. $toPoLine. Volte em até 15 linhas.`""
                Out "  depois: run.ps1 next"
                exit 0
            }
            # v3.65.13 · degrau 2: o PO, antes do stakeholder (R9: dev → Arquiteto; funcional → PO; estratégico → stakeholder).
            # Uma vez por achado; o achado de requisito já tem o PO como dono. O mesmo disparo (next repetido antes de ele gravar)
            # reimprime o dele.
            $toPo = @($again | Where-Object { $c -ne 'requirement' -and -not (Get-FindingEscalation $S $_.id).pending -and (-not $gate.escalated.Contains("$($_.id)/po") -or [string]$gate.escalated["$($_.id)/po"] -eq [string]$gate.routedAt[$_.id]) })
            if ($toPo.Count) {
                foreach ($it in $toPo) { $gate.escalated["$($it.id)/po"] = [string]$gate.routedAt[$it.id] }
                Set-GateState $S $gate
                $idsP = ($toPo | ForEach-Object { $_.id }) -join ', '
                $histP = ($toPo | ForEach-Object { "$($_.id): .team-project/sprints/$n/gate/$($_.id).md" }) -join '; '
                Add-RunLog $S $n $sid "portão: $idsP ($($o[2])) voltou depois de $($o[1])$(if ($c -ne 'design') { ' e do Arquiteto' }) → PO (degrau 2), antes do stakeholder" (& $short (($toPo | ForEach-Object { "$($_.id): $($_.text)" }) -join '; ')) "sprints/$n/gate.json"
                Out "PRÓXIMA AÇÃO: validação do sprint $n — $idsP ($($o[2])) sem resolução que se sustente depois de $($o[1])$(if ($c -ne 'design') { ' e do Arquiteto' }) → /po (degrau 2, instância nova; o stakeholder só com o que muda o produto — v3.65.13)"
                Say 'Revisão final: um ponto continua aberto depois das correções técnicas. O dono do produto decide o que fazer com ele antes de qualquer pergunta a você.'
                Out "  $(Get-AgentLine 'product-owner')"
                Out "  prompt: `"/po — degrau 2 do portão do sprint ${n}: $idsP ($($o[2])) voltou abertos depois de $($o[1])$(if ($c -ne 'design') { ' e da decisão do Arquiteto' }). Leia o histórico ($histP — inclusive a linha **Para o PO:**, se houver) e só esses achados em .team-project/sprints/$n/validation.md. Decida o que é do produto dentro do que o stakeholder já aprovou: aceitar o caso como dívida (**Resolution:** debt — <o motivo e o lugar no Product Backlog>) ou mandar fazer de outro jeito (**Resolution:** done — <a decisão>). Só sobe ao stakeholder o estratégico — muda o escopo, o que o usuário vê fora do que foi aprovado, o prazo, ou um risco que você não pode assumir: aí grave **Stakeholder:** <a pergunta, com as opções> — **Muda para o usuário:** <o que muda em cada opção>. Escolher entre dois passos de teste, um contorno ou a ferramenta de prova não muda o produto: decida você. Grave em cada gate/<ID>.md, sem apagar o que está lá. Volte em até 10 linhas.`""
                Out "  depois: run.ps1 next"
                exit 0
            }
            $askA = @($again | ForEach-Object { $e = Get-FindingEscalation $S $_.id; if ($e.pending) { "$($_.id): $($e.ask) (muda para o usuário: $($e.impact))" } })
            # v3.68.2 (F8): o PO subiu → portão (gate, a pergunta dele); sem a pergunta do PO, é bloqueio depois dos degraus 1 e 2
            # (o Arquiteto e o PO já passaram por aqui), não um portão de aprovação.
            if ($askA.Count) { Set-AskRoute $Root 'portao' $sid "o PO subiu ao stakeholder: $($askA -join '; ')" -Evidence 'degrau 2 do portão: o PO gravou **Stakeholder:** no gate/<ID>.md' }
            else { Set-AskRoute $Root 'bloqueio' $sid "$($o[2]): $($o[1]) disparado 2 vezes sem uma resolução que se sustente para $(($again | ForEach-Object { $_.id }) -join ', ')$(if ($c -ne 'requirement') { ', nem depois do PO' })" -Evidence "degrau 1 (Arquiteto) e degrau 2 (PO) do portão, gate.json → escalated" }
            if ($askA.Count) {
                Out "PRÓXIMA AÇÃO: formulário ao stakeholder — a pergunta que o PO subiu (degrau 3: muda o produto): $($askA -join '; ')"
                Out "  formulário: parta da pergunta do PO e do que muda para o usuário em cada opção; grave a resposta em .team-project/sprints/$n/gate/<ID>.md (**Resolution:** done|code|debt — <a decisão do stakeholder>)"
                exit 0
            }
            Out "PRÓXIMA AÇÃO: formulário ao stakeholder — $(($again | ForEach-Object { $_.id }) -join ', ') ($($o[2])) sem resolução que se sustente depois de 2 disparos de $($o[1])$(if ($c -notin 'design', 'requirement') { ', da decisão do Arquiteto (degrau 1)' })$(if ($c -ne 'requirement') { ' e da do PO (degrau 2)' }) (a rodada seguinte manteve o achado aberto, na mesma falha): decidir à mão (gravar .team-project/sprints/$n/gate/<ID>.md) ou aceitar como dívida"
            exit 0
        }
        # v3.65.5: a resolução que a rodada seguinte desmentiu vai no prompt — o dono não repete a mesma correção.
        $staleTxt = { param($id) $r = & $effRes $id; if ($r -and $r.value -and $r.stale) { " [a resolução anterior ($($r.value): $(& $short $r.text)) não se sustentou: a última rodada do validation.md manteve o achado aberto — corrija de outro jeito]" } else { '' } }
        $list = ($items | ForEach-Object { "$($_.id) ($($_.task)): $(& $short $_.text)$(& $staleTxt $_.id)" }) -join '; '
        $resLine = "grave, para cada achado, .team-project/sprints/$n/gate/<ID>.md com a linha **Resolution:** done|code$(if ($c -eq 'requirement') { '|debt' }) — <o que decidiu ou mudou> (done = resolvido sem mudar o app; code = o app precisa mudar, e a Q-S$n vai citar o achado$(if ($c -eq 'requirement') { '; debt = aceito como dívida, com o lugar no Product Backlog' })). Com code, se depois da mudança do app o .scn também precisa mudar, acrescente a linha **Scenario:** <os SC e o que muda em cada um> — o portão manda o QA aplicá-la quando a Q-S$n fechar, antes da rodada nova (v3.65.5)"
        Out "PRÓXIMA AÇÃO: validação do sprint $n — $($o[2]): $(($items | ForEach-Object { $_.id }) -join ', ') → $($o[1]) (instância nova; ordem requirement → screen → design → scenario → code)"
        Say $(switch ($c) { 'requirement' { 'A revisão final achou um ponto de regra ou de critério: o dono do produto vai decidir.' } 'screen' { 'A revisão final achou um caso que a tela não previa: o UX vai ajustar a especificação da tela.' } 'design' { 'A revisão final achou um ponto de desenho técnico: o arquiteto vai decidir.' } 'executor' { 'A revisão final achou uma falha da ferramenta de teste do time, não do app: a qualidade registra para corrigir a ferramenta e contorna no teste.' } default { 'A revisão final achou um teste desatualizado: a qualidade vai corrigir o teste.' } })
        # v3.68.2 (F4): a rota espera o PO — o formulário só com o que ele subir (impasse.ps1 ladder), não antes de ele decidir.
        if ($c -eq 'requirement') {
            Set-AskRoute $Root 'portao' $sid 'achado de requisito do portão: o PO decide; o que for do stakeholder vem em formulário' -WaitsFor 'po'
            Out "  o PO devolveu STAKEHOLDER: <pergunta> → $plugin/impasse.ps1 ladder -Summary `"<o que o PO subiu>`" -Text `"<a pergunta em linguagem simples>`" e só então o formulário (a G24 recusa antes)"
        }
        Out "  $(Get-AgentLine $o[0])"
        $task = switch ($c) {
            'requirement' { "decida cada achado de requisito do portão do sprint ${n}: $list. O que é decisão do stakeholder (muda o que o usuário vê ou faz, ou o escopo), devolva na primeira linha STAKEHOLDER: <a pergunta e as opções> — a sessão leva em formulário e grava a resolução com a resposta" }
            'screen' { "revise a especificação da tela de cada achado do portão do sprint ${n}: $list. Acrescente o caso que faltou (estado, layout, fluxo) na especificação da tela, sem mudar o app" }
            'design' { "decida cada achado de desenho do portão do sprint ${n}: $list. A decisão fica registrada (architect/decisions/S$n.md); correção no app vai na Q-S$n, com o plano de correção" }
            'executor' { "a ferramenta de prova do plugin falhou nestes achados do portão do sprint ${n} (o app e o .scn não são a causa): $list. Primeiro registre cada um com $plugin/impasse.ps1 occurrence -Part <ID do achado> -Text `"<o SC, o passo, a mensagem do executor e o que a captura mostra>`" (o script grava em .team-project/note.md; o /review leva ao plugin). Depois contorne no .scn, só no cenário citado, sem perder o que ele prova. $contornos. Rode $plugin/accept.ps1 -ParseOnly; o operator mede de novo só esse cenário. $toPoLine" }
            default { "corrija o .scn de cada achado de cenário do portão do sprint ${n}: $list. Só o cenário citado; rode $plugin/accept.ps1 -ParseOnly; o operator mede de novo só esse cenário. $contornos. Se a falha é da própria ferramenta (o toque recusado, 'Position out of bounds', o elemento na tela que o executor não alcança), a causa é executor: troque a Cause no validation.md e registre com $plugin/impasse.ps1 occurrence -Part <ID do achado> -Text `"<o sintoma>`". $toPoLine" }
        }
        Out "  prompt: `"$($o[1]) — $task. Leia .team-project/sprints/$n/validation.md (só os achados citados) e a prova em .team-project/sprints/$n/proof/$sid/. Depois, $resLine. Volte em até 15 linhas.`""
        Out "  depois: run.ps1 next"
        exit 0
    }
    # code: os achados de código e os que o dono resolveu como 'code' — cada um citado por uma Q-S<n> do quadro.
    $codeF = @($open | Where-Object { $_.cause -eq 'code' -or ($(& $resolved $_.id) -and (& $effRes $_.id).value -eq 'code') })
    # v3.65.5 · a metade do teste: a resolução code que também muda o .scn, com a(s) Q-S que a cobrem fechada(s) → o QA aplica a
    # parte do cenário ANTES da rodada nova (no piloto, o S6-F10 e o S6-F15 ficaram com o app pronto e o .scn antigo).
    $scnHalf = @($codeF | Where-Object { $cov = @(& $qsOf $_.id); $cov.Count -and -not @($cov | Where-Object { $_.Mark -ne $E.Done }).Count -and (Get-FindingScenarioPart $S $_.id).need })
    if ($scnHalf.Count) {
        foreach ($it in $scnHalf) { & $bumpRouted "$($it.id)/scn" $null }   # v3.65.9: disparo, não passagem do next
        Set-GateState $S $gate
        $againS = @($scnHalf | Where-Object { [int]$gate.routed["$($_.id)/scn"] -gt 2 })
        if ($againS.Count) {
            # v3.68.2 (F8): o /qa que não aplica é falha do time, não portão — degrau 1 antes, com a rota em espera.
            $idsS = ($againS | ForEach-Object { $_.id }) -join ', '
            $curS = Get-AskRoute $Root
            $waitS = $curS -and [string]$curS.task -eq $sid -and $curS.PSObject.Properties['ready'] -and $curS.ready -eq $false
            if ($curS -and [string]$curS.task -eq $sid -and $curS.PSObject.Properties['ready'] -and $curS.ready -eq $true) {
                Out "PRÓXIMA AÇÃO: formulário ao stakeholder — $idsS (parte do cenário da correção): o degrau 1 concluiu ($([string]$curS.evidence))"
                if ($curS.PSObject.Properties['prefix'] -and $curS.prefix) { $script:AskRoutePending = [pscustomobject]@{ N = $curS.pendencia; Prefix = [string]$curS.prefix; Existing = $true } }
                Out "  $(Get-AskFormLine)"
                exit 0
            }
            if (-not $waitS) { Set-AskRoute $Root 'bloqueio' $sid "cenário: /qa disparado 2 vezes sem aplicar a parte do .scn de $idsS" -WaitsFor 'ladder' }
            Out "PRÓXIMA AÇÃO: $idsS (parte do cenário da correção) sem a linha **Scenario applied:** depois de 2 disparos do /qa → degrau 1: Arquiteto (instância nova), antes de qualquer pergunta ao stakeholder"
            Say 'Revisão final: o ajuste dos testes não foi aplicado depois de duas tentativas. O arquiteto vai ver por quê antes de qualquer pergunta a você.'
            Out "  $(Get-AskFormLine $Root)"
            Out "  $(Get-AgentLine 'architect')"
            Out "  prompt: `"/arc question — degrau 1 do portão do sprint ${n}: a parte do .scn de $idsS (gate/<ID>.md, linha **Scenario:**) não foi aplicada depois de 2 disparos do /qa. Leia os gate/<ID>.md e o .scn. Se a parte é aplicável, diga ao QA exatamente o que muda (ou aplique a decisão no gate/<ID>.md, linha **Resolution:**); se a falha é do plugin (o accept.ps1 -ParseOnly recusa o que devia aceitar), registre com $plugin/impasse.ps1 occurrence -Part <ID> -Text `"<o sintoma>`". Sem solução no time: $plugin/impasse.ps1 ladder -Summary `"<o que concluiu>`" -Type accepted-risk -Detail `"<o que fica sem prova>`". Volte em até 10 linhas.`""
            Out '  depois: run.ps1 next'
            exit 0
        }
        $listS = ($scnHalf | ForEach-Object { $qq = (@(& $qsOf $_.id) | ForEach-Object { $_.Id }) -join ', '; "$($_.id) ($($_.task); o app já mudou na $qq): $(& $short (Get-FindingScenarioPart $S $_.id).text)" }) -join '; '
        Out "PRÓXIMA AÇÃO: validação do sprint $n — cenário: aplicar a parte do .scn de $(($scnHalf | ForEach-Object { $_.id }) -join ', ') → /qa (instância nova; a correção do app fechou, o teste ainda é o antigo — sem isso a rodada nova julgaria o mesmo .scn, v3.65.5)"
        Say 'A correção no app ficou pronta; agora a qualidade ajusta os testes que dependiam dela, antes de testar de novo.'
        Out "  $(Get-AgentLine 'quality-assurance')"
        Out "  prompt: `"/qa — aplique a parte do cenário da correção do portão do sprint ${n}: $listS. Só os cenários citados; rode $plugin/accept.ps1 -ParseOnly. Depois acrescente em .team-project/sprints/$n/gate/<ID>.md, sem apagar a linha **Resolution:**, a linha **Scenario applied:** <data> — <os SC e o que mudou em cada um>. O operator mede de novo só o que mudou. Volte em até 10 linhas.`""
        Out "  depois: run.ps1 next"
        exit 0
    }
    # v3.65.5: a Q-S que fechou e já foi julgada não cobre mais o achado code que segue aberto — ele precisa de correção nova.
    # O achado com resolução code que ainda vale (gravada ou completada depois da última rodada) segue coberto pela Q-S dele.
    $uncovered = @($codeF | Where-Object { if (& $resolved $_.id) { -not @(& $qsOf $_.id).Count } else { -not @(& $qsLive $_.id).Count } })
    # v3.65.11: o achado de código cujo cenário passou na correção fechada e falhou no portão, com o mesmo app e a mesma
    # produção, não é código — outra correção repetiria o ciclo. O Arquiteto decide a causa uma vez (estado de partida, massa,
    # oscilação, cenário); a resolução dele governa o que vem depois.
    if ($aContra) {
        # Também o achado coberto pela correção recém-fechada: a rodada do QA julgaria a mesma prova (no garden, a rodada 14).
        $ctr = @($codeF | Where-Object { $f = $_; $ids = @([regex]::Matches("$($f.text) $($f.task)", 'SC-\d+') | ForEach-Object { $_.Value }); @($ids | Where-Object { $aContra.Sc -contains $_ }).Count -and -not $gate.escalated.Contains("$($f.id)/contra") })
        if ($ctr.Count) {
            foreach ($it in $ctr) { $gate.escalated["$($it.id)/contra"] = [string]$aj.at }
            Set-GateState $S $gate
            $idsC = ($ctr | ForEach-Object { $_.id }) -join ', '
            $qaRel = ".team-project/$((((Get-VerifyDir $Root $aContra.Q) -replace '[\\/]verify[\\/]', '/accept/').Substring($Root.Length).TrimStart('\', '/') -replace '\\', '/') -replace '^\.team-project/', '')/result.md"
            Add-RunLog $S $n $sid "portão: $idsC — $($aContra.Sc -join ', ') passou na $($aContra.Q) e falhou no portão com o mesmo app ($($aContra.App)) e a mesma produção → Arquiteto (degrau 1), sem correção nova (v3.65.11)" "$($aContra.Q) de $($aContra.At) × portão de $([string]$aj.at)" "accept/$n/$sid/result.json"
            Out "PRÓXIMA AÇÃO: validação do sprint $n — ${idsC}: o mesmo app passou na $($aContra.Q) e falhou no portão → /arc question (degrau 1, instância nova); não abra Q-S$n (v3.65.11)"
            Say 'Revisão final: o mesmo teste passou na correção e falhou na revisão, com a mesma versão do app. O arquiteto vai ver a causa antes de qualquer nova correção.'
            Out "  $(Get-AgentLine 'architect')"
            Out "  prompt: `"/arc question — degrau 1 do portão do sprint ${n}: $idsC ($($aContra.Sc -join ', ')) passou no aceite da $($aContra.Q) ($qaRel, $($aContra.At)) e falhou no aceite do portão (.team-project/$proofRel/accept/result.md e .team-project/accept/$n/$sid/result.md, $([string]$aj.at)), com o mesmo app ($($aContra.App)) e a mesma produção. Mudar o código de novo não muda esse resultado. Compare as duas rodadas (estado de partida, massa, ordem dos cenários, oscilação do alvo, texto do cenário) e grave, sem apagar o que já está lá, a linha **Resolution:** done|code — <a causa e o porquê> em .team-project/sprints/$n/gate/<ID>.md; done com a causa fora do app (o portão mede de novo ou o QA ajusta o cenário), code só se o app precisa mudar. Volte em até 10 linhas.`""
            Out "  depois: run.ps1 next"
            exit 0
        }
    }
    if ($uncovered.Count -and $qsOpen.Count) { & $toOpenQ "$(($uncovered | ForEach-Object { $_.id }) -join ', ') (causa code)" "os IDs $(($uncovered | ForEach-Object { $_.id }) -join ', ')" }
    if ($uncovered.Count) {
        $qs = @($qsRows | ForEach-Object { $_.Id })
        $qid = if (-not $qs.Count) { "Q-S$n" } else { $sfx = @($qs | ForEach-Object { if ($_ -match '([a-z])$') { [int][char]$Matches[1] } else { [int][char]'a' } } | Sort-Object -Descending)[0]; "Q-S$n" + [char]($sfx + 1) }
        # v3.81.5: achados independentes → uma correção para cada, no mesmo passo; relacionados seguem juntos.
        $grpQ = Group-Findings $uncovered
        if ($grpQ.Count -gt 1) {
            $qLines = @(); $qIds = @(); $lt = if ($qid -match '([a-z])$') { [int][char]$Matches[1] } else { [int][char]'a' }
            foreach ($g1 in $grpQ) {
                if ($lt -gt [int][char]'z') { break }   # o que sobrar abre no next seguinte
                $q1 = if ($qIds.Count) { "Q-S$n" + [char]$lt } else { $qid }
                $sc1 = @($g1 | ForEach-Object { [regex]::Matches([string]$_.text, 'SC-\d+') | ForEach-Object { $_.Value } } | Select-Object -Unique)
                $qIds += $q1; $lt++
                $qLines += "     ${q1}: $((@($g1) | ForEach-Object { $_.id }) -join ', ') na coluna Task · Cenários: $(if ($sc1.Count) { $sc1 -join ', ' } else { 'só os que provam o que eles corrigem' })"
            }
            Out "PRÓXIMA AÇÃO: abrir $($qIds.Count) correções do portão, uma por achado independente (causa code): $($qIds -join ', ') (v3.81.5)"
            Say "A revisão final encontrou $($qIds.Count) problemas separados no app; abrindo uma tarefa de correção para cada um, para que um não atrase o outro."
            Out "  1. a sessão grava uma linha para cada uma no quadro, seção '## Correção do portão — sprint $n' (a tabela das Histórias: ID, Task, Est., Dono, Depende de, Plano, Evidência, Cenários…), marcador ${todoMk}, sem dependência entre elas, com os IDs dela na coluna Task (é por eles que o portão sabe o que cada uma corrige):"
            foreach ($ql in $qLines) { Out $ql }
            Out "  2. depois: run.ps1 next — o Arquiteto escreve um plano por correção e o executor de Task conduz uma de cada vez; fechadas todas, o operator mede de novo só o que mudou e o QA revisa só o que venceu. O ✅ das Tasks originais não muda (R25)"
            if ($vv -eq $E.Warn) { Set-AskRoute $Root 'portao' $sid 'veredito ⚠️ do portão: o PO aceita como dívida (formulário)'; Out "  ⚠️ que o PO aceita como dívida (formulário): a sessão grava no validation.md **Decisão do PO:** aceito com dívida — <motivo e onde a dívida está registrada>; com ela o portão passa (❌ nunca passa)" }
            exit 0
        }
        Out "PRÓXIMA AÇÃO: abrir $qid — correção do portão: $(($uncovered | ForEach-Object { $_.id }) -join ', ') (causa code)"
        Say 'A revisão final encontrou problemas no app que precisam de correção antes da apresentação; abrindo uma tarefa de correção.'
        Out "  1. a sessão grava a linha da $qid no quadro, seção '## Correção do portão — sprint $n' (a tabela das Histórias: ID, Task, Est., Dono, Depende de, Plano, Evidência, Cenários…), marcador $todoMk, com os IDs $(($uncovered | ForEach-Object { $_.id }) -join ', ') na coluna Task (é por eles que o portão sabe o que a $qid corrige)"
        # v3.65.14 (D): a correção prova o que corrige — a coluna Cenários e a linha **Cenários:** do plano só com os citados nos achados.
        $citedQ = @($uncovered | ForEach-Object { [regex]::Matches([string]$_.text, 'SC-\d+') | ForEach-Object { $_.Value } } | Select-Object -Unique)
        Out "     Cenários da ${qid}: $(if ($citedQ.Count) { "só os citados nos achados — $($citedQ -join ', ')" } else { 'os achados não citam cenário: só os que provam o que eles corrigem' }). Cenário de outro achado fica no portão; na correção, a falha dele não é dela e segura a Task (v3.65.14)"
        Out "  2. depois: run.ps1 next — o Arquiteto escreve o plano de correção e o executor de Task conduz a $qid; fechada, o operator mede de novo só o que ela mudou e o QA revisa só o que venceu. O ✅ das Tasks originais não muda (R25)"
        if ($vv -eq $E.Warn) { Set-AskRoute $Root 'portao' $sid 'veredito ⚠️ do portão: o PO aceita como dívida (formulário)'; Out "  ⚠️ que o PO aceita como dívida (formulário): a sessão grava no validation.md **Decisão do PO:** aceito com dívida — <motivo e onde a dívida está registrada>; com ela o portão passa (❌ nunca passa)" }
        exit 0
    }
    # Tudo roteado: há resolução, Q-S fechada ou medição nova depois do veredito → o QA revisa (rodada focada).
    $newer = @()
    $nm = @(& $newestMeas)
    if ($nm.Count -and $nm[0].At -gt $valAt) { $newer += $(if ($nm[0].Diag) { 'diagnóstico novo do aceite' } else { 'medição nova' }) }
    if (@($open | Where-Object { $r = Get-FindingResolution $S $_.id; $r -and $r.value -and $r.at -gt $valAt }).Count) { $newer += 'resoluções dos donos' }
    # v3.65.5: só a Q-S fechada que nenhuma rodada julgou ainda — antes contava toda Q-S ✅, e o next abria rodada após rodada
    # com o mesmo app e o mesmo .scn.
    if (@($codeF | ForEach-Object { & $qsOf $_.id } | Where-Object { $_.Mark -eq $E.Done -and -not (& $qsJudged $_) }).Count) { $newer += 'Q-S fechada' }
    # v3.64.0 (item 8 B): a correção que cobre os achados está em 🔴 — ela só reabre por ação de alguém; "esperar" deixaria o
    # watcher olhando uma Task parada. Vai à rota do bloqueio dela. v3.64.1: ANTES da rodada focada — a medição ou a resolução
    # mais nova que o veredito mandava o QA julgar de novo o código parcial da correção parada, e esta rota nunca chegava.
    $redCover = @($codeF | ForEach-Object { & $qsOf $_.id } | Where-Object { $_.Mark -eq $redQ -and -not $supersededBy.ContainsKey($_.Id) } | Sort-Object Id -Unique)
    if ($redCover.Count) { & $redRoute $redCover "os achados abertos do portão do sprint $n dependem dela(s): " }
    # v3.65.11 (item 1 da revisão do QA; garden S6, rodada 14): a única novidade é uma Q-S fechada que não mudou a produção nem
    # os cenários, e a prova funcional é a mesma que a última rodada julgou. Para um achado de cenário (cita SC-<n>), o QA
    # julgaria a mesma captura e manteria o achado — e o portão abriria outra correção. O Arquiteto decide a causa uma vez.
    $jg = $gate.judged
    $sameProof = $jg -and [string]$jg.prod -eq [string]$prodNow -and [string]$jg.scn -eq [string]$scnNow -and (-not $hasTarget -or [string]$jg.accept -eq $(if ($aj) { [string]$aj.at } else { '' }))
    if ($sameProof -and $newer.Count -eq 1 -and $newer[0] -eq 'Q-S fechada') {
        $np = @($codeF | Where-Object {
            $f = $_
            [regex]::IsMatch("$($f.text) $($f.task)", 'SC-\d+') -and -not $gate.escalated.Contains("$($f.id)/semprova") -and @(& $qsOf $f.id | Where-Object { $_.Mark -eq $E.Done -and -not (& $qsJudged $_) }).Count
        })
        if ($np.Count) {
            foreach ($it in $np) { $gate.escalated["$($it.id)/semprova"] = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') }
            Set-GateState $S $gate
            $idsN = ($np | ForEach-Object { $_.id }) -join ', '
            $qN = (@($np | ForEach-Object { & $qsOf $_.id } | Where-Object { $_.Mark -eq $E.Done -and -not (& $qsJudged $_) } | ForEach-Object { $_.Id }) | Sort-Object -Unique) -join ', '
            Add-RunLog $S $n $sid "portão: $idsN — a $qN fechou sem mudar a produção nem os cenários, e a prova é a mesma da última rodada → Arquiteto (degrau 1), sem rodada do QA sobre a mesma prova (v3.65.11)" "prod $prodNow · aceite de $(if ($aj) { [string]$aj.at })" "sprints/$n/gate.json"
            Out "PRÓXIMA AÇÃO: validação do sprint $n — ${idsN}: a $qN fechou sem mudar o app nem os cenários → /arc question (degrau 1, instância nova); sem rodada do QA sobre a mesma prova e sem outra Q-S$n (v3.65.11)"
            Say 'Revisão final: a correção terminou sem mudar o app, então testar de novo daria o mesmo resultado. O arquiteto vai ver a causa antes de qualquer nova correção.'
            Out "  $(Get-AgentLine 'architect')"
            Out "  prompt: `"/arc question — degrau 1 do portão do sprint ${n}: $idsN segue aberto, e a $qN fechou sem mudar a produção nem os cenários (a prova do portão é a mesma da última rodada: .team-project/sprints/$n/proof/$sid/). Leia o achado em .team-project/sprints/$n/validation.md (só ele), o relatório de entrega (.team-project/sprints/$n/delivery/<Q-S>.md) e o diagnóstico do operator $diagRel, se houver. Decida a causa (código que a correção não tocou, cenário, estado de partida, ambiente) e grave, sem apagar o que já está lá, **Resolution:** done|code — <a causa e o porquê> em .team-project/sprints/$n/gate/<ID>.md; code diz o que o app precisa mudar, que a correção seguinte cita. Volte em até 10 linhas.`""
            Out "  depois: run.ps1 next"
            exit 0
        }
    }
    if ($newer.Count) { & $revise ($newer -join ' · ') }
    if (-not $open.Count) {
        # v3.67.1 (note.md item 32; garden S7, rodadas 4 a 6 com o mesmo ⚠️): ⚠️ sem achado aberto e com a prova que a última
        # rodada julgou — outra rodada do QA daria o mesmo veredito. O PO confirma o aceite com dívida, em formulário já com os
        # achados em debt/wontfix; o Resolution: debt não é aceite (sprint-run.md, a linha **Decisão do PO:**). ❌, ou prova
        # nova desde a rodada (o app, os cenários, o aceite ou a medição de qualidade mudaram), seguem para a rodada do QA.
        $jw = $gate.judged
        $proofSame = $jw -and [string]$jw.prod -eq [string]$prodNow -and [string]$jw.scn -eq [string]$scnNow -and [string]$jw.quality -eq $(if ($qj) { [string]$qj.at } else { '' }) -and (-not $hasTarget -or [string]$jw.accept -eq $(if ($aj) { [string]$aj.at } else { '' }))
        if ($vv -eq $E.Warn -and $proofSame) {
            $acc = @($vf.Findings.Values | Where-Object { $_.state -in 'debt', 'wontfix' })
            $accTxt = if ($acc.Count) { ($acc | ForEach-Object { $rz = Get-FindingResolution $S $_.id; "$($_.id) ($($_.state))$(if ($rz -and $rz.text) { ': ' + (& $short $rz.text) })" }) -join '; ' } else { 'nenhum achado em debt/wontfix — a ressalva é das frentes' }
            Set-AskRoute $Root 'portao' $sid "veredito ⚠️ do portão sem achado aberto: o PO confirma o aceite com dívida ($(& $short $accTxt))"
            Add-RunLog $S $n $sid 'portão: ⚠️ sem achado aberto e com a prova já julgada → confirmação do PO, sem rodada nova do QA (v3.67.1)' (& $short $accTxt) "sprints/$n/validation.md"
            Out "PRÓXIMA AÇÃO: formulário ao PO — confirmar o aceite com dívida do sprint $n (veredito ⚠️, nenhum achado aberto, prova igual à da última rodada: outra rodada do QA daria o mesmo veredito; v3.67.1)"
            Say 'A revisão final aprovou com ressalvas que já têm decisão. Falta só o dono do produto confirmar que o sprint fecha com elas.'
            Out "  ressalvas já decididas: $accTxt"
            Out "  confirmado: a sessão grava no fim de .team-project/sprints/$n/validation.md **Decisão do PO:** aceito com dívida — <os achados e onde a dívida está registrada>; com ela o portão passa. Recusado: o PO diz o que corrigir, e o QA registra como achado aberto"
            exit 0
        }
        & $revise 'nenhum achado aberto, veredito ainda não aprovado'
    }
    Out "PRÓXIMA AÇÃO: esperar — os achados abertos do portão do sprint $n já têm dono: $(($open | ForEach-Object { "$($_.id) ($($_.cause))" }) -join ', '); a Q-S$n que os corrige ainda não fechou"
    exit 3
}
