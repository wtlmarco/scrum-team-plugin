# Evidência mecânica (v3.45.1, R7 · R28): roda os comandos de verificação do projeto (guards.json → verify), grava o log
# de cada um em disco e o resultado — comando, código de saída real, linhas decisivas, duração — em
# .team-project/verify/<sprint|B-nnn>/<ID>/result.json, amarrado à IMPRESSÃO DIGITAL da árvore de trabalho (o tree do git
# com tudo o que está no disco, novo não rastreado incluído). Mesma impressão = mesmo código: quem confere não reexecuta.
# Uso (a partir da raiz do projeto; timeout da ferramenta 600000 ms):
#   powershell -NoProfile -File "${CLAUDE_PLUGIN_ROOT}/scripts/checks/verify.ps1" -Task T-041 -Mode focused -Tests <arquivos de teste>
#   … -Mode full     build, lint, suite e coverage configurados — no fim do bloco ou da Task (dev) e quando a árvore mudou (QA)
#   … -Mode check    só compara a árvore de agora com a do último full; não roda nada (QA, sessão, C1)
#   … -Mode mutation -Plan <plano>   prova de falha (v3.46): para cada linha de **Mutações:** do plano, troca o trecho no
#                    arquivo de produção, roda o teste focado e ESPERA exit ≠ 0; restaura byte a byte; a árvore tem de voltar igual
#                    (-Only M1,M3 roda só essas — amostragem do QA)
#                    v3.54: a mutação declarada pela REGRA no plano ("· regra: <o que quebra>") roda com o trecho e o
#                    mutante que o dev escreveu no bloco **Mutações:** do relatório de entrega (Get-TaskMutations, lib.ps1)
#                    v3.47.1: antes das mutações, a LINHA DE BASE — o teste focado sem mutação tem de passar e executar
#                    teste; mutação só conta como pega se o log não mostrar compilação quebrada, zero teste ou runner caído
#                    (padrões embutidos + guards.json → verify.inconclusive; verify.caught, se houver, tem de aparecer).
#                    Senão "inconclusivo — motivo". -MaxMinutes (padrão 8) para a chamada antes do vigia de 600 s: o que
#                    ficou pendente roda no MESMO comando de novo, que continua de onde parou (exit 3 = parcial).
# -Tests aceita lista por vírgula ("a,b", como chega pelo powershell -File) ou por espaço. guards.json → verify.testRoot
# (ex.: "source/") tira esse prefixo do {tests} quando o comando focado roda dentro dessa pasta.
# v3.48.1: guards.json → verify.testItem — o molde de CADA teste no {tests}, para runner que não recebe caminho de arquivo:
# {path} = o caminho (padrão) · {class} = o nome qualificado da classe (src/<conjunto>/java|kotlin/a/b/FooTest.kt → a.b.FooTest).
# Gradle: "focused": "./gradlew testDebugUnitTest {tests}", "testItem": "--tests {class}" → --tests a.b.FooTest --tests a.b.BarTest.
# v3.55.0 (B1): verify.focused também aceita LISTA DE OBJETOS { "command": "...{tests}...", "paths": ["source/scripts/alvo/**"],
# "testRoot": "source/", "testItem": "..." } — o comando é escolhido pelo caminho do teste (primeiro objeto cujo glob casa; sem
# casamento, o primeiro item sem "paths"; nenhum → exit 2). Vale no focused e na mutação (linha de base e mutantes usam o comando
# do teste); testRoot e testItem do objeto valem sobre os globais. Sem "paths" em nenhum item, tudo se comporta como antes.
# Saída: ~10 linhas (o log fica no disco). Exit 0 = tudo com código 0 (check: árvore igual e full verde) · 1 = algum
# comando falhou, árvore diferente ou sem full · 2 = erro de uso (sem guards.json → verify, sem git) · 3 = mutação parcial ·
# 4 = FALHA DE AMBIENTE (v3.51): tempo esgotado ou saída com assinatura conhecida de ambiente (tool-hygiene.json) — não é
# defeito do código: o papel não depura; a sessão tenta o reparo (target.ps1 -Repair) uma vez e, sem sucesso, bloqueio de ambiente.
# 5 = OCUPADO (v3.52.3): outra rodada desta Task ainda roda — não dispare outra. v3.53.2: -WaitBusySeconds <n> espera
#     ela acabar dentro da mesma chamada (até n s; 540 cabe no vigia de 600 s) e segue com a rodada desta chamada.
# v3.51: -TimeoutMinutes (ou guards.json → verify.timeoutMinutes, padrão 9) por comando; verify.env = variáveis do filho
# v3.57.0: verify.buildTimeoutMinutes = teto próprio dos comandos "build…" (o APK do Gradle leva mais que a suíte); o resto
# segue o timeoutMinutes. full verde com alvo android e APK mais velho que o código sai com "atenção: … não regerou o APK".
# (ex.: GRADLE_USER_HOME numa junção ASCII); a higiene da ferramenta (Gradle sem daemon, dotnet sem reúso de nó, CI=true no
# node) entra sozinha, de scripts/checks/tool-hygiene.json.

# v3.51.4 (note.md itens 12 e 14, garden item 18):
#   -Mode full retomável: os comandos que não cabem em -MaxMinutes (padrão 8) ficam pendentes e o MESMO comando, de novo,
#     continua de onde parou na mesma árvore (exit 3 = parcial) — build ~8 min + suíte ~2 min passavam dos 600 s da ferramenta.
#   guards.json → verify.daemon: true — o daemon do Gradle LIGADO só durante a chamada: os comandos da mesma chamada o
#     reaproveitam (sem a partida de ~1 min a cada um) e o verify.ps1 o encerra no fim, antes de devolver o controle (o
#     daemon solto prendia o chamador). Desligado (padrão), vale a higiene de antes: sem daemon.
#   -Mode mutation -Precheck: sem rodar teste, confere que cada trecho aparece uma vez no arquivo e, com verify.compile,
#     que cada mutante compila — logo depois da construção, antes do full (garden item 27).
#   cada chamada soma o tempo de comando em verify/<seg>/<ID>/time.jsonl — o kanban.md mostra a espera de comando por Task.
# v3.52.3 (note.md itens 2, 4 e 5, sprint 4 do garden):
#   o orçamento do -Mode full estima CADA comando pela história dele (o maior tempo das últimas 5 rodadas daquela chave nos
#     result.json de verify/) — antes, pela duração do comando anterior: lint de 20 s → suíte de 500 s → 630–709 s, e a
#     ferramenta moveu a chamada para segundo plano. Sem história da chave, vale a regra antiga.
#   uma rodada por Task de cada vez (verify.lock na pasta da Task): a segunda chamada sai com exit 5 enquanto a primeira
#     roda — o dev disparou um full sobre outro em segundo plano e o Karma caiu (Disconnected).
#   comando que passa de 80 % do teto por comando sai com "atenção:" — estourar o teto é exit 4 sem defeito no código.
# v3.53.6 (sprint 5 do garden, item 4): ids de teste como padrão de código. No fim do -Mode full, a chave "testids" (mais
#   um comando no result.json) REPROVA (exit 1) quando (a) um id citado pelos cenários de tela da Task (coluna Cenários do
#   quadro, sem "(teste)" e sem "# aguarda" de outra Task) não existe literalmente no código de produção — constante ou
#   prefixo de id dinâmico valem — ou (b) um controle interativo dos arquivos da Task (**Arquivos tocados:** do plano; sem
#   plano, os mudados no git) não tem id: Compose (Button(, TextField(, Checkbox(, Switch(, .clickable, items( de lista…
#   sem testTag() e web (<button, <input, <select, <textarea, <a com ação sem data-testid). Saída com o id e o .scn, ou
#   arquivo:linha. Exceção explícita: "// sem-testid: <motivo>" (ou {/* … */}, <!-- … -->) na linha ou na anterior.
# v3.57.3 (plugin-report do sprint 5 do garden; decisões do stakeholder de 10/11):
#   cada comando roda registrado em verify/<seg>/<ID>/running.json (pid e hora de criação). -Kill encerra a rodada desta Task
#     — o verify vivo da trava e os filhos dele (suíte, node, navegador) — e o órfão de uma rodada que morreu; restaura a
#     mutação interrompida e tira a trava. Só toca processo que o verify iniciou. A rodada nova encerra sozinha o órfão
#     registrado pela anterior que caiu (o Chrome órfão que dava "Failed to create a temp dir").
#   **Verificação:** comando — `<comando>` no plano: o comando roda como o passo "plano" no focused (sem -Tests, só ele e o
#     lint) e no full. **Verificação:** dispensada — <motivo>: o close.ps1 não exige o full (o QA revisa a dispensa).
# v3.58.2 (sprint 6 do garden: a T-086 levou 1029 s de mutação para ~3 s de teste): guards.json → verify.watch — o comando do
#   teste focado em MODO DE OBSERVAÇÃO, com {tests} (string, ou { "command", "runStart", "runEnd", "failed" } em regex; padrões
#   do Karma; também "watch" num objeto de verify.focused). Na mutação, UM runner por teste: a 1ª rodada é a linha de base; cada
#   mutante e cada restauração são uma recompilação incremental (3–9 s medidos, contra ~62 s a frio). O mutante que não compila
#   sai inconclusivo em segundos; a restauração que não volta verde invalida o "pegou" e o resto do teste roda a frio; a
#   observação que não chega à 1ª rodada cai para a frio. Com toda mutação em observação, o precheck automático confere só o
#   trecho (sem o build de verify.compile por mutante). Karma: "watch": { "command": "npx ng test --watch=true
#   --browsers=ChromeHeadless --reporters=dots --include {tests}", "runStart": "(?i)bundle generation (complete|failed)" }.
#   O tempo esgotado de um comando a frio (exit 124) também passa a ser inconclusivo — antes contava como "o teste reprovou".
# v3.62.2 (sprint 6 do garden, Q-S6d — 7 instâncias de dev e o run parado): focused, full e mutation rodam em PROCESSO
#   PRÓPRIO, criado pelo WMI fora da árvore do Claude Code (lib.ps1, Start-DetachedJob). A chamada só acompanha a rodada por
#   até 8 min — nunca passa dos 600 s da ferramenta. Terminou: a saída e o exit code dela, como antes. Não terminou: exit 3
#   "RODANDO" — o MESMO comando de novo, no mesmo turno, volta a acompanhar a MESMA rodada (não abre outra). Antes, a suíte
#   de 17–25 min passava dos 600 s, ia para segundo plano, o dev encerrava o turno esperando o aviso e o Claude Code a
#   encerrava junto com o turno. Sem -MaxMinutes explícito, a rodada roda tudo de uma vez (o orçamento por chamada era por
#   causa do vigia de 600 s, que não vale mais para ela). -Kill encerra também a rodada em processo próprio.
param(
    [Parameter(Mandatory = $true)][string]$Task,
    [ValidateSet('focused', 'full', 'check', 'mutation')][string]$Mode = 'full',
    [switch]$Kill,
    [string[]]$Tests = @(),
    [string]$Plan = '',
    [string[]]$Only = @(),
    [int]$MaxMinutes = 8,
    [double]$TimeoutMinutes = 0,
    [switch]$Precheck,
    [int]$WaitBusySeconds = 0,
    [switch]$Fresh,
    [string]$Root = (Get-Location).Path,
    [switch]$Worker   # v3.62.2: interno — a rodada desacoplada (o Start-DetachedJob a sobe); não se passa à mão
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '..\..\hooks\common.ps1')   # v3.55.0 (B1): Test-GlobMatch, o mesmo casamento de glob dos hooks (protectedPaths)
Assert-ProjectRoot $Root   # v3.81.6
. (Join-Path $PSScriptRoot 'lib.ps1')
. (Join-Path $PSScriptRoot 'quality-lib.ps1')      # v3.69.1: a medida da Task no full (régua de qualidade)
. (Join-Path $PSScriptRoot 'quality-phases.ps1')
$utf8 = New-Object System.Text.UTF8Encoding($false)

function Get-Commands($Verify, [string]$Key) {
    $v = $Verify.PSObject.Properties[$Key]
    if ($null -eq $v -or $null -eq $v.Value) { return @() }
    # v3.64.0 (item 7 C): além do texto, o objeto { "command": "…", "inputs": [globs] } — o que o comando lê.
    return @(@($v.Value) | ForEach-Object { if ($_ -is [pscustomobject] -and $_.PSObject.Properties['command']) { [string]$_.command } else { [string]$_ } } | Where-Object { $_ -and $_.Trim() })
}
# v3.64.0 (item 7 C): os globs de "inputs" do comando <Key> (o i-ésimo, 1 = o primeiro) — @() sem declaração.
function Get-CommandInputs($Verify, [string]$Key, [int]$Index = 1) {
    $v = $Verify.PSObject.Properties[$Key]
    if ($null -eq $v -or $null -eq $v.Value) { return @() }
    $it = @(@($v.Value) | Where-Object { $_ })[$Index - 1]
    if ($it -is [pscustomobject] -and $it.PSObject.Properties['inputs']) { return @(@($it.inputs) | Where-Object { $_ } | ForEach-Object { ([string]$_ -replace '\\', '/').Trim() }) }
    return @()
}

# Roda um comando do projeto num PowerShell filho, com o código de saída real, saída inteira no log. Devolve o resultado.
# v3.51 (D1/D4): tempo limite próprio (verify.timeoutMinutes, padrão 9, abaixo do vigia de 600 s) — estourou, a árvore do
# processo é encerrada e o resultado é exit 124 com "falha de ambiente: tempo esgotado"; ao terminar, os descendentes que
# sobraram (daemon) são encerrados; a higiene da ferramenta (tool-hygiene.json) e verify.env entram como variáveis de
# ambiente do filho; saída que casa assinatura conhecida de ambiente marca o comando como falha de ambiente.
$script:hygieneWarnings = @()
$script:daemonPids = @(); $script:cmdSeconds = 0; $script:cmdRuns = 0
# v3.57.0 (plugin-report do sprint 5 do garden, item 12): o build do APK (Gradle, assembleDebug) leva mais que a suíte e não tem
# por que dividir o teto dela. guards.json → verify.buildTimeoutMinutes vale só para os comandos "build…"; o resto segue o
# verify.timeoutMinutes. Estourou: exit 124, árvore encerrada (o daemon do Gradle, se verify.daemon, fica), falha de ambiente.
function Get-CommandTimeout([string]$Key) {
    if ($Key -match '^build' -and $verify -and $verify.PSObject.Properties['buildTimeoutMinutes'] -and [double]$verify.buildTimeoutMinutes -gt 0) { return [double]$verify.buildTimeoutMinutes }
    return $script:timeoutMinutes
}
function Invoke-Logged([string]$Key, [string]$Cmd, [string]$Log) {
    $extra = [ordered]@{}
    if ($verify -and $verify.PSObject.Properties['env'] -and $verify.env) { foreach ($p in $verify.env.PSObject.Properties) { $extra[$p.Name] = [string]$p.Value } }
    $daemon = $verify -and $verify.PSObject.Properties['daemon'] -and $verify.daemon -eq $true
    if ($daemon -and -not $extra.Contains('GRADLE_OPTS')) { $extra['GRADLE_OPTS'] = (([string]$env:GRADLE_OPTS -replace '-Dorg\.gradle\.daemon=\w+', '').Trim() + ' -Dorg.gradle.daemon=true').Trim() }
    # v3.57.0 (item 8): TEAM_TEST_CLOCK_SKEW_MIN_ONCE só existe nos testes — simula o salto de relógio da suspensão na 1ª rodada.
    $skew = 0.0; if ($env:TEAM_TEST_CLOCK_SKEW_MIN_ONCE -and -not $script:skewUsed) { $skew = [double]$env:TEAM_TEST_CLOCK_SKEW_MIN_ONCE; $script:skewUsed = $true }
    $tmo = Get-CommandTimeout $Key
    $pidFile = Join-Path $dir 'running.json'   # v3.57.3: o registro que o -Kill e a rodada seguinte leem
    # v3.64.0 (item 7 B, decisão D6): a suíte é trabalho pesado — com OUTRO projeto da máquina segurando a trava, ela espera
    # (guards.json → machine.heavyWaitMin, padrão 30 min); passou do prazo, é ambiente ("máquina ocupada"), sem rodar.
    $heavyMine = $false
    if ($Key -match '^suite\d*$') {
        $hb = Wait-HeavyLock $Root "verify $Task $Key"
        if ($hb) {
            $rb = [ordered]@{ key = $Key; command = $Cmd; exit = 4; seconds = 0; log = ($Log.Substring($Root.Length + 1) -replace '\\', '/'); lines = 0; decisive = @("máquina ocupada: $hb"); environment = "máquina ocupada — $hb. Não é defeito do código nem configuração do projeto: a suíte roda quando o outro projeto terminar (repita o verify)"; cause = 'machine'; hygiene = @() }
            [System.IO.File]::WriteAllText($Log, "máquina ocupada: $hb`nEXIT=4`n", $utf8)
            return $rb
        }
        $heavyMine = $true
    }
    try {
    $r = Invoke-ProjectCommand $Root $Key $Cmd $Log $tmo ([pscustomobject]$extra) -KeepDescendants:$daemon -ClockSkewMin $skew -PidFile $pidFile
    # v3.67.9: TEAM_TEST_SUSPENSION_ONCE=<chave> só existe nos testes — um trecho medido de suspensão (17:05–17:43) na 1ª rodada
    # desse comando, como o laço do Invoke-ProjectCommand o registra quando a máquina dorme.
    if ($env:TEAM_TEST_SUSPENSION_ONCE -and $env:TEAM_TEST_SUSPENSION_ONCE -eq $Key -and -not $script:suspInjected) {
        $script:suspInjected = $true; $dd = (Get-Date).ToString('yyyy-MM-dd')
        $r.suspensions = @(@($r.suspensions) + @([ordered]@{ from = "$dd 17:05:00"; to = "$dd 17:43:00"; minutes = 38 }))
    }
    # Suspensão do sistema no meio do comando: a rodada não vale como prova — repete UMA vez (protocolo de espera, regra 5) e
    # registra a suspensão. Suspensa de novo, fica como falha de ambiente (exit 4): não é defeito do código.
    if ($r.suspended) {
        $first = [string]$r.environment
        if ($r.Contains('kept')) { $script:daemonPids += @($r.kept) }
        # v3.66.2 (item C): a 2ª rodada se declara no heartbeat.json — a sonda diz "recomeçou do zero", e não "voltou a andar".
        $r = Invoke-ProjectCommand $Root $Key $Cmd $Log $tmo ([pscustomobject]$extra) -KeepDescendants:$daemon -PidFile $pidFile -Attempt 2 -AttemptReason (Format-SuspensionReason $r)
        if (-not $r.suspended) { $r.warnings = @($r.warnings) + @("$Key`: $first — rodada repetida e válida") }
    }
    # v3.63.1 (pedido 8 do sprint 6 do projeto piloto, Q-S6d): o navegador da suíte caiu no meio ("Disconnected … no message in
    # 120000 ms" do Karma) — duas vezes seguidas, e a rodada reprovava como suíte vermelha. Agora a queda é repetida UMA vez,
    # com a memória conferida antes (abaixo de verify.minFreeMB, o emulador local que a suíte não usa é desligado). Caiu de
    # novo: no MESMO ponto (o mesmo "Executed N of M") é um teste que trava o navegador — o código, sem ambiente (exit 1);
    # em pontos diferentes é carga ou memória da máquina — ambiente (exit 4), com a memória medida e o que é do projeto.
    # v3.67.9 (garden S8, T-120, 01/12): a máquina dormiu 17:05–17:43, o Karma perdeu o Chrome e a 2ª rodada saiu com o motivo
    # "o navegador da suíte caiu no meio" — a sessão foi procurar teste que trava. Com suspensão medida na rodada, o motivo a cita.
    $suspOf = { param($R) if ($R -and $R.Contains('suspensions') -and @($R.suspensions).Count) { ", depois da $(Format-SuspensionReason $R)" } else { '' } }
    if ($r.Contains('disconnect') -and $r.disconnect) {
        $d1 = $r.disconnect; $first = [string]$r.environment + (& $suspOf $r)
        if ($r.Contains('kept')) { $script:daemonPids += @($r.kept) }
        $minF = if ($verify -and $verify.PSObject.Properties['minFreeMB'] -and $null -ne $verify.minFreeMB) { [int]$verify.minFreeMB } else { 6144 }
        $free1 = Get-FreeMemoryMB; $relT = ''
        if ($minF -gt 0 -and $free1 -ge 0 -and $free1 -lt $minF) { $rel = Invoke-TargetRelease $Root; if ($rel.Ran) { $relT = " · alvo: $($rel.Text)" }; if ($rel.Freed) { Start-Sleep -Seconds 3 } }
        [Console]::Out.WriteLine("verify: $Key — $first; memória livre $free1 MB$relT — repetindo a rodada uma vez")
        $r = Invoke-ProjectCommand $Root $Key $Cmd $Log $tmo ([pscustomobject]$extra) -KeepDescendants:$daemon -PidFile $pidFile -Attempt 2 -AttemptReason "o navegador da suíte caiu no meio$(& $suspOf $r)"
        if (-not ($r.Contains('disconnect') -and $r.disconnect)) { $r.warnings = @($r.warnings) + @("$Key`: $first — rodada repetida e válida") }
        else {
            $d2 = $r.disconnect; $free2 = Get-FreeMemoryMB; $top = Get-TopMemoryText 5
            if ($d1.At -gt 0 -and $d1.At -eq $d2.At) {
                $r.environment = $null
                $r.decisive = @($r.decisive) + @("o navegador da suíte caiu duas vezes no MESMO ponto (depois do teste $($d2.At) de $($d2.Total)): um teste — o seguinte a esse na ordem da suíte — ou o código que ele chama trava o navegador; não é ambiente")
            } else {
                # v3.64.0 (item 7 A): antes de culpar a configuração, a máquina — o ritmo contra a última suíte verde, a CPU e o que
                # outros projetos rodam. No piloto (18/11) a mensagem mandou abrir Task de Karma com a suíte 2,6× mais lenta e o
                # emulador de outro projeto ligado; a mesma configuração tinha passado 3138/3138 na véspera.
                $ml = Get-MachineLoad $Root
                $pace = if ($d2.At -gt 0 -and [int]$r.seconds -gt 0) { [double]$r.seconds / [int]$d2.At } else { 0 }
                $lgP = 0; try { if ($lgPrev -and $lgPrev.PSObject.Properties[$Key] -and $lgPrev.$Key.secondsPerTest) { $lgP = [double]$lgPrev.$Key.secondsPerTest } } catch { }
                $ratio = if ($lgP -gt 0 -and $pace -gt 0) { [Math]::Round($pace / $lgP, 1) } else { 0 }
                $tgA = Get-TargetsConfig $Root; $ownEmu = if ($tgA -and $tgA.PSObject.Properties['android']) { 1 } else { 0 }
                $busy = @()
                if ($ratio -ge 2) { $busy += "ritmo $($ratio.ToString([Globalization.CultureInfo]::GetCultureInfo('pt-BR')))× o da última suíte verde" }
                if ([int]$ml.Cpu -ge 85) { $busy += "CPU $($ml.Cpu)%" }
                if (@($ml.Emulators).Count -gt $ownEmu) { $busy += "emulador(es) ligado(s): $(@($ml.Emulators) -join ', ')" }
                if (@($ml.AdbPorts).Count -gt 1) { $busy += "$(@($ml.AdbPorts).Count) servidores do adb (portas $(@($ml.AdbPorts) -join ', '))" }
                if (@($ml.Others).Count) { $busy += "outro projeto com trava viva: $(@($ml.Others) -join '; ')" }
                $where = "depois do teste $($d1.At) e do $($d2.At) de $($d2.Total)"
                if ($busy.Count) {
                    $r.cause = 'machine'
                    $r.environment = "máquina ocupada quando o navegador da suíte caiu nas 2 rodadas ($($d2.Text); em pontos diferentes, $where): $($busy -join ' · '). Não é configuração do projeto nem defeito do código: espere a máquina ficar livre (ou feche o que não é deste projeto) e repita o verify — não abra Task"
                } else {
                    $r.environment = "o navegador da suíte caiu nas 2 rodadas ($($d2.Text)), em pontos diferentes ($where), com a máquina livre (CPU $($ml.Cpu)%$(if ($ratio -gt 0) { ", ritmo $($ratio.ToString([Globalization.CultureInfo]::GetCultureInfo('pt-BR')))× o da última verde" }), nenhum emulador ou projeto alheio); memória livre $free2 MB$(if ($top) { "; maiores consumidores: $top" }). O prazo do runner (Karma: browserNoActivityTimeout, browserDisconnectTolerance) e as flags do navegador (--disable-dev-shm-usage) são configuração do projeto: vão por Task, com o Arquiteto, com estas medidas"
                }
            }
        }
    }
    # v3.67.7 (garden S8, T-117b, 30/11): a contagem de testes parou (Invoke-ProjectCommand, verify.progress) — a suíte ficou
    # em "Executed 3 of 3296" até o teto de 40 min, três rodadas seguidas, e cada uma voltou como queda de ambiente: dev novo,
    # mesma suíte, mesmo ponto. Agora a parada é repetida UMA vez. Parou de novo no MESMO teste: um teste trava a suíte — o
    # código, sem ambiente (exit 1, com o ponto). Em pontos diferentes: a máquina (exit 4).
    if ($r.Contains('stall') -and $r.stall) {
        $s1 = $r.stall
        if ($r.Contains('kept')) { $script:daemonPids += @($r.kept) }
        $where1 = "no teste $($s1.at)$(if ($s1.total) { " de $($s1.total)" })"; $sp1 = & $suspOf $r
        [Console]::Out.WriteLine("verify: $Key — a contagem de testes parou $where1 por $($s1.minutes) min$sp1; árvore encerrada — repetindo a rodada uma vez")
        $r = Invoke-ProjectCommand $Root $Key $Cmd $Log $tmo ([pscustomobject]$extra) -KeepDescendants:$daemon -PidFile $pidFile -Attempt 2 -AttemptReason "a contagem de testes parou $where1$sp1"
        $where1 += $sp1
        if (-not ($r.Contains('stall') -and $r.stall)) { $r.warnings = @($r.warnings) + @("$Key`: a contagem de testes parou $where1 na 1ª rodada — rodada repetida$(if ([int]$r.exit -eq 0) { ' e válida' })") }
        else {
            $s2 = $r.stall
            if ([int]$s1.at -eq [int]$s2.at) {
                $r.environment = $null
                $r.decisive = @($r.decisive) + @("a suíte parou duas vezes no MESMO ponto (depois do teste $($s2.at)$(if ($s2.total) { " de $($s2.total)" }), sem avançar por $($s2.minutes) min): o teste seguinte a esse na ordem da suíte, ou o código que ele chama, trava a suíte — não é ambiente; rode esse teste sozinho no focused para achá-lo")
            } else {
                $r.environment = "a contagem de testes parou nas 2 rodadas em pontos diferentes (no teste $($s1.at) e no $($s2.at)$(if ($s2.total) { " de $($s2.total)" })): não é um teste que trava — carga da máquina ou o runner; repita o verify com a máquina livre"
                $r.cause = if ($r.Contains('pace') -and [double]$r.pace -ge 2) { 'slow' } else { 'machine' }
            }
        }
    }
    # v3.68.0 (garden S8, T-108/T-111/T-122): o comando chegou ao teto duro ANDANDO (cap). Não é o alvo nem processo travado:
    # o verify repete UMA vez com o teto dobrado, sem dev novo. Passou: vale, com o aviso de ajustar o prazo do projeto. Chegou
    # de novo: falha de ambiente com causa "ceiling" — o run leva ao Arquiteto (prazo ou tamanho da suíte), não ao reparo.
    if ($r.Contains('cap') -and $r.cap) {
        $c1 = $r.cap
        if ($r.Contains('kept')) { $script:daemonPids += @($r.kept) }
        $w1 = if ([int]$c1.total -gt 0) { " (contagem em $($c1.at) de $($c1.total))" } else { '' }
        [Console]::Out.WriteLine("verify: $Key — chegou ao teto duro de $($c1.hard) min andando$w1; árvore encerrada — repetindo a rodada uma vez com o teto dobrado")
        $r = Invoke-ProjectCommand $Root $Key $Cmd $Log $tmo ([pscustomobject]$extra) -KeepDescendants:$daemon -PidFile $pidFile -Attempt 2 -AttemptReason "teto duro de $($c1.hard) min atingido com o comando andando$w1" -HardCapMinutes (2 * [double]$c1.hard)
        if (-not ($r.Contains('cap') -and $r.cap)) { $r.warnings = @($r.warnings) + @("$Key`: chegou ao teto duro de $($c1.hard) min andando na 1ª rodada$w1 — repetida com o teto dobrado$(if ([int]$r.exit -eq 0) { ' e válida' }); ajuste guards.json → verify.timeoutMinutes (ou verify.profiles.$Key.hardCapMinutes)") }
        else {
            $c2 = $r.cap
            $r.environment = "o comando andava nas 2 rodadas e chegou ao teto duro ($($c1.hard) e $($c2.hard) min$(if ([int]$c2.total -gt 0) { "; contagem em $($c2.at) de $($c2.total)$(if ([double]$c2.rate -gt 0) { ", $($c2.rate) testes/min" })" })): não é o alvo nem processo travado — é o prazo do projeto ou o tamanho do comando; vai ao Arquiteto (guards.json → verify.timeoutMinutes ou verify.profiles.$Key.hardCapMinutes, ou fatiar a suíte), não ao reparo do alvo"
            $r.cause = 'ceiling'
        }
    }
    # v3.68.0 (D1): verde, mas perto do prazo do projeto — avisa antes de quebrar, com a tendência do histórico; e diz quando o
    # prazo foi estendido porque o comando andava (o garden S8 viu a suíte ir de 71% a 99% do teto em cinco dias, sem aviso).
    if ([int]$r.exit -eq 0 -and -not $r.environment -and $r.Contains('limits') -and $r.limits) {
        $lm = $r.limits; $min = [Math]::Round([double]$r.seconds / 60, 1); $pt = [Globalization.CultureInfo]::GetCultureInfo('pt-BR')
        $ex = Get-CommandExpectation $Root $Key $Cmd
        $trend = if ($ex -and $ex.FirstSec -gt 0 -and $ex.LastSec -gt $ex.FirstSec * 1.1) { "; nas últimas $($ex.N) rodadas verdes foi de $([Math]::Round($ex.FirstSec / 60).ToString($pt)) a $([Math]::Round($ex.LastSec / 60).ToString($pt)) min" } else { '' }
        # O "perto do teto" (80 %) segue no aviso da v3.52.3, abaixo, agora com a tendência; aqui, só o prazo que estendeu.
        if ([int]$lm.extended -gt 0 -or [double]$lm.final -gt [double]$lm.start + 0.01) {
            $r.warnings = @($r.warnings) + @("$Key`: levou $($min.ToString($pt)) min, além do prazo de partida de $($lm.start) min — o plugin estendeu o prazo porque o comando andava$trend; ajuste guards.json → verify.timeoutMinutes")
        }
    }
    } finally { if ($heavyMine) { Exit-HeavyLock } }
    if ($r.Contains('disconnect')) { $r.Remove('disconnect') }
    if ($r.Contains('stall')) { if (-not $r.stall) { $r.Remove('stall') } }
    if ($r.Contains('cap')) { $r.Remove('cap') }
    if ($r.Contains('cause') -and -not $r.cause) { $r.Remove('cause') }
    if ($r.Contains('pace')) { $r.Remove('pace') }
    $r.Remove('suspended')
    foreach ($w in @($r.warnings)) { if ($w -and $script:hygieneWarnings -notcontains $w) { $script:hygieneWarnings += $w } }
    $r.Remove('warnings')
    if ($r.Contains('kept')) { $script:daemonPids += @($r.kept); $r.Remove('kept') }
    $script:cmdSeconds += [int]$r.seconds; $script:cmdRuns++
    return $r
}
# Fim da chamada: o daemon guardado é encerrado (com os descendentes) e o tempo de comando vai ao time.jsonl.
function Complete-Call([string]$Dir) {
    foreach ($id in @($script:daemonPids | Select-Object -Unique)) { $null = Stop-ProcessTree ([int]$id) }
    $script:daemonPids = @()
    if ($Dir -and $script:cmdRuns -gt 0) {
        try { New-Item -ItemType Directory -Force $Dir | Out-Null; [System.IO.File]::AppendAllText((Join-Path $Dir 'time.jsonl'), (([ordered]@{ at = (Get-Date -Format 'yyyy-MM-ddTHH:mm:ss'); mode = $Mode; seconds = $script:cmdSeconds } | ConvertTo-Json -Compress) + "`n"), $utf8) } catch { }
    }
}
# Lista que chega por powershell -File vem numa string só ("a,b"): divide por vírgula e, se o item não é um caminho que
# existe, por espaço.
function Split-List([string[]]$List) {
    $out = @()
    foreach ($x in @($List)) {
        foreach ($part in ([string]$x -split ',')) {
            $t = $part.Trim()
            if (-not $t) { continue }
            if ($t -match '\s' -and -not (Test-Path -LiteralPath (Join-Path $Root $t))) { $out += @($t -split '\s+' | Where-Object { $_ }) } else { $out += $t }
        }
    }
    return $out
}

# Nome qualificado da classe de teste a partir do caminho (v3.48.1): o trecho depois de src/<conjunto>/(java|kotlin|scala|groovy)/,
# sem extensão, com "." no lugar de "/"; fora desse padrão, o nome do arquivo sem extensão.
function Get-TestClass([string]$Path) {
    $m = [regex]::Match($Path, '(?:^|/)src/[^/]+/(?:java|kotlin|scala|groovy)/(.+)\.[^./]+$')
    if ($m.Success) { return ($m.Groups[1].Value -replace '/', '.') }
    return [System.IO.Path]::GetFileNameWithoutExtension($Path)
}

# v3.55.0 (B1): verify.focused aceita string, lista de strings (como sempre) ou lista de objetos
#   { "command": "...{tests}...", "paths": ["glob"], "testRoot": "...", "testItem": "..." }.
# Sem nenhum objeto com "paths", vale o comportamento de sempre (todo comando roda com todos os testes). Com "paths", cada teste
# vai ao primeiro objeto cujo glob casa o caminho; sem casamento, ao primeiro item sem "paths" (o padrão).
function Get-FocusedItems {
    $out = @()
    if (-not $verify -or -not $verify.PSObject.Properties['focused'] -or $null -eq $verify.focused) { return @() }
    foreach ($x in @($verify.focused)) {
        if ($null -eq $x) { continue }
        if ($x -is [string]) { if ($x.Trim()) { $out += [pscustomobject]@{ Command = $x; Paths = @(); TestRoot = $null; TestItem = $null; Watch = $null } }; continue }
        $c = if ($x.PSObject.Properties['command']) { [string]$x.command } else { '' }
        if (-not $c.Trim()) { continue }
        $out += [pscustomobject]@{
            Command  = $c
            Paths    = @(if ($x.PSObject.Properties['paths'] -and $x.paths) { @($x.paths) | Where-Object { $_ } | ForEach-Object { [string]$_ } })
            TestRoot = $(if ($x.PSObject.Properties['testRoot'] -and $null -ne $x.testRoot) { [string]$x.testRoot } else { $null })
            TestItem = $(if ($x.PSObject.Properties['testItem'] -and $x.testItem) { [string]$x.testItem } else { $null })
            Watch    = $(if ($x.PSObject.Properties['watch'] -and $x.watch) { $x.watch } else { $null })   # v3.58.2
        }
    }
    return $out
}
function Resolve-FocusedItem($Items, [string]$TestPath) {
    $items2 = @($Items)
    if (-not $items2.Count) { return $null }
    if (-not @($items2 | Where-Object { $_.Paths.Count }).Count) { return $items2[0] }   # legado: o primeiro comando
    $t = ($TestPath -replace '\\', '/') -replace '^\./', ''
    foreach ($it in $items2) { if ($it.Paths.Count -and (Test-GlobMatch $t $it.Paths)) { return $it } }
    foreach ($it in $items2) { if (-not $it.Paths.Count) { return $it } }
    return $null
}

function Format-Tests([string[]]$List, $FItem = $null) {
    $pre = ''; if ($verify -and $verify.PSObject.Properties['testRoot']) { $pre = (([string]$verify.testRoot).Trim() -replace '\\', '/').TrimEnd('/') + '/' }
    if ($FItem -and $null -ne $FItem.TestRoot) { $pre = if (([string]$FItem.TestRoot).Trim()) { (([string]$FItem.TestRoot).Trim() -replace '\\', '/').TrimEnd('/') + '/' } else { '' } }
    $item = '{path}'; if ($verify -and $verify.PSObject.Properties['testItem'] -and $verify.testItem) { $item = [string]$verify.testItem }
    if ($FItem -and $FItem.TestItem) { $item = [string]$FItem.TestItem }
    return (($List | ForEach-Object {
        $t = ([string]$_ -replace '\\', '/') -replace '^\./', ''
        if ($pre -ne '/' -and $t.StartsWith($pre, [StringComparison]::OrdinalIgnoreCase)) { $t = $t.Substring($pre.Length) }
        $p = if ($t -match '\s') { "'$t'" } else { $t }
        $item.Replace('{path}', $p).Replace('{class}', (Get-TestClass $t))
    }) -join ' ')
}

# Sinais de que o teste NÃO rodou de verdade (v3.47.1): o exit ≠ 0 de um mutante que não compila, de zero teste executado
# ou do runner que caiu não prova nada. Embutidos (as stacks do processo) + guards.json → verify.inconclusive.
$script:inconclusiveBase = @(
    'Executed 0 of 0', '\bDisconnected\b', '(?i)\bno tests? (were )?found\b', '(?i)\bno tests ran\b', '(?i)no test is available',
    '(?i)\bERROR collecting\b', '\berror TS\d{4}\b', '\berror CS\d{4}\b', '(?i)\bcompilation (error|failed)\b', '(?m)^e: (file:|/|\w:)',
    '(?i)\bcannot find symbol\b', '\bSyntaxError\b',
    # v3.52.1 (garden item 28): mutante que não compila saiu "pego" no TypeScript — ts-jest, Karma e o Angular imprimem o código
    # sem a palavra "error" na frente (`src/x.ts:12:5 - TS18047: …`, `Error: … TS2339: …`); Jest, webpack e esbuild avisam que a
    # suíte nem rodou. Um teste que reprova por falha de compilação ou de transformação não provou nada.
    '\bTS\d{4,5}:', '(?i)\bTest suite failed to run\b', '(?i)\bModule build failed\b', '(?i)\bFailed to compile\b',
    '(?i)\bTransform failed\b', '(?i)\bBuild failed with \d+ errors?\b', '(?i)\bTests:\s+0 total\b', '(?m)^\s*\S+\.java:\d+: error:',
    # v3.55.0 (B2): node:test sem teste executado ("ℹ tests 0" / "# tests 0") ou arquivo que o runner não achou.
    '(?m)^\s*(#|ℹ)\s*tests 0\b', "(?i)\bCould not find '",
    # v3.58.2: o comando que estourou o prazo (Invoke-ProjectCommand) e a rodada em observação que não terminou ou perdeu o runner
    # não provam nada — antes, o exit 124 do tempo esgotado contava como "o teste reprovou"; e o bundle do esbuild que falhou.
    '(?m)^TEMPO ESGOTADO:', '(?m)^SEM AVANÇO:', '(?m)^OBSERVAÇÃO ENCERRADA:', '(?i)\bbundle generation failed\b',
    # v3.68.0: o teto duro com o comando andando também não prova nada.
    '(?m)^TEMPO MÁXIMO:')

function Get-Inconclusive([string]$Log) { return (Get-InconclusiveText ([System.IO.File]::ReadAllText($Log, $utf8))) }
function Get-InconclusiveText([string]$text) {
    $pats = @($script:inconclusiveBase)
    if ($verify -and $verify.PSObject.Properties['inconclusive']) { $pats += @(@($verify.inconclusive) | Where-Object { $_ } | ForEach-Object { [string]$_ }) }
    foreach ($p in $pats) {
        $m = [regex]::Match($text, $p)
        if ($m.Success) {
            $s = $text.LastIndexOf("`n", [Math]::Max(0, $m.Index - 1)) + 1; $e2 = $text.IndexOf("`n", $m.Index); if ($e2 -lt 0) { $e2 = $text.Length }
            $line = $text.Substring($s, $e2 - $s).Trim(); if ($line.Length -gt 160) { $line = $line.Substring(0, 160) + '…' }
            return $line
        }
    }
    return $null
}

# Classifica uma execução do teste focado sobre o mutante.
function Get-MutationVerdict($Run) {
    $full = Join-Path $Root $Run.log
    $why = Get-Inconclusive $full
    if ($why) { return "inconclusivo — o teste não rodou de verdade: $why" }
    if ([int]$Run.exit -eq 0) { return 'falhou — o teste passou com a regra removida (decoração)' }
    if ($verify.PSObject.Properties['caught'] -and $verify.caught) {
        if (-not ([regex]::IsMatch([System.IO.File]::ReadAllText($full, $utf8), [string]$verify.caught))) { return "inconclusivo — exit $($Run.exit) sem a marca de teste reprovado (verify.caught)" }
    }
    return 'ok — o teste reprovou com a regra removida'
}

# v3.58.2 (mutação em observação): no garden, cada rodada do teste focado era um `ng test` a frio — ~62 s de CLI, bundle e
# Chrome para 0,3–0,7 s de teste; 6 mutantes da T-086 = ~7 min. Com verify.watch, UM runner fica em observação por teste: a
# primeira rodada é a linha de base, e cada mutante (e cada restauração) é uma recompilação incremental de 3–9 s (medido).
# verify.watch (ou "watch" num objeto de verify.focused): o comando, com {tests}, que fica observando — string ou objeto
# { "command", "runStart", "runEnd", "failed" } (regex). runEnd = a rodada terminou; failed = algum teste reprovou nela;
# runStart (opcional) = a recompilação começou (a rodada só conta depois dela). Os padrões são os do Karma.
$script:watchRunEnd = 'Executed (\d+) of \1\b|Executed \d+ of \d+ ERROR'
$script:watchFailed = '\(\d+ FAILED\)|Executed \d+ of \d+ ERROR'
$script:watchNotes = @()
function Get-WatchSpec($FItem) {
    $w = $null
    if ($FItem -and $FItem.Watch) { $w = $FItem.Watch }
    elseif ($FItem -and -not $FItem.Paths.Count -and $verify -and $verify.PSObject.Properties['watch'] -and $verify.watch) { $w = $verify.watch }
    if (-not $w) { return $null }
    $get = { param($o, $n) if ($o -isnot [string] -and $o.PSObject.Properties[$n] -and $o.$n) { [string]$o.$n } else { '' } }
    $cmd = if ($w -is [string]) { [string]$w } else { & $get $w 'command' }
    if ($cmd -notmatch '\{tests\}') {
        $n = 'verify.watch sem {tests} no comando: ignorado, a mutação roda a frio'
        if ($script:watchNotes -notcontains $n) { $script:watchNotes += $n }
        return $null
    }
    $end = & $get $w 'runEnd'; $fail = & $get $w 'failed'
    return [pscustomobject]@{ Command = $cmd; RunStart = (& $get $w 'runStart'); RunEnd = $(if ($end) { $end } else { $script:watchRunEnd }); Failed = $(if ($fail) { $fail } else { $script:watchFailed }) }
}
# Sobe o runner em observação para um teste, com a mesma higiene de ambiente dos outros comandos, registrado em running.json
# (o -Kill e a rodada seguinte o encerram se o verify cair no meio).
function Start-WatchSession($Spec, [string]$Test, $FItem, [string]$Log) {
    $cmd = $Spec.Command.Replace('{tests}', (Format-Tests @($Test) $FItem))
    $extra = [ordered]@{}
    if ($verify.PSObject.Properties['env'] -and $verify.env) { foreach ($p in $verify.env.PSObject.Properties) { $extra[$p.Name] = [string]$p.Value } }
    $p = Start-ProjectWatch $Root $cmd $Log ([pscustomobject]$extra) -PidFile (Join-Path $dir 'running.json')   # lib.ps1: o executor dos processos
    return [pscustomobject]@{ Proc = $p; Log = $Log; Pos = @{ out = [long]0; err = [long]0 }; Spec = $Spec; Command = $cmd; Test = $Test; Clock = [System.Diagnostics.Stopwatch]::StartNew(); Runs = 0 }
}
# O que o runner escreveu desde a última leitura (stdout e stderr; o arquivo segue aberto por ele).
function Read-WatchText($S) {
    $txt = ''
    foreach ($k in 'out', 'err') {
        $f = if ($k -eq 'out') { $S.Log } else { "$($S.Log).err" }
        if (-not (Test-Path -LiteralPath $f)) { continue }
        try {
            $fs = New-Object System.IO.FileStream($f, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
            try {
                if ($fs.Length -gt $S.Pos[$k]) { $fs.Position = $S.Pos[$k]; $buf = New-Object byte[] ([int]($fs.Length - $S.Pos[$k])); $n = $fs.Read($buf, 0, $buf.Length); $S.Pos[$k] += $n; $txt += $utf8.GetString($buf, 0, $n) }
            } finally { $fs.Dispose() }
        } catch { }
    }
    return $txt
}
# A próxima rodada inteira. State: run (terminou) · nocompile (o código não compilou: não há rodada) · timeout · died (o runner
# saiu). Depois do fim, espera a saída assentar (a linha final do progress, o resumo) para a troca seguinte não ler resto desta.
function Wait-WatchRun($S, [double]$TimeoutSec) {
    $sw = [System.Diagnostics.Stopwatch]::StartNew(); $raw = ''; $state = ''
    $strip = { param($t) $t -replace '\x1b\[[0-9;?]*[A-Za-z]', '' }
    $after = { param($t) if (-not $S.Spec.RunStart) { return $t }; $m0 = [regex]::Match($t, $S.Spec.RunStart); if ($m0.Success) { $t.Substring($m0.Index) } else { $null } }
    while (-not $state) {
        $raw += Read-WatchText $S
        $tail = & $after (& $strip $raw)
        if ($null -ne $tail) {
            if ([regex]::IsMatch($tail, $S.Spec.RunEnd)) { $state = 'run' } elseif (Get-InconclusiveText $tail) { $state = 'nocompile' }
        }
        if (-not $state -and $S.Proc.HasExited) { $raw += Read-WatchText $S; $state = 'died' }
        if (-not $state -and $sw.Elapsed.TotalSeconds -gt $TimeoutSec) { $state = 'timeout' }
        if (-not $state) { Start-Sleep -Milliseconds 250 }
    }
    if ($state -in 'run', 'nocompile') {
        $quiet = [System.Diagnostics.Stopwatch]::StartNew(); $cap = [System.Diagnostics.Stopwatch]::StartNew()
        $need = if ($state -eq 'run') { 800 } else { 2500 }   # o erro de compilação: dá tempo de a rodada aparecer, se houver
        while ($cap.Elapsed.TotalSeconds -lt 8 -and $quiet.Elapsed.TotalMilliseconds -lt $need) { $t = Read-WatchText $S; if ($t) { $raw += $t; $quiet.Restart() }; Start-Sleep -Milliseconds 150 }
        $tail = & $after (& $strip $raw)
        if ($state -eq 'nocompile' -and $null -ne $tail -and [regex]::IsMatch($tail, $S.Spec.RunEnd)) { $state = 'run' }
    }
    $S.Runs++
    return [pscustomobject]@{ State = $state; Text = (& $strip $raw); Seconds = $sw.Elapsed.TotalSeconds }
}
# A rodada vira o mesmo registro de um comando (exit, log, linhas decisivas): o veredito e o result.json não distinguem.
function Complete-WatchRun($S, $W, [string]$Key, [string]$Log) {
    $code = switch ($W.State) { 'run' { if ([regex]::IsMatch($W.Text, $S.Spec.Failed)) { 1 } else { 0 } } 'timeout' { 124 } default { 1 } }
    $note = switch ($W.State) { 'timeout' { "`nTEMPO ESGOTADO: a rodada em observação não terminou em $([int]$W.Seconds) s`n" } 'died' { "`nOBSERVAÇÃO ENCERRADA: o runner saiu no meio da rodada`n" } default { '' } }
    [System.IO.File]::WriteAllText($Log, "(rodada em observação · $($S.Command))`n" + $W.Text + $note + "`nEXIT=$code`n", $utf8)
    $d = Get-Decisive $Log
    return [ordered]@{ key = $Key; command = "$($S.Command) (observação)"; exit = $code; seconds = [int][Math]::Ceiling($W.Seconds); log = ($Log.Substring($Root.Length + 1) -replace '\\', '/'); lines = $d.Lines; decisive = $d.Decisive; environment = $null; watch = $true }
}
function Stop-WatchSession($S) {
    $null = Stop-ProcessTree $S.Proc.Id
    $S.Proc.WaitForExit(5000) | Out-Null
    Remove-Item -LiteralPath (Join-Path $dir 'running.json') -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 200
    $ef = "$($S.Log).err"
    if (Test-Path -LiteralPath $ef) { try { $e = [System.IO.File]::ReadAllText($ef, $utf8); if ($e) { [System.IO.File]::AppendAllText($S.Log, $e, $utf8) }; Remove-Item -LiteralPath $ef -Force } catch { } }
    $script:cmdSeconds += [int]$S.Clock.Elapsed.TotalSeconds; $script:cmdRuns++
}

# v3.52.3 (note.md item 2): duração esperada de cada comando do full — o maior tempo das últimas 5 rodadas da chave (build,
# lint, suite, suite2…) nos result.json de .team-project/verify/, de qualquer Task: a suíte dura o mesmo de uma Task à outra.
function Get-CommandEstimates([string]$Root) {
    $hist = @{}
    $vd = Join-Path $Root '.team-project/verify'
    if (-not (Test-Path -LiteralPath $vd)) { return @{} }
    foreach ($f in @(Get-ChildItem -LiteralPath $vd -Recurse -Filter 'result.json' -File -ErrorAction SilentlyContinue)) {
        try { $j = Read-Text $f.FullName | ConvertFrom-Json } catch { continue }
        foreach ($sec in 'full', 'full_partial') {
            $blk = $j.PSObject.Properties[$sec]; if (-not $blk -or -not $blk.Value) { continue }
            $at = if ($blk.Value.PSObject.Properties['at']) { [string]$blk.Value.at } else { $f.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss') }
            foreach ($c in @($blk.Value.commands)) {
                if (-not $c -or -not $c.key -or $null -eq $c.seconds) { continue }
                $k = [string]$c.key; if (-not $hist.ContainsKey($k)) { $hist[$k] = @() }
                $hist[$k] += [pscustomobject]@{ At = $at; Seconds = [int]$c.seconds }
            }
        }
    }
    $est = @{}
    foreach ($k in $hist.Keys) { $est[$k] = (@($hist[$k] | Sort-Object At -Descending | Select-Object -First 5) | Measure-Object Seconds -Maximum).Maximum }
    return $est
}

# v3.52.3 (note.md item 4): trava da Task — CreateNew é atômico; trava de processo que já morreu (ou de outro processo com o
# mesmo PID) é resto e sai. Devolve $null quando a trava é desta chamada, ou o conteúdo da trava de quem roda.
function Enter-VerifyLock([string]$Dir) {
    New-Item -ItemType Directory -Force $Dir | Out-Null
    $lp = Join-Path $Dir 'verify.lock'
    $me = Get-Process -Id $PID
    for ($try = 0; $try -lt 2; $try++) {
        try {
            $fs = [System.IO.File]::Open($lp, [System.IO.FileMode]::CreateNew, [System.IO.FileAccess]::Write, [System.IO.FileShare]::None)
            $b = $utf8.GetBytes((([ordered]@{ pid = $PID; started = $me.StartTime.ToString('o'); mode = $Mode; at = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') }) | ConvertTo-Json -Compress))
            $fs.Write($b, 0, $b.Length); $fs.Close()
            $script:lockPath = $lp
            return $null
        } catch [System.IO.IOException] {
            $other = $null; try { $other = Read-Text $lp | ConvertFrom-Json } catch { }
            $p = if ($other -and $other.pid) { Get-Process -Id ([int]$other.pid) -ErrorAction SilentlyContinue } else { $null }
            $pStart = if ($p) { try { $p.StartTime } catch { $null } } else { $null }   # v3.62.2: processo saindo = StartTime vazio
            if ($p -and $pStart -and $other.started -and $pStart.ToString('o') -eq [string]$other.started) { return $other }
            Remove-Item -LiteralPath $lp -Force -ErrorAction SilentlyContinue
        }
    }
    return $null
}

# v3.57.3: o processo registrado em running.json por uma rodada que morreu no meio (a trava já não é dela). Encerra a árvore
# dele quando o PID ainda é o mesmo processo (hora de criação igual) e apaga o registro. $null sem registro.
function Stop-VerifyOrphan([string]$Dir) {
    $f = Join-Path $Dir 'running.json'
    if (-not (Test-Path -LiteralPath $f)) { return $null }
    $res = [ordered]@{ key = ''; pid = 0; state = 'gone'; killed = 0 }
    try {
        $j = Read-Text $f | ConvertFrom-Json
        $res.key = [string]$j.key; $res.pid = [int]$j.pid
        $cur = Get-ProcessCreated $res.pid
        if (-not $cur) { $res.state = 'gone' }
        elseif ($j.created -and [string]$j.created -ne $cur) { $res.state = 'reused' }
        else { $res.killed = 1 + [int](Stop-ProcessTree $res.pid); $res.state = 'stopped' }
    } catch { }
    Remove-Item -LiteralPath $f -Force -ErrorAction SilentlyContinue
    return [pscustomobject]$res
}

# Mutações do plano e escopo do plano: Get-Mutations e Get-PlanScope vivem no lib.ps1 desde a v3.52.2 (note.md itens 7 e 10)
# — um leitor só para o plan.ps1, o verify.ps1, o close.ps1 e o commit da Task (run.ps1).

# Escrita temporária em produto: restaura o que uma execução interrompida deixou mutado, antes de qualquer coisa.
function Restore-Pending([string]$Dir) {
    $pend = Join-Path $Dir 'mutation-pending.json'
    if (-not (Test-Path -LiteralPath $pend)) { return $null }
    $pj = Read-Text $pend | ConvertFrom-Json
    $full = Join-Path $Root ([string]$pj.file)
    [System.IO.File]::WriteAllBytes($full, [System.IO.File]::ReadAllBytes((Join-Path $Dir 'mutation.bak')))
    Remove-Item -LiteralPath $pend, (Join-Path $Dir 'mutation.bak') -Force
    return [string]$pj.file
}

# v3.62.2 — RODADA DESACOPLADA (lib.ps1, Start-DetachedJob). focused, full e mutation não rodam mais dentro desta chamada:
# rodam num processo próprio, fora da árvore do Claude Code, e esta chamada só os ACOMPANHA por até 8 min (abaixo dos 600 s
# da ferramenta — ela nunca vai para segundo plano). Terminou dentro do prazo: a saída e o exit code são os da rodada, como
# antes. Não terminou: exit 3 com o passo em curso — o MESMO comando de novo volta a acompanhar a MESMA rodada (não abre
# outra) e entrega o resultado quando ela acabar. No garden (sprint 6, Q-S6d), a suíte de 17–25 min passava dos 600 s, a
# ferramenta a movia para segundo plano, o dev encerrava o turno com ESPERANDO e o Claude Code a encerrava junto: o aviso
# nunca vinha e o run parava. Pedido = Task, modo, testes, plano, -Only, -Precheck, -Fresh, -TimeoutMinutes (o -MaxMinutes e
# o -WaitBusySeconds são da espera, não do pedido). -MaxMinutes explícito segue valendo DENTRO da rodada (retomada por
# comando/mutação, exit 3 parcial); sem ele, a rodada roda tudo de uma vez. TEAM_VERIFY_INLINE=1 roda como antes, nesta
# chamada; TEAM_VERIFY_FRONT_SEC troca os 480 s da espera (testes).
function Get-VerifySig {
    $q = { param($a) ((@(Split-List @($a)) | Sort-Object) -join ',') }
    return (@("task=$Task", "mode=$Mode", "tests=$(& $q $Tests)", "plan=$Plan", "only=$(& $q $Only)", "precheck=$([bool]$Precheck)", "fresh=$([bool]$Fresh)", "timeout=$TimeoutMinutes") -join '|')
}
function Get-WorkerCommand {
    $lit = { param($v) "'" + ([string]$v -replace "'", "''") + "'" }
    $a = @("-Task $(& $lit $Task)", "-Mode $(& $lit $Mode)", "-Root $(& $lit $Root)", '-Worker')
    if (@($Tests).Count) { $a += "-Tests $(& $lit (@($Tests) -join ','))" }
    if ($Plan) { $a += "-Plan $(& $lit $Plan)" }
    if (@($Only).Count) { $a += "-Only $(& $lit (@($Only) -join ','))" }
    if ($TimeoutMinutes -gt 0) { $a += "-TimeoutMinutes $([string]::Format([System.Globalization.CultureInfo]::InvariantCulture, '{0}', $TimeoutMinutes))" }
    if ($Precheck) { $a += '-Precheck' }
    if ($Fresh) { $a += '-Fresh' }
    if ($WaitBusySeconds -gt 0) { $a += "-WaitBusySeconds $WaitBusySeconds" }
    $a += "-MaxMinutes $(if ($PSBoundParameters.ContainsKey('MaxMinutes') -or $script:maxBound) { $MaxMinutes } else { 100000 })"
    return "& $(& $lit $PSCommandPath) $($a -join ' '); exit `$LASTEXITCODE"
}
# A rodada acabou: a saída dela vai ao console desta chamada (stdout e stderr), os arquivos saem, e o exit code é o dela.
function Complete-VerifyJob($Job, [string]$Prefix = '') {
    $o = Read-DetachedOutput $Job.Dir
    Clear-DetachedJob $Job.Dir
    if ($Prefix) { [Console]::Out.WriteLine($Prefix) }
    if ($o.Out) { [Console]::Out.Write($o.Out) }
    if ($o.Err) { [Console]::Error.Write($o.Err) }
    [Console]::Out.Flush()
    exit ([int]$Job.Exit)
}
# O passo que a rodada roda agora (running.json do Invoke-ProjectCommand) e há quanto tempo.
function Get-VerifyStep([string]$Dir) {
    $f = Join-Path $Dir 'running.json'
    if (-not (Test-Path -LiteralPath $f)) { return '' }
    try {
        $r = Read-Text $f | ConvertFrom-Json
        $m = try { [int]((Get-Date) - [datetime]::ParseExact([string]$r.at, 'yyyy-MM-dd HH:mm:ss', $null)).TotalMinutes } catch { -1 }
        return "agora: $([string]$r.key)$(if ($m -ge 0) { " há $m min" })"
    } catch { return '' }
}
$script:maxBound = $PSBoundParameters.ContainsKey('MaxMinutes')
if (-not $Worker -and -not $Kill -and $Mode -ne 'check' -and $env:TEAM_VERIFY_INLINE -ne '1') {
    try {
        if (-not (Test-Path -LiteralPath (Join-Path $Root '.team-project/guards.json'))) { [Console]::Error.WriteLine("verify: $(Join-Path $Root '.team-project/guards.json') não existe — rode na raiz do projeto ou passe -Root."); exit 2 }
        $jDir = Join-Path (Get-VerifyDir $Root $Task) 'job'
        $sig = Get-VerifySig
        $frontSec = if ($env:TEAM_VERIFY_FRONT_SEC) { [int]$env:TEAM_VERIFY_FRONT_SEC } else { 480 }
        $swF = [System.Diagnostics.Stopwatch]::StartNew()
        $left = { [int][Math]::Max(1, $frontSec - $swF.Elapsed.TotalSeconds) }
        # Duas chamadas ao mesmo tempo (dois devs, um executor e um dev) não sobem duas rodadas: a decisão "acompanhar ou subir"
        # é de uma por vez, por pasta (mutex nomeado). Sem o mutex em 60 s, segue assim mesmo (a trava da Task segura a 2ª rodada).
        $mxName = 'team-verify-' + (([System.BitConverter]::ToString((New-Object System.Security.Cryptography.SHA1Managed).ComputeHash([System.Text.Encoding]::UTF8.GetBytes($jDir.ToLowerInvariant())))) -replace '-', '')
        $mx = New-Object System.Threading.Mutex($false, $mxName); $mxOwn = $false
        # Saída no meio (exit 5, 4 ou a entrega): o processo acaba e o mutex é liberado com ele (o próximo o recebe "abandonado").
        try { $mxOwn = $mx.WaitOne(60000) } catch [System.Threading.AbandonedMutexException] { $mxOwn = $true }
        $job = Get-DetachedJob $jDir
        # Outro pedido desta Task roda desacoplado (ex.: um full enquanto chega um focused): OCUPADO, ou espera com -WaitBusySeconds.
        if ($job -and $job.Sig -ne $sig -and $job.State -eq 'running') {
            if ($WaitBusySeconds -gt 0) {
                $first = $job
                $job = Wait-DetachedJob $jDir ([Math]::Min($WaitBusySeconds, (& $left)))
                if ($job -and $job.State -ne 'running') { [Console]::Out.WriteLine("verify: esperou $([int]$swF.Elapsed.TotalSeconds) s pela rodada anterior ($($first.Label), pid $($first.Pid)); segue a desta chamada.") }
            }
            if ($job -and $job.State -eq 'running') {
                [Console]::Out.WriteLine("verify $Mode $Task`: OCUPADO — outra rodada desta Task ($($job.Label), pid $($job.Pid), desde $($job.At)) ainda roda em processo próprio. Não dispare outra: rode o mesmo comando com -WaitBusySeconds 540, que espera ela acabar nesta chamada e segue (sem pausar o run).")
                exit 5
            }
            $job = $null   # a outra acabou: o resultado dela está no result.json; esta chamada sobe a sua
        }
        if ($job -and $job.Sig -ne $sig) { Clear-DetachedJob $jDir; $job = $null }
        # Rodada deste pedido que acabou sem ninguém recolher (quem acompanhava caiu): vale se a árvore é a de quando ela começou.
        if ($job -and $job.State -eq 'done') {
            $treeNow = Get-WorkTree $Root
            if ($treeNow -and $treeNow -eq $job.Tree) { Complete-VerifyJob $job "verify: rodada deste pedido terminada às $((Get-Item -LiteralPath (Join-Path $jDir 'job.exit')).LastWriteTime.ToString('HH:mm:ss')) em processo próprio (pid $($job.Pid), desde $($job.At)) — a mesma árvore; o resultado é o dela." }
            Clear-DetachedJob $jDir; $job = $null
        }
        $deadNote = ''
        if ($job -and $job.State -eq 'dead') {
            $tail = @(((Read-DetachedOutput $jDir).Out -split "`r?`n") | Where-Object { $_.Trim() } | Select-Object -Last 2) -join ' / '
            $deadNote = "a rodada anterior deste pedido (pid $($job.Pid), desde $($job.At)) terminou sem gravar o resultado — encerrada de fora (verify -Kill, reinício da máquina)$(if ($tail) { "; fim da saída: $tail" })"
            Clear-DetachedJob $jDir; $job = $null
        }
        if ($job) {
            [Console]::Out.WriteLine("verify: acompanhando a rodada que já roda em processo próprio (pid $($job.Pid), desde $($job.At), há $([int]$job.Minutes) min) — mesmo pedido; não abro outra.")
        } else {
            if ($deadNote) { [Console]::Out.WriteLine("verify: $deadNote. Abro uma rodada nova.") }
            $why = Start-DetachedJob $jDir $Root (Get-WorkerCommand) $sig "$Mode" (Get-WorkTree $Root)
            if ($why) { [Console]::Out.WriteLine("verify $Mode $Task`: FALHA DE AMBIENTE — $why. Sem a rodada em processo próprio, a suíte longa morre com o turno do agente; não é defeito do código."); exit 4 }
        }
        if ($mxOwn) { try { $mx.ReleaseMutex() } catch { }; $mxOwn = $false }
        $job = Wait-DetachedJob $jDir (& $left)
        if ($job -and $job.State -eq 'done') { Complete-VerifyJob $job }
        if (-not $job -or $job.State -eq 'dead') {
            $o = if ($job) { Read-DetachedOutput $jDir } else { $null }
            $tail = if ($o) { @((($o.Out + "`n" + $o.Err) -split "`r?`n") | Where-Object { $_.Trim() } | Select-Object -Last 3) -join ' / ' } else { '' }
            Clear-DetachedJob $jDir
            [Console]::Out.WriteLine("verify $Mode $Task`: FALHA DE AMBIENTE — a rodada em processo próprio terminou sem gravar o resultado$(if ($deadNote) { ' pela segunda vez' })$(if ($tail) { "; fim da saída: $tail" }). Não é defeito do código: rode o mesmo comando UMA vez de novo; caindo outra vez, pare (ambiente).")
            exit 4
        }
        $step = Get-VerifyStep (Get-VerifyDir $Root $Task)
        [Console]::Out.WriteLine("verify $Mode $Task · RODANDO em processo próprio (pid $($job.Pid), desde $($job.At), há $([int]$job.Minutes) min$(if ($step) { "; $step" })) — a rodada não depende desta chamada nem do seu turno.")
        [Console]::Out.WriteLine("  rode o MESMO comando de novo AGORA, no mesmo turno (exit 3): ele volta a acompanhar esta rodada, não abre outra, e entrega o resultado quando ela acabar. Não encerre o turno para esperar: nenhum aviso vem — o Claude Code não avisa de processo que não é dele.")
        exit 3
    } catch {
        [Console]::Error.WriteLine("verify: erro — $($_.Exception.Message)")
        exit 2
    }
}

try {
    $tp = Join-Path $Root '.team-project'
    $cfgPath = Join-Path $tp 'guards.json'
    if (-not (Test-Path -LiteralPath $cfgPath)) { [Console]::Error.WriteLine("verify: $cfgPath não existe — rode na raiz do projeto ou passe -Root."); exit 2 }
    $cfg = Read-Text $cfgPath | ConvertFrom-Json
    $verify = $cfg.verify
    $script:timeoutMinutes = if ($TimeoutMinutes -gt 0) { $TimeoutMinutes } elseif ($verify -and $verify.PSObject.Properties['timeoutMinutes'] -and [double]$verify.timeoutMinutes -gt 0) { [double]$verify.timeoutMinutes } else { 9 }
    $Tests = @(Split-List $Tests); $Only = @(Split-List $Only)
    $dir = Get-VerifyDir $Root $Task
    $resPath = Join-Path $dir 'result.json'
    $prev = $null
    # v3.57.3 (plugin-report do sprint 5 do garden, §3 item 10; decisão do stakeholder de 10/11): o stakeholder mandou encerrar
    # as suítes duplicadas e o classificador de permissões negou o taskkill duas vezes. -Kill encerra só o que o verify desta
    # Task iniciou: a rodada viva da trava (o verify e os filhos dele) e o órfão registrado de uma rodada que morreu.
    if ($Kill) {
        $said = @()
        # v3.62.2: a rodada desacoplada (o executor e a árvore dele) sai primeiro; a trava dela é conferida abaixo.
        $jn = Stop-DetachedJob (Join-Path $dir 'job')
        if ($jn) { $said += "rodada em processo próprio encerrada ($jn processo(s))"; Start-Sleep -Milliseconds 500 }
        $lp = Join-Path $dir 'verify.lock'
        if (Test-Path -LiteralPath $lp) {
            $o = $null; try { $o = Read-Text $lp | ConvertFrom-Json } catch { }
            $op = if ($o -and $o.pid) { Get-Process -Id ([int]$o.pid) -ErrorAction SilentlyContinue } else { $null }
            # v3.62.2: o processo da trava pode estar saindo agora (a rodada acabou de ser encerrada) — o StartTime volta vazio.
            $opStart = if ($op) { try { $op.StartTime } catch { $null } } else { $null }
            if ($op -and $opStart -and $o.started -and $opStart.ToString('o') -eq [string]$o.started) {
                $kids = Stop-ProcessTree ([int]$o.pid)
                $said += "rodada $([string]$o.mode) encerrada (verify pid $($o.pid), desde $($o.at)) com $kids processo(s) filho(s)"
            } else { $said += 'a trava era de uma rodada que já tinha saído' }
            Remove-Item -LiteralPath $lp -Force -ErrorAction SilentlyContinue
        }
        Start-Sleep -Milliseconds 300
        $orph = Stop-VerifyOrphan $dir
        if ($orph) { $said += $(switch ($orph.state) { 'stopped' { "órfão do passo $($orph.key) encerrado (pid $($orph.pid), $($orph.killed) processo(s))" } 'reused' { "o PID $($orph.pid) registrado agora é de outro processo — não tocado" } default { "o passo $($orph.key) registrado já tinha saído" } }) }
        $rest = Restore-Pending $dir
        if ($rest) { $said += "$rest restaurado de uma mutação interrompida" }
        [Console]::Out.WriteLine("verify -Kill $Task`: " + $(if ($said.Count) { $said -join '; ' } else { 'nada a encerrar (nenhuma rodada viva nem processo registrado)' }))
        exit 0
    }
    if ($Mode -ne 'check') {
        # Antes do Restore-Pending: a mutação de uma rodada viva NÃO é resto de interrupção.
        $busy = Enter-VerifyLock $dir
        # v3.53.2 (sprint 5 do garden): o dev caiu, a rodada dele seguiu viva e o dev novo recebeu OCUPADO — o executor não
        # espera processo e pausou o run duas vezes, até o stakeholder digitar de novo. Com -WaitBusySeconds a MESMA chamada
        # espera a rodada anterior acabar (uma chamada bloqueada, sem sondagem do modelo) e depois roda a sua.
        if ($busy -and $WaitBusySeconds -gt 0) {
            $first = $busy; $sw = [System.Diagnostics.Stopwatch]::StartNew()
            while ($busy -and $sw.Elapsed.TotalSeconds -lt $WaitBusySeconds) { Start-Sleep -Seconds 5; $busy = Enter-VerifyLock $dir }
            if (-not $busy) { [Console]::Out.WriteLine("verify: esperou $([int]$sw.Elapsed.TotalSeconds) s pela rodada anterior ($([string]$first.mode), pid $($first.pid)); segue a desta chamada.") }
        }
        if ($busy) {
            [Console]::Out.WriteLine("verify $Mode $Task`: OCUPADO — outra rodada desta Task ($([string]$busy.mode), pid $($busy.pid), desde $($busy.at)) ainda roda. Não dispare outra: rode o mesmo comando com -WaitBusySeconds 540, que espera ela acabar nesta chamada e segue (sem pausar o run).")
            exit 5
        }
    }
    if (Test-Path -LiteralPath $resPath) { try { $prev = Read-Text $resPath | ConvertFrom-Json } catch { } }
    # v3.57.3: com a trava nesta chamada, um running.json é de uma rodada que morreu — o processo dela (suíte, navegador) sai.
    if ($Mode -ne 'check') {
        $orph = Stop-VerifyOrphan $dir
        if ($orph -and $orph.state -eq 'stopped') { [Console]::Out.WriteLine("verify: encerrado o processo órfão da rodada anterior que caiu (passo $($orph.key), pid $($orph.pid), $($orph.killed) processo(s) com os filhos).") }
        # v3.67.10: o navegador de teste que sobrou de qualquer rodada (o executor que o abriu já saiu) prende a porta do DevTools.
        foreach ($ol in @(Stop-OrphanTestBrowsers)) { [Console]::Out.WriteLine("verify: $ol") }
    }

    $restored = Restore-Pending $dir   # mutação interrompida: o arquivo volta antes de qualquer medida
    if ($restored) { [Console]::Out.WriteLine("verify: $restored restaurado de uma mutação interrompida.") }
    $tree = Get-WorkTree $Root
    if (-not $tree) { [Console]::Error.WriteLine('verify: sem repositório git na raiz — a impressão digital da árvore não existe; verificação pelo operator (R28).'); exit 2 }

    if ($Mode -eq 'check') {
        $full = if ($prev) { $prev.full } else { $null }
        if ($null -eq $full) { [Console]::Out.WriteLine("verify check $Task`: sem verify full registrado em $($resPath.Substring($Root.Length + 1)) — rode -Mode full."); exit 1 }
        $same = [string]$full.tree -eq $tree
        $green = @($full.commands | Where-Object { [int]$_.exit -ne 0 }).Count -eq 0
        [Console]::Out.WriteLine("verify check $Task`: árvore " + $(if ($same) { "IGUAL ao full de $($full.at)" } else { "DIFERENTE do full de $($full.at) (agora $($tree.Substring(0, 12)), full $(([string]$full.tree).Substring(0, 12)))" }) + "; full " + $(if ($green) { 'verde' } else { 'com falha' }))
        foreach ($c in @($full.commands)) { [Console]::Out.WriteLine("  $($c.key): exit $($c.exit) · $(@($c.decisive) | Select-Object -Last 1)") }
        if ($same -and $green) { exit 0 } else { exit 1 }
    }

    if ($null -eq $verify) { [Console]::Error.WriteLine('verify: guards.json sem a chave "verify" — o /team update (passo 7h) a preenche a partir do developer/context.md.'); exit 2 }
    $focusedItems = @(Get-FocusedItems)
    $focusedCmd = @($focusedItems | ForEach-Object { $_.Command })

    if ($Mode -eq 'mutation') {
        # Prova de falha (v3.46): só sobre a árvore do último full verde — a mutação prova o teste daquele código.
        if (-not $Plan -or -not (Test-Path -LiteralPath (Join-Path $Root $Plan))) { [Console]::Error.WriteLine('verify: -Mode mutation pede -Plan <caminho do plano, relativo à raiz>.'); exit 2 }
        if ($focusedCmd.Count -eq 0) { [Console]::Error.WriteLine('verify: guards.json → verify sem "focused" — a mutação roda o teste focado.'); exit 2 }
        # v3.57.0 (plugin-report do sprint 5 do garden, item A6): mutante do plano que não compila só aparecia depois de ~20 min de
        # mutação. Com verify.compile declarado, a mutação roda o Precheck SOZINHA antes — se não há um verde registrado para esta
        # árvore (precheck.json) — e para cedo, com a lista; nunca depende de alguém lembrar. Sem verify.compile a compilação dos
        # mutantes não tem como ser conferida de antemão: o aviso é alto, porque o erro só vai aparecer dentro da mutação.
        $compileDecl = @(Get-Commands $verify 'compile') | Select-Object -First 1
        # v3.58.2: com toda mutação do plano num runner em observação (verify.watch), o mutante que não compila aparece na própria
        # rodada em segundos (inconclusivo, com o erro) — o precheck automático confere só o trecho, sem um build por mutante
        # (no garden, ~90 s cada). O -Precheck pedido de propósito segue compilando.
        $pt0 = Read-Text (Join-Path $Root $Plan); $pm0 = @(Get-TaskMutations $Root $Plan $pt0 $Task); if ($Only.Count) { $pm0 = @($pm0 | Where-Object { $Only -contains $_.Id }) }
        $allWatch = $pm0.Count -gt 0 -and -not @($pm0 | Where-Object { -not (Get-WatchSpec (Resolve-FocusedItem $focusedItems ([string]$_.Test))) }).Count
        $autoPre = $false
        if (-not $Precheck -and $compileDecl) {
            $pjf = Join-Path $dir 'precheck.json'; $green = $false
            if (Test-Path -LiteralPath $pjf) { try { $pr = Read-Text $pjf | ConvertFrom-Json; $green = ([string]$pr.tree -eq $tree) -and ([int]$pr.problems -eq 0) -and ($pr.compile -eq $true -or ($allWatch -and $pr.PSObject.Properties['watch'] -and $pr.watch -eq $true)) } catch { } }
            $autoPre = -not $green
        }
        if (-not $Precheck -and -not $compileDecl -and -not $allWatch) { [Console]::Out.WriteLine('  ATENÇÃO: o projeto não declara verify.compile em guards.json — a compilação dos mutantes NÃO foi conferida de antemão; um mutante que não compila só aparece dentro da mutação (minutos por mutante). Declare verify.compile (comando que só compila, sem rodar teste) e rode -Mode mutation -Precheck.') }
        if ($Precheck -or $autoPre) {
            # v3.51.4 (garden item 27): conferência prévia, sem teste — trecho único no arquivo e, com verify.compile, mutante que compila.
            $pt = $pt0; $pm = $pm0
            $compile = @(Get-Commands $verify 'compile') | Select-Object -First 1
            $preWatch = $autoPre -and $allWatch
            if ($preWatch) { $compile = $null }
            $probs = @(); $okIds = @()
            foreach ($mu in $pm) {
                $rel = ($mu.File -replace '\\', '/') -replace '^\./', ''; $f2 = Join-Path $Root $rel
                if ($mu.Problem) { $probs += "$($mu.Id): $($mu.Problem)"; continue }
                if (-not (Test-Path -LiteralPath $f2)) { $probs += "$($mu.Id): $rel não existe"; continue }
                if ($mu.Find -eq '') { $probs += "$($mu.Id): trecho vazio"; continue }
                $bytes = [System.IO.File]::ReadAllBytes($f2); $bom = $bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF
                $txt = (New-Object System.Text.UTF8Encoding($false)).GetString($bytes, $(if ($bom) { 3 } else { 0 }), $bytes.Length - $(if ($bom) { 3 } else { 0 }))
                $hits = 0; $ix = $txt.IndexOf($mu.Find, [StringComparison]::Ordinal); $first = $ix
                while ($ix -ge 0) { $hits++; $ix = $txt.IndexOf($mu.Find, $ix + [Math]::Max(1, $mu.Find.Length), [StringComparison]::Ordinal) }
                if ($hits -ne 1) { $probs += "$($mu.Id): o trecho aparece $hits vez(es) em $rel (precisa ser 1)"; continue }
                if ($compile) {
                    New-Item -ItemType Directory -Force $dir | Out-Null
                    [System.IO.File]::WriteAllBytes((Join-Path $dir 'mutation.bak'), $bytes)
                    [System.IO.File]::WriteAllText((Join-Path $dir 'mutation-pending.json'), (@{ file = $rel; id = $mu.Id } | ConvertTo-Json -Compress), $utf8)
                    try {
                        [System.IO.File]::WriteAllText($f2, $txt.Substring(0, $first) + $mu.Replace + $txt.Substring($first + $mu.Find.Length), (New-Object System.Text.UTF8Encoding($bom)))
                        $cr = Invoke-Logged "compile-$($mu.Id)" $compile (Join-Path $dir "precheck-$($mu.Id).log")
                    } finally {
                        [System.IO.File]::WriteAllBytes($f2, $bytes)
                        foreach ($tmpf in 'mutation-pending.json', 'mutation.bak') { $pth = Join-Path $dir $tmpf; if (Test-Path -LiteralPath $pth) { [System.IO.File]::Delete($pth) } }
                    }
                    if ([int]$cr.exit -ne 0) { $probs += "$($mu.Id): o mutante não compila ($compile exit $($cr.exit) · $(@($cr.decisive) | Select-Object -Last 1))"; continue }
                }
                $okIds += $mu.Id
            }
            if ((Get-WorkTree $Root) -ne $tree) { [Console]::Error.WriteLine('verify: ERRO — a árvore não voltou igual depois da conferência prévia. Confira com git status/git diff.'); exit 2 }
            [Console]::Out.WriteLine("verify mutation -Precheck$(if ($autoPre) { ' (automático, antes da mutação)' }) $Task · $($okIds.Count) de $($pm.Count) mutação(ões) prontas" + $(if ($compile) { ' (trecho único e mutante compila)' } elseif ($preWatch) { ' (trecho único; a compilação de cada mutante aparece na própria rodada em observação, em segundos — verify.watch)' } else { ' (trecho único; ATENÇÃO: sem verify.compile a compilação dos mutantes NÃO foi conferida — só aparece na mutação)' }))
            try { New-Item -ItemType Directory -Force $dir | Out-Null; [System.IO.File]::WriteAllText((Join-Path $dir 'precheck.json'), ([ordered]@{ tree = $tree; at = (Get-Date -Format 'yyyy-MM-ddTHH:mm:ss'); compile = [bool]$compile; watch = [bool]$preWatch; ok = @($okIds); problems = $probs.Count } | ConvertTo-Json -Compress), $utf8) } catch { }
            # v3.54: a mutação declarada pela regra é do dev — o trecho dele se corrige no relatório, sem GAP.
            foreach ($p in $probs) { $own = $p -match '^(M\d+):' -and @($pm | Where-Object { $_.Id -eq $Matches[1] -and $_.Source -eq 'dev' }).Count; [Console]::Out.WriteLine("  $p — " + $(if ($own) { 'a linha é sua (mutação pela regra): corrija o trecho no bloco **Mutações:** do relatório' } else { 'o plano é do Arquiteto: 🔺 GAP com esta linha' })) }
            if ($probs.Count) { exit 1 } elseif ($Precheck) { exit 0 }
        }
        $full = if ($prev) { $prev.full } else { $null }
        if ($null -eq $full -or [string]$full.tree -ne $tree) { [Console]::Error.WriteLine("verify: a mutação roda sobre a árvore do último full — rode -Mode full antes (árvore agora $($tree.Substring(0, 12)))."); exit 2 }
        $planText = Read-Text (Join-Path $Root $Plan)
        $planMuts = @(Get-TaskMutations $Root $Plan $planText $Task)   # v3.54: com o trecho do dev nas declaradas pela regra
        $muts = $planMuts
        if ($Only.Count) { $muts = @($muts | Where-Object { $Only -contains $_.Id }) }
        if ($muts.Count -eq 0) { [Console]::Error.WriteLine('verify: nenhuma linha "- M<k> · teste `…` · `…` · `trecho` → `mutante`" em **Mutações:** do plano' + $(if ($Only.Count) { ' com ' + ($Only -join ',') } else { '' }) + '.'); exit 2 }
        # Retomada (v3.47.1): sem -Only, o que já tem resultado conclusivo nesta mesma árvore não roda de novo — a chamada
        # anterior parou no -MaxMinutes e esta continua de onde ela parou.
        $sameTree = $prev -and $prev.mutation -and [string]$prev.mutation.tree -eq $tree
        if (-not $Only.Count -and $sameTree) {
            $doneIt = @(@($prev.mutation.items) | Where-Object { ([string]$_.result) -match '^(ok|falhou)\b' })
            # v3.54: o trecho do dev vive no relatório, fora da árvore — trocado o trecho, a mutação roda de novo.
            $muts = @($muts | Where-Object { $id = $_.Id; $d = @($doneIt | Where-Object { [string]$_.id -eq $id }) | Select-Object -First 1; -not $d -or ($_.Source -eq 'dev' -and ([string]$d.find -ne [string]$_.Find -or [string]$d.replace -ne [string]$_.Replace)) })
        }
        $scope = @(Get-PlanScope $planText)
        New-Item -ItemType Directory -Force $dir | Out-Null
        $items = @(); $pending = @()
        $budget = [System.Diagnostics.Stopwatch]::StartNew(); $lastSec = 0; $ranAny = $false
        $base = @{}   # teste → $null (passou e executou) ou o motivo de não servir de linha de base
        # v3.58.2: com verify.watch, as mutações do mesmo teste rodam juntas numa sessão (ordem do plano mantida dentro do teste).
        $anyWatch = @($muts | Where-Object { Get-WatchSpec (Resolve-FocusedItem $focusedItems ([string]$_.Test)) }).Count -gt 0
        if ($anyWatch) { $order = @(); foreach ($m1 in $muts) { if ($order -notcontains [string]$m1.Test) { $order += [string]$m1.Test } }; $muts = @(foreach ($t1 in $order) { $muts | Where-Object { [string]$_.Test -eq $t1 } }) }
        $ws = $null; $watchOff = @{}; $wsN = 0
        try {
        foreach ($mu in $muts) {
            $rel = ($mu.File -replace '\\', '/') -replace '^\./', ''
            $item = [ordered]@{ id = $mu.Id; test = $mu.Test; file = $rel; result = ''; exit = $null; decisive = @(); log = '' }
            # v3.54: a declarada pela regra leva a regra e o trecho do dev ao registro — o QA confere que ela ataca a regra.
            if ($mu.Source -eq 'dev') { $item.rule = $mu.Rule; $item.find = $mu.Find; $item.replace = $mu.Replace }
            if ($mu.Problem) { $item.result = "inconclusivo — $($mu.Problem)"; $items += $item; continue }
            $full2 = Join-Path $Root $rel
            if ($scope -notcontains $rel) { $item.result = 'inconclusivo — arquivo fora de **Arquivos tocados:** do plano'; $items += $item; continue }
            if (-not (Test-Path -LiteralPath $full2)) { $item.result = 'inconclusivo — arquivo não existe'; $items += $item; continue }
            if ($mu.Find -eq '') { $item.result = 'inconclusivo — trecho vazio no plano (crase dupla ou trecho com crase: escolha outro trecho)'; $items += $item; continue }
            # Orçamento: a próxima execução não cabe → fica pendente para a próxima chamada (a primeira sempre roda).
            if ($ranAny -and ($budget.Elapsed.TotalSeconds + $lastSec) -gt ($MaxMinutes * 60)) { $pending += $mu.Id; continue }
            $ranAny = $true
            $fi = Resolve-FocusedItem $focusedItems $mu.Test
            if (-not $fi) { [Console]::Error.WriteLine("verify: nenhum item de verify.focused casa o teste $($mu.Test) (paths) e não há item padrão sem paths."); exit 2 }
            $spec = if ($watchOff.ContainsKey([string]$mu.Test)) { $null } else { Get-WatchSpec $fi }
            if ($ws -and (-not $spec -or $ws.Test -ne [string]$mu.Test)) { Stop-WatchSession $ws; $ws = $null }
            if ($spec -and -not $ws) {
                $wsN++
                $ws = Start-WatchSession $spec ([string]$mu.Test) $fi (Join-Path $dir "mutation-watch-$wsN.log")
                $first = Wait-WatchRun $ws ($script:timeoutMinutes * 60)
                if ($first.State -ne 'run') {
                    $script:watchNotes += "a observação de $($mu.Test) não chegou à 1ª rodada ($($first.State)) — as mutações dele rodam a frio; saída em $((Join-Path $dir "mutation-watch-$wsN.log").Substring($Root.Length + 1) -replace '\\', '/')"
                    Stop-WatchSession $ws; $ws = $null; $watchOff[[string]$mu.Test] = $true
                } elseif (-not $base.ContainsKey($mu.Test)) {
                    $bk = 'base-' + ($base.Count + 1)
                    $b = Complete-WatchRun $ws $first $bk (Join-Path $dir "mutation-$bk.log")
                    $bw = Get-Inconclusive (Join-Path $Root $b.log)
                    $base[$mu.Test] = if ([int]$b.exit -ne 0) { "o teste falha sem mutação (linha de base exit $($b.exit), $($b.log))" } elseif ($bw) { "a linha de base não executou teste: $bw" } else { $null }
                    $lastSec = $b.seconds
                }
            }
            if (-not $base.ContainsKey($mu.Test)) {
                $bk = 'base-' + ($base.Count + 1)
                $b = Invoke-Logged $bk $fi.Command.Replace('{tests}', (Format-Tests @($mu.Test) $fi)) (Join-Path $dir "mutation-$bk.log")
                $bw = Get-Inconclusive (Join-Path $Root $b.log)
                $base[$mu.Test] = if ([int]$b.exit -ne 0) { "o teste falha sem mutação (linha de base exit $($b.exit), $($b.log))" } elseif ($bw) { "a linha de base não executou teste: $bw" } else { $null }
                $lastSec = $b.seconds
            }
            if ($base[$mu.Test]) { $item.result = "inconclusivo — $($base[$mu.Test])"; $items += $item; continue }
            $bytes = [System.IO.File]::ReadAllBytes($full2)
            $bom = $bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF
            $skip = if ($bom) { 3 } else { 0 }
            $text = (New-Object System.Text.UTF8Encoding($false)).GetString($bytes, $skip, $bytes.Length - $skip)
            $hits = 0; $ix = $text.IndexOf($mu.Find, [StringComparison]::Ordinal); $first = $ix
            while ($ix -ge 0) { $hits++; $ix = $text.IndexOf($mu.Find, $ix + [Math]::Max(1, $mu.Find.Length), [StringComparison]::Ordinal) }
            if ($hits -ne 1) { $item.result = "inconclusivo — o trecho aparece $hits vez(es) em $rel (precisa ser 1)"; $items += $item; continue }
            $mutated = $text.Substring(0, $first) + $mu.Replace + $text.Substring($first + $mu.Find.Length)
            [System.IO.File]::WriteAllBytes((Join-Path $dir 'mutation.bak'), $bytes)
            [System.IO.File]::WriteAllText((Join-Path $dir 'mutation-pending.json'), (@{ file = $rel; id = $mu.Id } | ConvertTo-Json -Compress), $utf8)
            $w1 = $null; $badRestore = ''
            try {
                if ($ws) { Start-Sleep -Milliseconds 400; $null = Read-WatchText $ws }   # o que sobrou da rodada anterior não conta
                [System.IO.File]::WriteAllText($full2, $mutated, (New-Object System.Text.UTF8Encoding($bom)))
                if ($ws) {
                    $w1 = Wait-WatchRun $ws ($script:timeoutMinutes * 60)
                    $r = Complete-WatchRun $ws $w1 $mu.Id (Join-Path $dir "mutation-$($mu.Id).log")
                } else {
                    $r = Invoke-Logged $mu.Id $fi.Command.Replace('{tests}', (Format-Tests @($mu.Test) $fi)) (Join-Path $dir "mutation-$($mu.Id).log")
                }
            } finally {
                [System.IO.File]::WriteAllBytes($full2, $bytes)
                foreach ($tmpf in 'mutation-pending.json', 'mutation.bak') { $pth = Join-Path $dir $tmpf; if (Test-Path -LiteralPath $pth) { [System.IO.File]::Delete($pth) } }
            }
            # Em observação, o arquivo restaurado dispara outra rodada: ela tem de voltar verde antes do próximo mutante — senão o
            # teste não é estável e o "pegou" deste mutante não prova nada; a sessão sai e o resto do teste roda a frio.
            if ($ws) {
                if ($w1.State -in 'timeout', 'died') { $badRestore = "a rodada em observação $(if ($w1.State -eq 'timeout') { 'não terminou' } else { 'perdeu o runner' })" }
                else {
                    $w2 = Wait-WatchRun $ws ($script:timeoutMinutes * 60)
                    $why2 = if ($w2.State -ne 'run') { $w2.State } elseif ([regex]::IsMatch($w2.Text, $ws.Spec.Failed)) { 'teste reprovado' } else { Get-InconclusiveText $w2.Text }
                    if ($why2) { $badRestore = "com o arquivo restaurado, a rodada em observação não voltou verde ($why2)" }
                }
                if ($badRestore) { $script:watchNotes += "$($mu.Id): $badRestore — a observação de $($mu.Test) foi encerrada; o resto dele roda a frio"; Stop-WatchSession $ws; $ws = $null; $watchOff[[string]$mu.Test] = $true }
            }
            $item.exit = $r.exit; $item.decisive = $r.decisive; $item.log = $r.log
            $item.result = Get-MutationVerdict $r
            if ($r.Contains('watch')) { $item.watch = $true }
            if ($badRestore -and ([string]$item.result).StartsWith('ok')) { $item.result = "inconclusivo — $badRestore" }
            $lastSec = $r.seconds
            $items += $item
        }
        } finally { if ($ws) { Stop-WatchSession $ws; $ws = $null } }
        $after = Get-WorkTree $Root
        if ($after -ne $tree) { [Console]::Error.WriteLine("verify: ERRO — a árvore não voltou igual depois das mutações ($($tree.Substring(0, 12)) → $($after.Substring(0, 12))). Confira com git status/git diff antes de seguir."); exit 2 }
        # Amostragem (-Only) e retomada sobre a mesma árvore substituem só as mutações que rodaram; as outras do registro ficam.
        $merged = @()
        if ($sameTree) { $ran = @($items | ForEach-Object { $_.id }); $merged = @(@($prev.mutation.items) | Where-Object { $ran -notcontains [string]$_.id }) }
        $all = @($merged) + @($items) | Sort-Object { [int](([string]$_.id) -replace '\D', '') }
        $res = [ordered]@{ task = $Task; full = $prev.full; focused = $prev.focused; mutation = [ordered]@{ at = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'); tree = $tree; plan = $Plan; only = $Only; pending = $pending; items = $all } }
        [System.IO.File]::WriteAllText($resPath, ($res | ConvertTo-Json -Depth 8), $utf8)
        $want = @($(if ($Only.Count) { $Only } else { $planMuts | ForEach-Object { $_.Id } }))
        $mine = @($all | Where-Object { $want -contains [string]$_.id })
        $okN = @($mine | Where-Object { ([string]$_.result).StartsWith('ok') }).Count
        $badM = @($mine | Where-Object { -not ([string]$_.result).StartsWith('ok') })
        [Console]::Out.WriteLine("verify mutation $Task · árvore $($tree.Substring(0, 12)) (restaurada igual) · $okN de $($want.Count) mutação(ões) pegas pelo teste" + $(if ($pending.Count) { " · $($pending.Count) pendente(s)" } else { '' }) + " · $($resPath.Substring($Root.Length + 1) -replace '\\', '/')")
        foreach ($it in $items) { [Console]::Out.WriteLine("  $($it.id) $($it.file): $($it.result)" + $(if ($null -ne $it.exit) { " · exit $($it.exit) · $(@($it.decisive) | Select-Object -Last 1)" } else { '' }) + $(if ($it.Contains('rule')) { " · regra: $($it.rule) · trecho do dev: ``$($it.find)`` → ``$($it.replace)``" } else { '' })) }
        foreach ($it in @($merged | Where-Object { $want -contains [string]$_.id })) { [Console]::Out.WriteLine("  $($it.id) $($it.file): $($it.result) (chamada anterior, mesma árvore)") }
        $wItems = @($items | Where-Object { $_.Contains('watch') }).Count
        if ($wItems) { [Console]::Out.WriteLine("  em observação (verify.watch): $wItems mutação(ões) numa recompilação incremental, $wsN sessão(ões) do runner — sem partida a frio por mutante") }
        foreach ($n in @($script:watchNotes | Select-Object -Unique)) { [Console]::Out.WriteLine("  observação: $n") }
        if ($pending.Count) { [Console]::Out.WriteLine("  parcial: $($pending -join ', ') não couberam em -MaxMinutes $MaxMinutes — rode o MESMO comando de novo; ele continua de onde parou."); exit 3 }
        if ($badM.Count) { exit 1 }
        exit 0
    }

    # v3.57.3: a linha **Verificação:** do plano (lib.ps1 Get-PlanVerification) — "comando" vira o passo "plano".
    $planFile = if ($Plan) { Join-Path $Root $Plan } else { Get-TaskPlanPath $Root $Task }
    $pver = if ($planFile -and (Test-Path -LiteralPath $planFile -PathType Leaf)) { Get-PlanVerification (Read-Text $planFile) } else { $null }
    $planCmd = if ($pver -and $pver.Mode -eq 'comando') { [string]$pver.Command } else { '' }
    $keys = if ($Mode -eq 'focused') { if ($planCmd -and -not $Tests.Count) { @('lint') } else { @('focused', 'lint') } } else { @('build', 'lint', 'suite', 'coverage') }   # $plan seria o -Plan (string)
    $jobs = @()
    foreach ($k in $keys) {
        if ($k -eq 'focused') {
            # v3.55.0 (B1): com "paths", os testes se agrupam pelo comando que o caminho escolhe; sem, todo comando leva todos os testes.
            $routed = @($focusedItems | Where-Object { $_.Paths.Count }).Count -gt 0
            if (-not $routed) { $i = 0; foreach ($fi0 in $focusedItems) { $i++; $jobs += @{ Key = $(if ($i -gt 1) { "focused$i" } else { 'focused' }); Cmd = $fi0.Command; FItem = $fi0 } }; continue }
            $groups = [ordered]@{}
            foreach ($tp in @(Split-List $Tests)) {
                $fi1 = Resolve-FocusedItem $focusedItems $tp
                if (-not $fi1) { [Console]::Error.WriteLine("verify: nenhum item de verify.focused casa o teste $tp (paths) e não há item padrão sem paths."); exit 2 }
                $gk1 = 'k' + [array]::IndexOf(@($focusedItems), $fi1)   # chave de texto: o índice inteiro de um [ordered] é posicional
                if (-not $groups.Contains($gk1)) { $groups[$gk1] = @() }
                $groups[$gk1] += $tp
            }
            $i = 0
            foreach ($gk in @($groups.Keys)) { $i++; $fi2 = @($focusedItems)[[int]$gk.Substring(1)]; $jobs += @{ Key = $(if ($i -gt 1) { "focused$i" } else { 'focused' }); Cmd = $fi2.Command; FItem = $fi2; Tests = @($groups[$gk]) } }
            continue
        }
        $i = 0; foreach ($c in (Get-Commands $verify $k)) { $i++; $jobs += @{ Key = $(if ($i -gt 1) { "$k$i" } else { $k }); Cmd = $c } }
    }
    if ($planCmd) { $jobs += @{ Key = 'plano'; Cmd = $planCmd } }
    # v3.59.1 (sprint 6 do garden: suíte de 2935 testes, 10–25 min por rodada, 35 rodadas em 13 Tasks): no full, os comandos
    # curtos (build, lint, plano) vêm antes da suíte e da cobertura — falhou um deles, a suíte não roda (abaixo).
    if ($Mode -eq 'full') { $jobs = @($jobs | Where-Object { $_.Key -notmatch '^(suite|coverage)\d*$' }) + @($jobs | Where-Object { $_.Key -match '^suite\d*$' }) + @($jobs | Where-Object { $_.Key -match '^coverage\d*$' }) }
    if ($Mode -eq 'focused' -and -not $planCmd) {
        if (-not $focusedItems.Count) { [Console]::Error.WriteLine('verify: guards.json → verify sem "focused" (o comando do teste focado, com {tests}).'); exit 2 }
        if ($Tests.Count -eq 0) { [Console]::Error.WriteLine('verify: -Mode focused pede -Tests <arquivos de teste do bloco> (ou o plano declara **Verificação:** comando — `<comando>`).'); exit 2 }
    } elseif ($Mode -eq 'focused' -and $Tests.Count -and -not $focusedItems.Count) { [Console]::Error.WriteLine('verify: guards.json → verify sem "focused" (o comando do teste focado, com {tests}).'); exit 2 }
    elseif ($jobs.Count -eq 0) { [Console]::Error.WriteLine('verify: guards.json → verify sem build, lint, suite nem coverage.'); exit 2 }

    New-Item -ItemType Directory -Force $dir | Out-Null
    $results = @(); $pendingJobs = @()
    # v3.51.4: retomada do full parcial na mesma árvore — os comandos que já rodaram não rodam de novo.
    if ($Mode -eq 'full' -and $prev -and $prev.PSObject.Properties['full_partial'] -and $prev.full_partial -and [string]$prev.full_partial.tree -eq $tree) {
        $results = @(@($prev.full_partial.commands) | ForEach-Object { $h = [ordered]@{}; foreach ($p in $_.PSObject.Properties) { $h[$p.Name] = $p.Value }; $h })
        $doneKeys = @($results | ForEach-Object { [string]$_.key })
        $jobs = @($jobs | Where-Object { $doneKeys -notcontains $_.Key })
    }
    # v3.59.1: full de novo na MESMA árvore (dev em instância nova só para a evidência, K-12 depois de suíte instável, retomada)
    # reaproveita os comandos que já saíram verdes nessa árvore — mesma impressão = mesmo código — e roda só os que falharam.
    # Suíte que roda de novo leva a cobertura junto (ela lê o resumo da suíte). -Fresh roda tudo.
    $reused = @()
    if ($Mode -eq 'full' -and -not $Fresh -and $prev -and $prev.PSObject.Properties['full'] -and $prev.full -and [string]$prev.full.tree -eq $tree) {
        $okPrev = @{}
        foreach ($pc in @($prev.full.commands)) { if ($pc -and [int]$pc.exit -eq 0 -and -not $pc.environment -and [string]$pc.key -ne 'testids') { $okPrev[[string]$pc.key] = $pc } }
        $keepJobs = @()
        # Só o mesmo comando: guards.json → verify trocado depois da rodada roda de novo.
        foreach ($j in @($jobs)) { if ($okPrev.ContainsKey($j.Key) -and [string]$okPrev[$j.Key].command -ne [string]$j.Cmd) { $okPrev.Remove($j.Key) } }
        $suiteAgain = @($jobs | Where-Object { $_.Key -match '^suite\d*$' -and -not $okPrev.ContainsKey($_.Key) }).Count -gt 0
        foreach ($j in $jobs) {
            if ($okPrev.ContainsKey($j.Key) -and -not ($suiteAgain -and $j.Key -match '^coverage\d*$')) {
                $h = [ordered]@{}; foreach ($pp in $okPrev[$j.Key].PSObject.Properties) { $h[$pp.Name] = $pp.Value }
                $h['reused'] = [string]$prev.full.at
                $results += $h; $reused += $j.Key
            } else { $keepJobs += $j }
        }
        $jobs = $keepJobs
    }
    # v3.64.0 (item 7 C, decisão D7): o verde de um comando que declara "inputs" vale enquanto nada do que ele lê mudou desde a
    # última rodada verde dele (lastGreen, que uma rodada vermelha não apaga). No sprint 6 do piloto, a Q-S6e rodou os 3138
    # testes do Karma duas vezes por dois arquivos da ferramenta do alvo, que a suíte nem carrega. A cobertura acompanha a suíte.
    # A revisão final não aceita esse verde (quality.ps1, Q11) e roda a suíte de fato. -Fresh roda tudo.
    $lgPrev = if ($prev -and $prev.PSObject.Properties['lastGreen'] -and $prev.lastGreen) { $prev.lastGreen } else { $null }
    if ($Mode -eq 'full' -and -not $Fresh -and $lgPrev -and $tree) {
        $keepJobs = @(); $suiteFrom = @{}
        foreach ($j in $jobs) {
            $lg = $lgPrev.PSObject.Properties[$j.Key]; $lg = if ($lg) { $lg.Value } else { $null }
            $base = $j.Key -replace '\d+$', ''; $idx = if ($j.Key -match '(\d+)$') { [int]$Matches[1] } else { 1 }
            $ok = $false; $chg = @()
            if ($lg -and [string]$lg.command -eq [string]$j.Cmd -and $lg.tree) {
                if ($base -eq 'coverage') {
                    $ok = @($suiteFrom.Values | Where-Object { $_ -eq [string]$lg.tree }).Count -gt 0
                } else {
                    $inp = @(Get-CommandInputs $verify $base $idx)
                    if ($inp.Count) {
                        $chg = Get-TreeDiff $Root ([string]$lg.tree) $tree
                        if ($null -ne $chg) {
                            $rxs = @($inp | ForEach-Object { ConvertTo-GlobRegex $_ } | Where-Object { $_ })
                            $ok = -not @($chg | Where-Object { $p = $_; @($rxs | Where-Object { $p -match $_ }).Count }).Count
                        }
                    }
                }
            }
            if ($ok) {
                $h = [ordered]@{}; foreach ($pp in $lg.PSObject.Properties) { if ($pp.Name -notin 'tree', 'at', 'secondsPerTest') { $h[$pp.Name] = $pp.Value } }
                $h['reused'] = [string]$lg.at; $h['reusedBy'] = 'inputs'; $h['reusedTree'] = [string]$lg.tree
                $h['changedOutside'] = @($chg | Select-Object -First 6)
                $results += $h; $reused += $j.Key
                if ($base -eq 'suite') { $suiteFrom[$j.Key] = [string]$lg.tree }
                [Console]::Out.WriteLine("  $($j.Key): reaproveitado do verde de $($lg.at) — nada do que ele lê (inputs) mudou$(if (@($chg).Count) { "; mudaram fora: $((@($chg) | Select-Object -First 4) -join ', ')" })")
            } else { $keepJobs += $j }
        }
        $jobs = $keepJobs
    }
    # v3.59.1: os ids de teste (estáticos, ~2 s) conferidos ANTES da suíte — na T-081 a suíte de 620 s rodou e o full reprovou
    # só pelo testids; corrigido o id, outra suíte inteira.
    $tidLines = @(); $tid = $null
    if ($Mode -eq 'full') {
        $results = @($results | Where-Object { [string]$_.key -ne 'testids' })
        $tsw = [System.Diagnostics.Stopwatch]::StartNew()
        $tid = Get-TestIdFindings $Root $Task
        if ($tid.Applies) {
            $tidLines = @(@($tid.Missing | ForEach-Object { "id ausente no código: $_" }) + @($tid.Untagged | ForEach-Object { "sem id de teste: $_" }))
            $head = if ($tidLines.Count) { "ids de teste: $(@($tid.Missing).Count) id(s) dos cenários fora do código, $(@($tid.Untagged).Count) controle(s) sem id" } else { "ids de teste: $($tid.Ids) id(s) dos cenários no código, $($tid.Files) arquivo(s) de tela com todo controle identificado" }
            $tlog = Join-Path $dir 'full-testids.log'
            $body = @($head) + $tidLines + @($tid.Notes) + @('', "EXIT=$(if ($tidLines.Count) { 1 } else { 0 })")
            [System.IO.File]::WriteAllText($tlog, ($body -join "`n") + "`n", $utf8)
            $results += [ordered]@{ key = 'testids'; command = 'ids de teste dos cenários e dos controles (verify.ps1, v3.53.6)'; exit = $(if ($tidLines.Count) { 1 } else { 0 }); seconds = [int]$tsw.Elapsed.TotalSeconds
                                    log = ($tlog.Substring($Root.Length + 1) -replace '\\', '/'); lines = $body.Count; decisive = @($head); environment = $null; hygiene = @() }
        }
    }
    # v3.59.1: comando curto que falhou (build, lint, plano, testids) — a suíte e a cobertura não rodam: o full já está
    # vermelho e o dev roda outro depois de corrigir; a suíte rodada assim era descartada inteira.
    $shortFailed = { @($results | Where-Object { [int]$_.exit -ne 0 -and [string]$_.key -notmatch '^(suite|coverage)\d*$' } | ForEach-Object { [string]$_.key }) }
    $skipped = @()
    # v3.58.4 (sprint 6 do garden, T-081): memória livre antes da suíte. O Claude Code encerrou o full no teste 2925 de 2926
    # ("the system is running low on memory") com o emulador ligado desde o accept (4,1 GB) e a VM do Docker do build do APK
    # (até 4,8 GB) ao lado da suíte do Karma (pico medido de 6,6 GB) — 10 min perdidos e a Task parada. Abaixo de
    # verify.minFreeMB (padrão 6144; 0 desliga), o emulador local que a suíte não usa é desligado (target.ps1 -Release: nunca no
    # meio de um accept); ainda abaixo, a suíte segue com o aviso e os maiores consumidores — fechar o resto é do stakeholder.
    $memNotes = @()
    if ($Mode -eq 'full' -and @($jobs | Where-Object { $_.Key -match '^suite\d*$' }).Count -and -not @(& $shortFailed).Count) {
        $minFree = if ($verify.PSObject.Properties['minFreeMB'] -and $null -ne $verify.minFreeMB) { [int]$verify.minFreeMB } else { 6144 }
        $free = Get-FreeMemoryMB
        if ($minFree -gt 0 -and $free -ge 0 -and $free -lt $minFree) {
            $rel = Invoke-TargetRelease $Root
            if ($rel.Ran) { [Console]::Out.WriteLine("verify: memória livre $free MB, abaixo de $minFree MB (verify.minFreeMB) antes da suíte — alvo: $($rel.Text)") }
            if ($rel.Freed) { Start-Sleep -Seconds 3 }
            $free2 = Get-FreeMemoryMB
            if ($free2 -ge 0 -and $free2 -lt $minFree) {
                $top = Get-TopMemoryText 5
                $memNotes += "memória livre $free2 MB antes da suíte (verify.minFreeMB $minFree)$(if ($top) { "; maiores consumidores: $top" }). A suíte rodou assim; com pouca memória o runner e o navegador da suíte podem cair no meio — o stakeholder fecha o que não é da construção (VM do Docker depois do build do APK, sessões e janelas paradas)"
                [Console]::Out.WriteLine("  atenção: $($memNotes[-1])")
            } elseif ($rel.Freed) { [Console]::Out.WriteLine("verify: memória livre agora $free2 MB — a suíte segue") }
        }
    }
    $budget = [System.Diagnostics.Stopwatch]::StartNew(); $lastSec = 0; $ranAny = $false
    $estimates = if ($Mode -eq 'full') { Get-CommandEstimates $Root } else { @{} }
    foreach ($j in $jobs) {
        # v3.57.1 (note.md item 3, sprint 5 do garden): a cobertura lê o resumo que a suíte grava. Com a suíte pendente (não
        # coube na chamada), a cobertura rodava ANTES dela e lia o resumo da rodada anterior — "não medido" sem resumo, ou verde
        # com o dado velho. No garden era todo full: suíte de 540-820 s, sempre na chamada seguinte. Agora a cobertura espera a
        # suíte; e, curta pela história (≤ 60 s), roda logo depois dela mesmo fora do orçamento, em vez de custar outra chamada.
        $isCov = $j.Key -match '^coverage\d*$'
        if ($Mode -eq 'full' -and $j.Key -match '^(suite|coverage)\d*$' -and @(& $shortFailed).Count) { $skipped += $j.Key; continue }
        if ($Mode -eq 'full' -and $isCov -and @($pendingJobs | Where-Object { $_ -match '^suite\d*$' }).Count) { $pendingJobs += $j.Key; continue }
        $need = if ($estimates.ContainsKey($j.Key)) { [int]$estimates[$j.Key] } else { $lastSec }   # v3.52.3: a história da chave
        $shortCov = $isCov -and $estimates.ContainsKey($j.Key) -and [int]$estimates[$j.Key] -le 60
        if ($Mode -eq 'full' -and $ranAny -and -not $shortCov -and ($budget.Elapsed.TotalSeconds + $need) -gt ($MaxMinutes * 60)) { $pendingJobs += $j.Key; continue }
        $ranAny = $true
        $jt = if ($j.ContainsKey('Tests')) { $j.Tests } else { $Tests }
        $r1 = Invoke-Logged $j.Key $j.Cmd.Replace('{tests}', (Format-Tests $jt $j.FItem)) (Join-Path $dir "$Mode-$($j.Key).log")
        $results += $r1; $lastSec = $r1.seconds
    }
    # v3.53.6 (sprint 5 do garden, item 4): ids de teste — (a) todo id dos cenários de tela da Task existe no código de
    # produção; (b) nenhum controle interativo sem id nos arquivos da Task. Entra como mais um comando (chave "testids"), então
    # o check, o close.ps1 (R7-verify) e o QA o leem como os outros. v3.59.1: conferido antes da suíte (acima).
    # v3.52.3 (note.md item 5): comando perto do teto por comando — ao passar dele, vira exit 4 (ambiente) sem defeito no código.
    # v3.68.0: passar do teto não é mais falha de ambiente enquanto o comando anda (o prazo estende); o aviso diz isso e traz a
    # tendência do histórico do comando. O comando que já estendeu tem o aviso próprio (Invoke-Logged).
    $near = @($results | Where-Object { $cl = [int]((Get-CommandTimeout ([string]$_.key)) * 60); -not $_.environment -and [int]$_.seconds -ge 0.8 * $cl -and -not ($_.limits -and ([int]$_.limits.extended -gt 0 -or [double]$_.limits.final -gt [double]$_.limits.start + 0.01)) } | ForEach-Object { $ceil = [int]((Get-CommandTimeout ([string]$_.key)) * 60); $exN = Get-CommandExpectation $Root ([string]$_.key) ([string]$_.command); $tr = if ($exN -and $exN.FirstSec -gt 0 -and $exN.LastSec -gt $exN.FirstSec * 1.1) { "; nas últimas $($exN.N) rodadas verdes foi de $([int]($exN.FirstSec / 60)) a $([int]($exN.LastSec / 60)) min" } else { '' }; "$($_.key) levou $($_.seconds) s, $([int](100 * [int]$_.seconds / $ceil)) % do teto por comando ($ceil s, verify.timeoutMinutes$(if ($_.key -match '^build' -and $verify.PSObject.Properties['buildTimeoutMinutes']) { ' / buildTimeoutMinutes' }))$tr — passando dele, o verify estende o prazo enquanto o comando anda, até o teto duro (v3.68.0). Reporte a quem orquestra: o projeto divide o comando em guards.json → verify (lista: suite, suite2…); teto acima de 9 min passa dos 600 s da ferramenta" })
    $after = Get-WorkTree $Root
    $run = [ordered]@{ at = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'); tree = $tree; tree_after = $after; tests = $Tests; commands = $results }
    if ($skipped.Count) { $run['skipped'] = $skipped }
    if ($reused.Count) { $run['reused'] = $reused; $run['reused_from'] = [string]$prev.full.at }

    $res = [ordered]@{ task = $Task; full = $null; focused = $null; mutation = $null; full_partial = $null }
    if ($prev) { foreach ($k in 'full', 'focused', 'mutation') { if ($prev.PSObject.Properties[$k]) { $res[$k] = $prev.$k } } }
    # v3.64.0 (item 7 A e C): o último verde de cada comando do full — árvore, hora, resultado e o ritmo (segundos por teste).
    # Uma rodada vermelha não o apaga; o reaproveitado por inputs não o renova.
    $lgNew = [ordered]@{}
    if ($lgPrev) { foreach ($pp in $lgPrev.PSObject.Properties) { $lgNew[$pp.Name] = $pp.Value } }
    if ($Mode -eq 'full' -and $tree) {
        foreach ($rr in @($results)) {
            $rk = [string]$rr.key
            if (-not $rk -or $rk -eq 'testids' -or [int]$rr.exit -ne 0 -or $rr.environment -or $rr.reused) { continue }
            $e1 = [ordered]@{}; foreach ($kk in @($rr.Keys)) { $e1[$kk] = $rr[$kk] }
            $e1['tree'] = $tree; $e1['at'] = $run.at
            $tot = 0; foreach ($dl in @($rr.decisive)) { $mm = [regex]::Match([string]$dl, 'Executed (\d+) of (\d+)'); if ($mm.Success) { $tot = [int]$mm.Groups[2].Value } }
            if ($tot -gt 0 -and [int]$rr.seconds -gt 0) { $e1['secondsPerTest'] = [Math]::Round([double]$rr.seconds / $tot, 3) }
            $lgNew[$rk] = $e1
        }
    }
    if ($lgNew.Count) { $res['lastGreen'] = $lgNew }
    if ($pendingJobs.Count) { $res.full_partial = [ordered]@{ tree = $tree; commands = $results; pending = $pendingJobs } }
    else { $res[$Mode] = $run }
    [System.IO.File]::WriteAllText($resPath, ($res | ConvertTo-Json -Depth 8), $utf8)
    if ($pendingJobs.Count) {
        [Console]::Out.WriteLine("verify full $Task · árvore $($tree.Substring(0, 12)) · PARCIAL: $(@($results).Count) comando(s) rodado(s), pendente(s): $($pendingJobs -join ', ')")
        foreach ($r in $results) { [Console]::Out.WriteLine("  $($r.key): exit $($r.exit) · $($r.seconds) s · $(@($r.decisive) | Select-Object -Last 1)") }
        foreach ($w in @($near) + $memNotes) { [Console]::Out.WriteLine("  atenção: $w") }
        [Console]::Out.WriteLine("  parcial: rode o MESMO comando de novo — ele continua de onde parou (exit 3); a árvore não pode mudar entre as chamadas.")
        exit 3
    }

    $bad = @($results | Where-Object { [int]$_.exit -ne 0 })
    $envBad = @($results | Where-Object { $_.environment })
    # v3.69.1 (régua de qualidade, plano §5.3): full verde → a medida da Task (só com código de produção na lista do plano,
    # decisão 4) contra os limites e a régua, em quality.json ao lado do result.json. Não muda o exit do verify: quem
    # reprova é o close (R7-qualidade). Mesma árvore com medida boa: reaproveitada.
    $qmLines = @()
    if ($Mode -eq 'full' -and -not $bad.Count -and $tree) {
        $qjp = Join-Path $dir 'quality.json'
        $qjOld = $null; if (Test-Path -LiteralPath $qjp) { try { $qjOld = Read-Text $qjp | ConvertFrom-Json } catch { } }
        try {
            $baseAt = [string](Get-QmProp (Read-QmBaseline $Root) 'at')
            $scopeQ = if ($planFile -and (Test-Path -LiteralPath $planFile -PathType Leaf)) { @(Get-PlanScope (Read-Text $planFile)) } else { @() }
            $prodKey = (@($scopeQ | ForEach-Object { ConvertTo-QmPath $_ } | Where-Object { Test-QmProdCode $Root $_ } | Sort-Object -Unique) -join '|')
            # mesma árvore, mesma régua e a mesma lista de produção do plano: a medida vale. v3.73.0: a medida de antes dela
            # (sem "owned") julgava o arquivo inteiro — não se reaproveita. v3.77.2: "mesma régua" é o baseline.json inteiro
            # (Get-QmBaselineStamp), não só o "at" — a exceção do -Debt muda a régua sem mudar o "at"; sem a impressão
            # (medida anterior à v3.77.2), mede de novo.
            $baseStamp = Get-QmBaselineStamp $Root
            $sameRuler = $qjOld -and [string]$qjOld.base -eq $baseAt -and $qjOld.PSObject.Properties['baseStamp'] -and [string]$qjOld.baseStamp -eq $baseStamp
            if ($qjOld -and [string]$qjOld.tree -eq $tree -and -not $qjOld.error -and $sameRuler -and ((@($qjOld.files) | Sort-Object -Unique) -join '|') -eq $prodKey -and $qjOld.PSObject.Properties['owned']) { $qm = $qjOld; $qmLines += "qualidade: medida de $($qm.at) reaproveitada (mesma árvore, mesma régua)" }
            else {
                if ($qjOld -and [string]$qjOld.tree -eq $tree -and -not $sameRuler) { $qmLines += "qualidade: a régua mudou desde a medida de $($qjOld.at) (exceção ou régua regravada) — medida de novo" }
                # v3.73.0: só as linhas da Task (git blame) — o alheio que segue igual desde o início dela não é dela.
                $sQ = if ($planFile) { Split-Path (Split-Path $planFile) } else { '' }
                $alienQ = if ($sQ -and (Test-Path -LiteralPath (Join-Path $sQ 'handoff'))) { @(Get-ForeignUnchanged $Root $sQ $Task) } else { @() }
                $sinceQ = if ($sQ) { Get-TaskFirstStart $sQ $Task } else { $null }   # v3.79.0: commit com o id dela feito antes de ela começar não é dela
                $qm = Invoke-QmTaskMeasure $Root $dir $scopeQ $tree $script:timeoutMinutes $verify.env $Task $alienQ $sinceQ
            }
            if (-not $qm.applies) { $qmLines += "qualidade: n-a — $($qm.why)" }
            else {
                $ownN = -1; $ow = $qm.owned   # a medida nova é um [ordered]; a reaproveitada vem do JSON
                if ($ow -is [System.Collections.IDictionary]) { $ownN = @($ow.Values | Where-Object { [int]$_ -gt 0 }).Count } elseif ($ow) { $ownN = @($ow.PSObject.Properties | Where-Object { [int]$_.Value -gt 0 }).Count }
                $qmLines += "qualidade ($(if ($ownN -ge 0) { "$ownN de $(@($qm.files).Count) arquivo(s) de produção do plano com linha da Task (git blame)" } else { "$(@($qm.files).Count) arquivo(s) de produção da Task" }), régua: $($qm.enforcement)): " + $(if (@($qm.violations).Count) { "$(@($qm.violations).Count) violação(ões) — o close não fecha (R7-qualidade): corrija dentro do plano; mudança de desenho é 🔺 GAP; afrouxar limite ou mexer na régua nunca é do dev" } else { 'nenhuma violação no diff' })
                foreach ($v in @($qm.violations | Select-Object -First 8)) { $qmLines += "  $v" }
                foreach ($w in @($qm.warnings | Select-Object -First 4)) { $qmLines += "  aviso $w" }
                if (@($qm.unmeasured).Count) { $qmLines += "  sem medida: $(@($qm.unmeasured) -join ', ') — fica com o portão do sprint (standards/quality-measure.md §5)" }
                if ($qm.error) { $qmLines += "  ferramenta: $($qm.error)" }
            }
        } catch { $qmLines += "qualidade: a medida da Task não rodou — $($_.Exception.Message)"; [System.IO.File]::WriteAllText($qjp, ([ordered]@{ at = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'); tree = $tree; applies = $true; error = $_.Exception.Message } | ConvertTo-Json), $utf8) }
    }
    [Console]::Out.WriteLine("verify $Mode $Task · árvore $($tree.Substring(0, 12)) · " + $(if ($envBad.Count) { "FALHA DE AMBIENTE em $($envBad.Count) comando(s)" } elseif ($bad.Count) { "$($bad.Count) comando(s) com falha" } else { 'tudo exit 0' }) + " · $($resPath.Substring($Root.Length + 1) -replace '\\', '/')")
    foreach ($r in $results) { [Console]::Out.WriteLine("  $($r.key): exit $($r.exit) · $($r.seconds) s · $(@($r.decisive) | Select-Object -Last 1) · log $($r.log) ($($r.lines) linhas)$(if ($r.Contains('reused')) { " · reaproveitado da rodada de $($r['reused']) (mesma árvore)" })") }
    if ($skipped.Count) { [Console]::Out.WriteLine("  não rodou: $($skipped -join ', ') — $((& $shortFailed) -join ', ') falhou antes; a suíte rodada assim seria descartada. Corrija e rode o full de novo.") }
    if ($reused.Count) { [Console]::Out.WriteLine("  mesma árvore do full de $([string]$prev.full.at): $($reused -join ', ') reaproveitado(s), sem rodar de novo (-Fresh roda tudo)") }
    foreach ($r in $envBad) { [Console]::Out.WriteLine("  ambiente ($($r.key)): $($r.environment)") }
    foreach ($l in $qmLines) { [Console]::Out.WriteLine("  $l") }
    # v3.53.6 (item 4): cada id ausente (com o cenário e o .scn) e cada controle sem id (arquivo:linha).
    foreach ($l in @($tidLines | Select-Object -First 40)) { [Console]::Out.WriteLine("    $l") }
    if ($tidLines.Count -gt 40) { [Console]::Out.WriteLine("    … e mais $($tidLines.Count - 40) no log testids") }
    # v3.57.0 (item 7): o aviso de atributo divergente e os ids dinâmicos declarados (não conferidos) saem no console, não só no log.
    if ($Mode -eq 'full' -and $tid) { foreach ($nt in @($tid.Notes | Where-Object { $_ -match '^(atributo de teste|id dinâmico)' })) { [Console]::Out.WriteLine("  ids de teste: $nt") } }
    if ($tidLines.Count) { [Console]::Out.WriteLine('  ids de teste: o dev cria no código o id que o .scn cita (testTag / data-testid, standards/stacks/<tecnologia>/guide.md) e põe id em todo controle interativo; exceção só com "// sem-testid: <motivo>" na linha ou na anterior') }
    foreach ($w in @($script:hygieneWarnings) + $near + $memNotes) { [Console]::Out.WriteLine("  atenção: $w") }
    if ($Mode -eq 'full' -and $pver -and $pver.Mode -eq 'dispensada') { [Console]::Out.WriteLine("  o plano dispensa o verify full (**Verificação:** dispensada — $($pver.Reason)): o close.ps1 não o exige e o QA revisa a dispensa no portão; esta rodada fica como evidência a mais") }
    if ($planCmd) { [Console]::Out.WriteLine("  plano: o comando de **Verificação:** do plano rodou como o passo 'plano' (``$planCmd``)") }
    # v3.57.0 (plugin-report do sprint 5 do garden, item 14): o APK mais velho que o código só aparecia no accept (exit 2, "reconstrua"),
    # depois do dev e do QA. Ao fim de um full verde, num projeto com alvo android, o aviso vem já aqui: o build não regerou o APK.
    if ($Mode -eq 'full' -and -not $envBad.Count -and -not $bad.Count) {
        $tcA = Get-TargetsConfig $Root
        # v3.81.5: Task sem cenário no alvo (**Cenários:** nenhum, ou o aceite não roda) não instala APK — o aviso só confundia.
        $pscA = if ($planFile -and (Test-Path -LiteralPath $planFile -PathType Leaf)) { Get-PlanScenarios (Read-Text $planFile) } else { $null }
        if ($tcA -and $tcA.PSObject.Properties['android'] -and -not ($pscA -and ($pscA.None -or -not @($pscA.Target).Count))) {
            # v3.57.1 (note.md item 4): o mesmo APK que o accept instala (targets.android.apk, com máscara) e as fontes declaradas.
            $apkA = Get-ProjectApk $Root
            if ($apkA) {
                $stA = Get-ApkStaleness $apkA $Root
                $relA = { param($x) ([string]$x).Replace($Root, '').TrimStart('\', '/') -replace '\\', '/' }
                if ($stA.Twin) { [Console]::Out.WriteLine("  atenção: o APK $(([string]$apkA).Replace($Root, '').TrimStart('\', '/') -replace '\\', '/') é byte a byte igual a $(([string]$stA.Twin).Replace($Root, '').TrimStart('\', '/') -replace '\\', '/'), de $($stA.TwinTime.ToString('yyyy-MM-dd HH:mm:ss')): cópia de um build anterior, não um build novo (v3.65.10)") }
                if ($stA.Stale) { [Console]::Out.WriteLine("  atenção: o APK $(& $relA $stA.ApkFull) é de $($stA.ApkTime.ToString('yyyy-MM-dd HH:mm:ss')) e $(& $relA $stA.File) mudou em $($stA.FileTime.ToString('yyyy-MM-dd HH:mm:ss')): o comando 'build' não regerou o APK — rode $($stA.Task) (ou ponha no verify.build do guards.json) antes do accept, que recusa APK velho (exit 2)") }
                elseif ($stA.Note) { [Console]::Out.WriteLine("  atenção: $($stA.Note)") }
            } else { $adnV = Get-ApkDeclarationNote $Root ''; if ($adnV) { [Console]::Out.WriteLine("  atenção (v3.65.10): $adnV") } }
        }
    }
    if ($after -ne $tree) { [Console]::Out.WriteLine("  atenção: os comandos alteraram a árvore (antes $($tree.Substring(0, 12)), depois $(([string]$after).Substring(0, [Math]::Min(12, ([string]$after).Length)))) — arquivo gerado fora do .gitignore; a evidência vale para a árvore de antes") }
    if ($envBad.Count) { [Console]::Out.WriteLine('  não é defeito do código: não depure; a sessão tenta o reparo do ambiente uma vez (target.ps1 -Repair) e, sem sucesso, bloqueio de ambiente'); exit 4 }
    if ($bad.Count) { exit 1 }
    exit 0
} catch {
    [Console]::Error.WriteLine("verify: erro — $($_.Exception.Message)")
    exit 2
} finally {
    Complete-Call $dir
    if ($script:lockPath) { Remove-Item -LiteralPath $script:lockPath -Force -ErrorAction SilentlyContinue }
}
