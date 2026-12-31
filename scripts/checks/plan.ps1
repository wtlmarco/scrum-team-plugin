# Conferência do plano (v3.46): o Plano de Implementação é contrato, e o que dele é mecânico se confere ANTES de disparar
# o dev — plano reprovado volta ao Arquiteto na mesma instância, sem custo de dev nem ciclo de 🔺 GAP.
# Uso: powershell -NoProfile -File "${CLAUDE_PLUGIN_ROOT}/scripts/checks/plan.ps1" -Plan <caminho do plano> [-Root <projeto>]
# Regras: implementation-plan.md "Regras do formato" 2 (blocos), 15 (lista legível, teste por arquivo), 16 (protegidos),
# 17 (trecho literal ≤ 15 linhas ou validado), 18 (mutações), a variante leve e, desde a v3.51, 21 (render só com layout
# novo), 22 (tamanho: desde a v3.53.2 sem corte; desde a v3.53.6 acima de 30 KB reprova e a Task vai à divisão), 23 (cenários citados existem nos .scn do QA) e 24 (risco);
# desde a v3.52.2, 26 (linhas "- Contagem:" recontadas e premissas "- P<k> ·" medidas ou com quem verifica) e 27 (layout
# novo com a linha **Documentos vivos:**; documento de desenho fora de **Arquivos tocados:** — o Arquiteto o consolida);
# desde a v3.53, 28 (Task com ficha no breakdown: **Li além da ficha:**, nomes comuns no plano, caminhos da ficha existem);
# desde a v3.53.7, 26 também barra premissa de layout medida por leitura e 29 (decisões do sprint citadas, não copiadas);
# desde a v3.55.0, 31 (plano com **Corrige:** T-<nnn> traz "### Testes herdados" na §6) e 32 ("### Comandos da Task" na §7:
# os comandos da Task conferidos contra a lista da G14 + runCommands; instalação, rede, push e destrutivo reprovam).
# v3.57.1: 33 (Layout novo sim sem **Envelope de medidas** reprova; saída "**Envelope de medidas:** nenhum — <motivo>") e 34 (o plano que
# dispensa o aceite em qualquer frase declara a linha **Aceite:**, a única que o cartão lê).
# v3.57.3: 35 (**Verificação:** dispensada — <motivo> | comando — `<comando>`; fora do formato, dispensa com mutação ou comando
# proibido reprovam).
# v3.67.0: 37 (Task de História de evolução — Origem A-<nnn> — com migration ou caminho de guards.json → structural.paths
# precisa do Delta técnico com o ② da História aprovado).
# v3.69.1 (régua de qualidade): 38 (arquivo da lista acima do limite de linhas pede split:, split-by: ou debt: na §2a; new: de
# código fora da pasta do módulo do 03 reprova), a §2a com '· responsabilidade:' em cada new: de código e o porquê de não servir
# a peça de nome parecido (inventário), e as regras 8 e 10 conferidas (**Anel:** e **Standard aplicável:** em todo passo).
# v3.80.0: 42 (a Task que a §3 cita como origem de um pré-requisito está em **Depende de:**) e 43 (a linha '- exceção:'
# com DT do Product Backlog, D-<k> e a chave da regra; o run.ps1 start a grava).
# As mensagens dizem o que corrigir: o Arquiteto não precisa abrir este script (note.md item 7).
# Saída: tabela regra · resultado · linha decisiva. Exit 1 se alguma falhou · 2 = erro de uso.

param(
    [Parameter(Mandatory = $true)][string]$Plan,
    [string]$Root = (Get-Location).Path
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib.ps1')
Assert-ProjectRoot $Root   # v3.81.6
. (Join-Path $PSScriptRoot '..\..\hooks\common.ps1')   # v3.48: glob e guards.json, como as guardas leem
$script:PreToolAsLibrary = $true; . (Join-Path $PSScriptRoot '..\..\hooks\pre-tool.ps1')   # v3.78.1: a leitura da G14 (regra 32)
. (Join-Path $PSScriptRoot 'quality-lib.ps1')          # v3.69.1: a régua de qualidade no plano (regra 38, §2a, regras 8 e 10)
. (Join-Path $PSScriptRoot 'quality-phases.ps1')

$testRe = '(^|/)(tests?|specs?|__tests__)/|(^|/)test_[^/]+$|[._-](test|tests|spec|specs)\.[^/]+$|tests?\.[^/.]+$'

function Get-List([string]$Text, [string]$Label) {
    $m = [regex]::Match($Text, '(?s)\*\*' + [regex]::Escape($Label) + ':\*\*(.*?)(?:\r?\n[ \t]*\r?\n|\r?\n#|\z)')
    if (-not $m.Success) { return $null }
    return @([regex]::Matches($m.Groups[1].Value, '`([^`]+)`') | ForEach-Object { ($_.Groups[1].Value.Trim() -replace '\\', '/') -replace '^\./', '' })
}

try {
    $path = if ([System.IO.Path]::IsPathRooted($Plan)) { $Plan } else { Join-Path $Root $Plan }
    if (-not (Test-Path -LiteralPath $path)) { [Console]::Error.WriteLine("plano: $path não existe."); exit 2 }
    $text = Read-Text $path
    $light = $text -match '\*\*Trilha:\*\*\s*leve\b'

    # ---------- 15 · lista legível e teste por arquivo de produção ----------
    $files = Get-List $text 'Arquivos tocados'
    if ($null -eq $files -or $files.Count -eq 0) { Add-Result 'lista' 'falhou' '**Arquivos tocados:** ausente ou sem caminho entre crases — a G9 nega tudo ao dev' }
    else {
        $tests = @($files | Where-Object { $_ -match $testRe }); $prod = @($files | Where-Object { $_ -notmatch $testRe })
        $noTest = @($prod | Where-Object { $text -notmatch ('sem teste:[^\n]*' + [regex]::Escape($_)) })
        if ($prod.Count -and $tests.Count -eq 0 -and $noTest.Count) { Add-Result 'lista' 'falhou' ("$($prod.Count) arquivo(s) de produção e nenhum de teste na lista, sem 'sem teste: <arquivo> — <motivo>' na §6") }
        else { Add-Result 'lista' 'ok' "$($files.Count) arquivo(s): $($prod.Count) de produção, $($tests.Count) de teste" }
    }

    # ---------- v3.48 · todo arquivo da lista é do executor ----------
    # A G8 nega ao dev arquivo de .team-project/ que não é dele e a G5 nega arquivo de gate — no piloto, o plano mandou o dev
    # escrever documento do time e a Task parou no meio. Aqui o plano volta ao Arquiteto antes.
    if ($files -and $files.Count) {
        $own = Get-Content -LiteralPath (Join-Path $PSScriptRoot '..\..\hooks\ownership.json') -Raw -Encoding UTF8 | ConvertFrom-Json
        $gcfg = Get-GuardConfig $Root
        $iss = @()
        foreach ($f in $files) {
            $rel = Normalize-PathText $f
            if (Test-GlobMatch $rel $gcfg.protectedPaths) { $iss += "$f é arquivo de gate (guards.json → protectedPaths): vai em **Arquivos protegidos:** ver §12, aplicado pela sessão"; continue }
            foreach ($rule in @($own.project)) {
                if (-not (Test-GlobMatch $rel @($rule.paths))) { continue }
                if (@($rule.writers) -notcontains 'developer') {
                    $who = if (@($rule.writers).Count) { (@($rule.writers) | ForEach-Object { $own.roles.$_ }) -join ' · ' } else { 'stakeholder / a sessão' }
                    $iss += "$f é de $who (artifact-ownership.md §1): a G8 nega ao dev — tire da lista e peça ao dono"
                }
                break
            }
        }
        if ($iss.Count) { Add-Result 'dono' 'falhou' ($iss -join '; ') } else { Add-Result 'dono' 'ok' 'todo arquivo da lista é escrito pelo executor (nenhum de gate nem de outro papel)' }
    }

    # ---------- 16 · arquivos protegidos declarados ----------
    if ($text -match '(?m)^\*\*Arquivos protegidos:\*\*\s*(nenhum|ver §12)') { Add-Result 'protegidos' 'ok' ($Matches[0].Trim()) }
    else { Add-Result 'protegidos' 'falhou' 'linha **Arquivos protegidos:** nenhum | ver §12 ausente' }
    # v3.65.14 (K · garden S6, T-067: o plano mandou corrigir um aviso do lint, a configuração do lint era protegida e a G5 só
    # apareceu na construção, com um 🔺 GAP). Plano que cita lint ou formatação, com "Arquivos protegidos: nenhum" e a
    # configuração dessa ferramenta em protectedPaths: aviso, sem reprovar — se o passo pedir mudá-la, o diff vai na §12.
    if ($text -match '(?m)^\*\*Arquivos protegidos:\*\*\s*nenhum' -and $text -match '(?i)\b(e?s?lint\w*|prettier|stylelint|ktlint|detekt|ruff|flake8|rubocop|checkstyle|formata[çc][ãa]o|aviso do lint|warning do lint)\b') {
        $gcfgL = Get-GuardConfig $Root
        $cfgRe = '(?i)(^|/)(\.eslintrc(\.\w+)?|eslint\.config\.\w+|\.prettierrc(\.\w+)?|prettier\.config\.\w+|\.stylelintrc(\.\w+)?|\.editorconfig|detekt\.ya?ml|ruff\.toml|\.flake8|\.rubocop\.yml|checkstyle\.xml|\.globalconfig|[\w.-]+\.ruleset)$'
        $ErrorActionPreference = 'Continue'; $tracked = @(& git -C $Root ls-files 2>$null); $ErrorActionPreference = 'Stop'
        $lintCfg = @($tracked | Where-Object { $_ -match $cfgRe -and $_ -notmatch '(^|/)node_modules/' -and (Test-GlobMatch (Normalize-PathText $_) @($gcfgL.protectedPaths)) } | Select-Object -First 3)
        if ($lintCfg.Count) { Add-Result 'protegidos-lint' 'ok' "atenção: o plano cita lint ou formatação e $($lintCfg -join ', ') é arquivo de gate (protectedPaths) — se algum passo pedir mudá-lo, ponha o diff em **Arquivos protegidos:** ver §12 agora (a sessão aplica); na construção, a G5 nega ao dev e vira 🔺 GAP" }
    }

    # ---------- 2 · blocos acima de 8 arquivos ----------
    if ($files -and $files.Count -gt 8) {
        $blocks = [regex]::Matches($text, '(?ms)^###\s+Bloco\s+(\d+)\b(.*?)(?=^###\s+Bloco\s|^##\s|\z)')
        if ($blocks.Count -eq 0) { Add-Result 'blocos' 'falhou' "$($files.Count) arquivos e nenhum '### Bloco <k>' (regra 2: acima de 8, um bloco por instância de dev)" }
        else {
            $iss = @()
            foreach ($b in $blocks) {
                $k = $b.Groups[1].Value; $body = $b.Groups[2].Value
                $bf = Get-List $body 'Arquivos do bloco'
                if ($null -eq $bf -or $bf.Count -eq 0) { $iss += "bloco $k sem **Arquivos do bloco:**" }
                else {
                    if ($bf.Count -gt 8) { $iss += "bloco $k com $($bf.Count) arquivos (máximo 8)" }
                    $out = @($bf | Where-Object { $files -notcontains $_ }); if ($out.Count) { $iss += "bloco $k cita fora de **Arquivos tocados:**: " + ($out -join ', ') }
                }
                if ($body -notmatch '\*\*Depende de:\*\*') { $iss += "bloco $k sem **Depende de:**" }
                if ($body -notmatch '\*\*Pronto do bloco:\*\*[^\n]*exit 0') { $iss += "bloco $k sem **Pronto do bloco:** com comando e exit 0" }
            }
            if ($iss.Count) { Add-Result 'blocos' 'falhou' ($iss -join '; ') } else { Add-Result 'blocos' 'ok' "$($blocks.Count) bloco(s) para $($files.Count) arquivos" }
        }
    } else { Add-Result 'blocos' 'n-a' "$(if ($files) { $files.Count } else { 0 }) arquivo(s) — até 8, passos direto" }

    # ---------- 17 · trecho literal ≤ 15 linhas, ou validado ----------
    $s4 = Get-Section $text '^##\s+4\.'
    if ($null -eq $s4) { Add-Result 'trecho' 'n-a' 'sem §4 (plano leve ou sem passos)' }
    else {
        $long = @()
        foreach ($st in [regex]::Matches($s4, '(?ms)^###\s+(Passo\s+[\w.]+)(.*?)(?=^###\s|\z)')) {
            $name = $st.Groups[1].Value; $body = $st.Groups[2].Value
            $validated = $body -match '\*\*Validado em:\*\*\s*\S'
            foreach ($fence in [regex]::Matches($body, '(?ms)^[ \t]*(```|~~~)[^\n]*\n(.*?)^[ \t]*\1')) {
                $n = @($fence.Groups[2].Value -split "`r?`n" | Where-Object { $_.Trim() }).Count
                if ($n -gt 15 -and -not $validated) { $long += "$name ($n linhas)" }
            }
        }
        if ($long.Count) { Add-Result 'trecho' 'falhou' ("trecho literal acima de 15 linhas sem **Validado em:** — " + ($long -join ', ') + " (regra 17: contrato, não código; o dev escreve o corpo)") }
        else { Add-Result 'trecho' 'ok' 'nenhum trecho literal acima de 15 linhas sem validação' }
    }

    # ---------- 18 · mutações da prova de falha ----------
    # v3.52.2 (note.md item 7): o mesmo leitor do verify.ps1 (Get-Mutations, lib.ps1) — antes o plano contava toda linha
    # "- M<k> ·" do arquivo e o verify parava o bloco na primeira linha em branco; uma mutação passava aqui e nunca rodava lá.
    $muts = @(Get-Mutations $text)
    $hasMutBlock = $text -match '(?m)^\*\*Muta[çc][õo]es:\*\*'
    $noProof = $text -match '(?m)sem prova:\s*\S'
    $stray = @([regex]::Matches($text, '(?m)^\s*-\s*(M\d+)\s*·') | ForEach-Object { $_.Groups[1].Value } | Where-Object { @($muts | ForEach-Object { $_.Id }) -notcontains $_ })
    if ($muts.Count) {
        $iss = @()
        if ($stray.Count) { $iss += "linha(s) $($stray -join ', ') fora do bloco **Mutações:** ou fora do formato — o verify.ps1 não as roda" }
        foreach ($m in $muts) {
            $t = ($m.Test -replace '\\', '/'); $f = ($m.File -replace '\\', '/')
            if ($files -and $files -notcontains $f) { $iss += "$($m.Id): $f fora de **Arquivos tocados:**" }
            # v3.57.6 (sprint 6 do garden, T-081): "teste `<arquivo>::<NomeDoTeste>`" — o campo é o caminho que o verify.ps1
            # casa com verify.focused e passa ao runner; com o nome grudado, a mensagem era só "fora de Arquivos tocados" e o
            # plano externo voltou duas vezes pelo mesmo motivo. Diz o motivo e segue com o caminho.
            $sel = [regex]::Match($t, '^(.+?)::(.+)$')
            if ($sel.Success) {
                $tp = $sel.Groups[1].Value.Trim()
                $inList = if ($files -and $files -contains $tp) { " ($tp está em **Arquivos tocados:**)" } else { '' }
                $iss += "$($m.Id): o campo teste traz o nome do teste (``$t``) — escreva só o caminho do arquivo, ``$tp``, sem ::$($sel.Groups[2].Value.Trim()); o nome do teste vai no texto da regra$inList"
                $t = $tp
            }
            if ($files -and $files -notcontains $t) { $iss += "$($m.Id): teste $t fora de **Arquivos tocados:**" }
            # v3.54: declarada pela regra — o dev escreve o trecho sobre o código real; aqui só a regra tem de dizer o que quebra.
            if ($null -eq $m.Find) { if ($m.Rule.Length -lt 12) { $iss += "$($m.Id): 'regra:' vazia ou curta demais — diga o que a mutação quebra (ex.: 'aceitar valor igual ao limite')" }; continue }
            if ($m.Find -eq $m.Replace) { $iss += "$($m.Id): trecho e mutante iguais" }
            if ($m.Find -eq '') { $iss += "$($m.Id): trecho vazio (crase dupla ou trecho com crase — escolha um trecho sem crase)" }
            # v3.51.4 (garden item 27): o arquivo de produção já existe → o trecho tem de aparecer no máximo uma vez nele (a
            # mutação troca a ÚNICA ocorrência; duplicado vira inconclusivo depois de ~10 min de construção). Arquivo novo
            # ou trecho que a Task vai escrever: confere-se depois da construção, com verify.ps1 -Mode mutation -Precheck.
            # v3.54 (mutação escrita pelo dev): trecho literal no plano só se ele JÁ existe no código, uma vez. O trecho que a
            # Task vai escrever o Arquiteto adivinhava (19 no maior plano do sprint 5 do garden) e, escrito de outro jeito pelo
            # dev, virava "inconclusivo" e 🔺 GAP ao Opus — esse se declara pela regra.
            $pf = Join-Path $Root $f
            $guess = "o trecho ainda não existe em $f — declare pela regra: '- $($m.Id) · teste ``$t`` · ``$f`` · regra: <o que a mutação quebra>' (o dev escreve o trecho sobre o código real)"
            if ($m.Find -ne '' -and (Test-Path -LiteralPath $pf -PathType Leaf)) {
                $src = Read-Text $pf; $hits = 0; $ix = $src.IndexOf($m.Find, [StringComparison]::Ordinal)
                while ($ix -ge 0) { $hits++; $ix = $src.IndexOf($m.Find, $ix + [Math]::Max(1, $m.Find.Length), [StringComparison]::Ordinal) }
                if ($hits -gt 1) { $iss += "$($m.Id): o trecho aparece $hits vezes em $f (a mutação precisa de uma ocorrência só — alongue o trecho)" }
                elseif ($hits -eq 0) { $iss += "$($m.Id): $guess" }
            } elseif ($m.Find -ne '') { $iss += "$($m.Id): $guess" }
        }
        $byRule = @($muts | Where-Object { $null -eq $_.Find }).Count
        if ($iss.Count) { Add-Result 'mutação' 'falhou' ($iss -join '; ') } else { Add-Result 'mutação' 'ok' ("$($muts.Count) mutação(ões) declaradas" + $(if ($byRule) { " ($byRule pela regra — o trecho é do dev)" } else { '' })) }
    } elseif ($noProof) { Add-Result 'mutação' 'ok' "sem mutação, com 'sem prova: <motivo>'" }
    elseif ($hasMutBlock) { Add-Result 'mutação' 'falhou' '**Mutações:** sem linha no formato "- M<k> · teste `…` · `<produção>` · regra: <o que quebra>" (ou, com trecho que já existe no código, "· `<trecho>` → `<mutante>`")' }
    else { Add-Result 'mutação' 'falhou' "nenhuma **Mutações:** nem 'sem prova: <motivo>' na §6 (regra 18)" }

    # ---------- R26 · ambiente medido (v3.51.4, garden item 16): a mesma regra do close.ps1, cobrada no plano ----------
    # Antes só o fechamento a conferia, e o primeiro close do sprint reprovava todos os planos de uma vez.
    if ($light) { Add-Result 'ambiente' 'n-a' 'trilha leve' }
    else {
        $iss = @()
        $s3 = Get-Section $text '^##\s+3\.'
        $p3 = $text.IndexOf("`n## 3."); $p4 = $text.IndexOf("`n## 4.")
        $rowsOk = $false
        if ($s3) { foreach ($t in (Get-Tables $s3)) { $iq = Find-Col $t 'Pré-requisito'; $io = Find-Col $t 'Saída real'; if ($iq -lt 0 -or $io -lt 0) { continue }; foreach ($row in $t.Rows) { if (-not ($row -join '' -match '<[^>]+>') -and -not [string]::IsNullOrWhiteSpace((Get-Cell $row $io))) { $rowsOk = $true } } } }
        if (-not $s3 -or ($p4 -ge 0 -and $p3 -gt $p4)) { $iss += '§3 (ambiente medido) ausente ou depois dos passos' }
        elseif (-not $rowsOk) { $iss += '§3 sem a tabela | Pré-requisito | … | Saída real | … | com uma linha medida (prosa não vale — o close.ps1 lê a tabela)' }
        $s9 = Get-Section $text '^##\s+9\.'
        if (-not $s9 -or $s9 -notmatch 'Pré-requisito ausente') { $iss += '§9 sem "Pré-requisito ausente"' }
        if ($iss.Count) { Add-Result 'ambiente' 'falhou' (($iss -join '; ') + ' (R26)') } else { Add-Result 'ambiente' 'ok' '§3 com pré-requisito medido; §9 com a parada por pré-requisito ausente' }
    }

    # ---------- 31 · testes herdados (v3.55.0, A4) ----------
    # Task que corrige outra (campo **Corrige:** T-<nnn> no cabeçalho) lista os testes da Task original cuja fixture ou premissa
    # depende do que se corrige, e o que muda em cada um — ou "- nenhum — <motivo>". No sprint 5 do garden, a T-072b mudou a
    # entrada de uma regra testada e o teste herdado só apareceu no fechamento, como GAP. Plano comum não é afetado.
    $corrige = [regex]::Match($text, '(?m)^\*\*Corrige:\*\*\s*(\S.*)$')
    if (-not $corrige.Success) { Add-Result 'herdados' 'n-a' 'a Task não corrige outra (sem **Corrige:** no cabeçalho)' }
    else {
        $hm = [regex]::Match($text, '(?ms)^###\s+Testes herdados[^\r\n]*\r?\n(.*?)(?=^#{1,3}\s|\z)')
        $hl = if ($hm.Success) { @($hm.Groups[1].Value -split "`r?`n" | Where-Object { $_ -match '^\s*-\s*\S' } | ForEach-Object { $_.Trim() }) } else { @() }
        if (-not $hm.Success) { Add-Result 'herdados' 'falhou' "o plano corrige $($corrige.Groups[1].Value.Trim()) e não tem '### Testes herdados' na §6 — liste cada teste da Task original cuja fixture ou premissa depende do que se corrige e o que muda nele, ou '- nenhum — <motivo>' (regra 31)" }
        elseif (-not $hl.Count) { Add-Result 'herdados' 'falhou' "'### Testes herdados' sem linha — '- `<teste>` · <o que muda>' ou '- nenhum — <motivo>' (regra 31)" }
        elseif (@($hl | Where-Object { $_ -match '^-\s*nenhum\b' -and $_ -notmatch '^-\s*nenhum\s*[—–-]\s*\S' }).Count) { Add-Result 'herdados' 'falhou' "'- nenhum' sem motivo — escreva '- nenhum — <por que nenhum teste da Task original depende do que se corrige>' (regra 31)" }
        else { Add-Result 'herdados' 'ok' "$($hl.Count) linha(s) em ### Testes herdados ($($corrige.Groups[1].Value.Trim()))" }
    }

    # ---------- 32 · comandos da Task (v3.55.0, F1) ----------
    # Comando legítimo do projeto (docker compose run, node, aapt) só era descoberto quando a G14 o negava no meio do run: cada
    # um virava parada e formulário (≈ 25 para 4 Histórias no sprint 5 do garden). O plano declara os comandos da Task; o que
    # falta em runCommands o run.ps1 pede UMA vez ao stakeholder antes da construção (F2). Instalação, rede, push e destrutivo
    # não entram no run: reprovam aqui (bloqueio da Task, degrau 1).
    $cg = Get-PlanCommandGaps $Root $text
    # v3.79.0 (Contrato 3): a decisão que o dev segue passa pela mesma leitura — "git checkout --" numa D-<k> parava a Task na G14.
    $dg = @(Get-DecisionCommandGaps $Root $path $text)
    if ($dg.Count) { Add-Result 'comandos' 'falhou' ("decisão manda comando que o run nunca libera (G14): " + ($dg -join '; ') + " — instalação, rede, push e destrutivo não entram no run; o trabalho alheio nunca se descarta: o commit da Task leva só a área dela (run.ps1) e a sobra vai ao SM. Reescreva a decisão sem o comando") }
    elseif (-not $cg.Has) { Add-Result 'comandos' 'falhou' "plano sem '### Comandos da Task' (regra 32) — liste os comandos de build, teste, lint ou leitura que a construção e a verificação vão rodar além da lista base da G14 (hooks/common.ps1), ou '- nenhum além da lista base'" }
    elseif ($cg.Forbidden.Count) { Add-Result 'comandos' 'falhou' ("comando que o run nunca libera (G14): " + ($cg.Forbidden -join '; ') + " — instalação, rede, push e destrutivo não entram no run: a Task vai a bloqueio (degrau 1); tire do plano ou divida a Task") }
    elseif ($cg.Missing.Count) { Add-Result 'comandos' 'ok' ("faltam em guards.json → runCommands: " + ($cg.Missing -join '; ') + " — o run.ps1 pede a liberação ao stakeholder uma vez, antes da construção (F2)") }
    else { Add-Result 'comandos' 'ok' $(if ($cg.None) { 'nenhum além da lista base' } else { 'todos os comandos da Task já estão na lista base ou em runCommands' }) }

    # ---------- 15 · movimento por ferramenta (v3.79.0, D2) ----------
    # A Task que move uma pasta por ferramenta (script, refatoração da IDE) declara "**Movimento:** `<origem>/` → `<destino>/`"
    # no cabeçalho: a G9, o commit e o R4 tratam as duas pastas como área dela. No garden (S9, T-146) o movimento de dezenas de
    # telas ficou fora do commit da Task — o plano listava 3 arquivos — e o código foi parar no commit de outras.
    $mvL = @([regex]::Matches($text, '(?m)^\*\*Movimento:\*\*(.*)$'))
    if (-not $mvL.Count) { Add-Result 'movimento' 'n-a' 'sem **Movimento:** (a Task não move pasta por ferramenta)' }
    else {
        $mvBad = @(); $mvOk = @()
        foreach ($ml in $mvL) {
            $ps = @([regex]::Matches($ml.Groups[1].Value, '`([^`]+)`') | ForEach-Object { $_.Groups[1].Value.Trim() })
            if ($ps.Count -ne 2 -or $ml.Groups[1].Value -notmatch '→|->') { $mvBad += $ml.Value.Trim(); continue }
            if (@($ps | Where-Object { $_ -match '[*?<>]' -or $_ -match '^\.team-project(/|$)' -or $_.Trim('/', '.') -eq '' }).Count) { $mvBad += $ml.Value.Trim(); continue }
            $mvOk += "$($ps[0]) → $($ps[1])"
        }
        if ($mvBad.Count) { Add-Result 'movimento' 'falhou' ("linha **Movimento:** fora do formato: " + ($mvBad -join ' · ') + " — uma linha por movimento, '**Movimento:** ``<pasta de origem>/`` → ``<pasta de destino>/``', pastas do produto sem curinga (regra 15)") }
        else { Add-Result 'movimento' 'ok' (($mvOk -join '; ') + ' — as duas pastas são área da Task (G9, commit, R4)') }
    }

    # ---------- 42 · a dependência da §3 está na fila (v3.80.0, ajuste 1; D1) ----------
    # O pré-requisito que outra Task cria ("ausente hoje — nasce na T-155") entra em **Depende de:** do quadro: é a coluna que
    # o run.ps1 next respeita. No garden (S9, T-162) só o plano dizia, e o dev começou antes da T-155 e parou no passo 0.
    $pq = @(Get-PlanPrereqGaps $Root $path $text)
    if (-not (Get-PlanPrereqTasks $text).Count) { Add-Result 'dependência' 'n-a' 'a §3 não cita Task como origem de pré-requisito' }
    elseif ($pq.Count) { Add-Result 'dependência' 'falhou' ("a §3 diz que o pré-requisito vem de $(($pq | ForEach-Object { $_.Id }) -join ', '), aberta(s) no quadro e fora de **Depende de:** da Task (nem pela cadeia) — o run.ps1 next grava o quadro antes do executor, v3.81.0 (coluna Depende de: $(@($pq | ForEach-Object { $_.Missing }) -join ', ')); a Task que não espera escreve 'não: <o contorno>' em Atende ao plano? (regra 42)") }
    else { Add-Result 'dependência' 'ok' "as Tasks que a §3 cita estão fechadas ou em **Depende de:** (direta ou pela cadeia)" }

    # ---------- 43 · as exceções da régua que o plano prevê (v3.80.0, ajuste 2; D2) ----------
    # A aresta ou o ciclo antigo que a Task leva de um arquivo a outro, já coberto por um DT do PO, se declara no plano e o
    # run.ps1 start a grava antes do dev. No garden (S9) a decisão mandava "a sessão ou o SM rodar o -Debt" e ninguém rodava.
    $rx = Get-PlanRulerExceptions $Root $path $text
    if (-not @($rx.Items).Count -and -not @($rx.Issues).Count) { Add-Result 'exceções' 'n-a' "sem '- exceção:' (o plano não prevê exceção da régua)" }
    elseif (@($rx.Issues).Count) { Add-Result 'exceções' 'falhou' ((@($rx.Issues) -join '; ') + ' (regra 43)') }
    else { Add-Result 'exceções' 'ok' "$(@($rx.Items).Count) exceção(ões) prevista(s) — $((@($rx.Items) | ForEach-Object { "$($_.Dt) $($_.Rule) ($($_.Decision))" }) -join ', '); o run.ps1 start as grava antes do dev" }

    # ---------- 36 · reuse and patterns (v3.66.0, item K; standards/implementation-principles.md §4.6 e §4.7) ----------
    # O plano pleno diz, antes da construção, o que reaproveita, o que estende, o que é novo (e por quê) e qual padrão usa (e
    # para qual problema). No sprint 7 do projeto piloto, a "lua do semeio igual à do Geral" não tinha onde dizer se reaproveitava
    # o componente do Geral. A V9 mede a duplicação depois; esta linha decide antes. Plano de sprint com o ③ aprovado antes da
    # v3.66.0 (2026-11-24) não ganha regra nova no meio: n-a.
    $r36Since = '2026-11-24'
    $r36Sprint = [regex]::Match(($path -replace '\\', '/'), 'sprints/(\d+)/plan/')
    $r36Old = $false
    if ($r36Sprint.Success) {
        $sbp = Join-Path $Root ".team-project/sprints/$($r36Sprint.Groups[1].Value)/sprint-backlog.md"
        if (Test-Path -LiteralPath $sbp) { $am = [regex]::Match((Read-Text $sbp), '(?m)^\|\s*\*\*Aprovado em\*\*\s*\|\s*(\d{4}-\d{2}-\d{2})'); if ($am.Success -and $am.Groups[1].Value -lt $r36Since) { $r36Old = $true } }
    }
    if ($light) { Add-Result 'reuso' 'n-a' 'trilha leve (regra 36 vale para o plano pleno)' }
    elseif ($r36Old) { Add-Result 'reuso' 'n-a' "sprint com o ③ aprovado antes da v3.66.0 ($r36Since): a §2a vale a partir do próximo sprint" }
    else {
        $s2a = [regex]::Match($text, '(?ms)^##\s+2a\.[^\r\n]*\r?\n(.*?)(?=^##\s|\z)')
        if (-not $s2a.Success) { Add-Result 'reuso' 'falhou' "plano pleno sem '## 2a. Reuse and patterns' (regra 36; standards/implementation-principles.md §4.6 e §4.7) — uma linha por peça nova: '- reuses: ``<arquivo>`` — <o que reaproveita>' · '- extends: ``<arquivo>`` — <o que muda>' · '- new: ``<arquivo>`` — <por que nada existente serve>'; por padrão usado: '- pattern: <Name> — <problem> — <simpler alternative rejected>'; sem peça nova: '- none: <motivo>'" }
        else {
            $rl = @(($s2a.Groups[1].Value -split "`r?`n") | ForEach-Object { $_.Trim() } | Where-Object { $_ -match '^-\s*(reuses|extends|new|pattern|none)\s*:' })
            $iss = @()
            if (-not $rl.Count) { $iss += "a §2a sem nenhuma linha reuses: · extends: · new: · pattern: · none:" }
            foreach ($ln in $rl) {
                $kind = ([regex]::Match($ln, '^-\s*(\w+)\s*:')).Groups[1].Value.ToLowerInvariant()
                $body = ($ln -replace '^-\s*\w+\s*:\s*', '').Trim()
                switch ($kind) {
                    { $_ -in 'reuses', 'extends' } { if ($body -notmatch '`[^`]+`') { $iss += "'${kind}:' sem o arquivo entre crases ($ln)" } }
                    'new' { if ($body -notmatch '`[^`]+`\s*[—–-]\s*\S.{9,}') { $iss += "'new:' sem o motivo de nada existente servir — '- new: ``<arquivo>`` — <por quê>' ($ln)" } }
                    'pattern' { if ($body -notmatch '^[^—–]+?\s*[—–]\s*[^—–]{3,}?\s*[—–]\s*\S.{2,}$') { $iss += "'pattern:' sem o problema e a alternativa descartada — '- pattern: <Name> — <problem> — <simpler alternative rejected>' ($ln)" } }
                    'none' { if ($body.Length -lt 10) { $iss += "'none:' sem o motivo ($ln)" } }
                }
            }
            if ($iss.Count) { Add-Result 'reuso' 'falhou' (($iss -join '; ') + ' (regra 36)') }
            else {
                $cnt = @{}; foreach ($ln in $rl) { $k = ([regex]::Match($ln, '^-\s*(\w+)')).Groups[1].Value.ToLowerInvariant(); $cnt[$k] = 1 + [int]$cnt[$k] }
                Add-Result 'reuso' 'ok' ((@('reuses', 'extends', 'new', 'pattern', 'none') | Where-Object { $cnt.ContainsKey($_) } | ForEach-Object { "$($cnt[$_]) $_" }) -join ' · ')
            }
        }
    }

    # ---------- 38 · a régua no plano (v3.69.1; standards/implementation-principles.md §2.4, §4.4, §4.8, §4.9) ----------
    # O plano decide antes da construção o que fazer com o arquivo acima do limite (dividir aqui, depender da Task que divide,
    # ou o DT que o cobre), põe o arquivo novo na pasta do seu módulo, diz a responsabilidade de cada peça nova e por que a
    # peça de nome parecido não serve. Os passos declaram o anel e o standard (regras 8 e 10, antes só no texto do modelo).
    $r38Sm = [regex]::Match(($path -replace '\\', '/'), 'sprints/(\d+)/plan/')
    $r38Old = $r38Sm.Success -and (Test-QmSprintBefore $Root $r38Sm.Groups[1].Value)
    $qctx = Get-QmContext $Root
    $s2aTxt = ([regex]::Match($text, '(?ms)^##\s+2a\.[^\r\n]*\r?\n(.*?)(?=^##\s|\z)')).Groups[1].Value
    $s2aLines = @(($s2aTxt -split "`r?`n") | ForEach-Object { $_.Trim() } | Where-Object { $_ -match '^-\s*[\w-]+\s*:' })
    $newOf = { param($ln) ConvertTo-QmPath ([regex]::Match($ln, '`([^`]+)`')).Groups[1].Value }
    # v3.74.0 (R2, garden S9 T-141: o plano leve fez um arquivo de 328 linhas crescer e a régua só reprovou no verify): a 38a
    # e a 38c valem também na trilha leve, que não tem §2a — lá as linhas '- split:', '- split-by:', '- debt:' e '- headroom:'
    # vêm em qualquer parte do plano. A 38b, a responsabilidade e os passos continuam só no plano pleno.
    if ($light) { $s2aLines = @(($text -split "`r?`n") | ForEach-Object { $_.Trim() } | Where-Object { $_ -match '^-\s*(split|split-by|debt|headroom)\s*:' }) }
    if ($r38Old) { foreach ($rn in 'régua', 'responsabilidade', 'passos') { Add-Result $rn 'n-a' "sprint com o ③ aprovado antes da v3.69.1 ($script:QmPhasesSince): vale a partir do próximo sprint" } }
    else {
        # 38a · arquivo acima do limite
        $myId = ([regex]::Match((Split-Path $path -Leaf), '^' + $script:TaskIdRe)).Value
        $prodF = @(@($files) | Where-Object { $_ -and $_ -notmatch $testRe -and (Test-QmProdCode $Root $_) })
        $factsF = @($prodF | ForEach-Object { Get-QmFileFacts $Root $qctx $_ })
        $overF = @($factsF | Where-Object { $_.Exists -and $_.Over })
        $nearF = @($factsF | Where-Object { $_.Near })
        $iss = @(); $okL = @()
        $me38 = $null
        if ($r38Sm.Success -and $myId) { $sb38 = Join-Path $Root ".team-project/sprints/$($r38Sm.Groups[1].Value)"; if (Test-Path -LiteralPath (Join-Path $sb38 'sprint-backlog.md')) { try { $me38 = @(Get-SprintTasks $sb38 | Where-Object { $_.Id -eq $myId }) | Select-Object -First 1 } catch { } } }
        $pbp = Join-Path $Root '.team-project/product-owner/product-backlog.md'; $pbTxt = if (Test-Path -LiteralPath $pbp) { Read-Text $pbp } else { '' }
        $excAll = @(QmArr (Get-QmProp $qctx.Base 'exceptions'))
        foreach ($f in $overF) {
            $esc = [regex]::Escape($f.Path)
            $sp = @($s2aLines | Where-Object { $_ -match ('^-\s*split\s*:\s*`' + $esc + '`') })
            $sb = @($s2aLines | Where-Object { $_ -match ('^-\s*split-by\s*:\s*`' + $esc + '`') })
            $db = @($s2aLines | Where-Object { $_ -match ('^-\s*debt\s*:\s*`' + $esc + '`') })
            $what = "$($f.Path) tem $($f.Loc) linhas (limite $($f.Limit)$(if ($f.Cap) { ", régua $($f.Cap)" }))"
            if ($sp.Count) {
                $news = @([regex]::Matches(($sp[0] -replace ('^-\s*split\s*:\s*`' + $esc + '`'), ''), '`([^`]+)`') | ForEach-Object { ConvertTo-QmPath $_.Groups[1].Value })
                $notIn = @($news | Where-Object { @($files) -notcontains $_ })
                if (-not $news.Count) { $iss += "${what}: 'split:' sem o arquivo novo — '- split: ``$($f.Path)`` → ``<novo>`` — <o que sai>'" }
                elseif ($notIn.Count) { $iss += "${what}: 'split:' cita $($notIn -join ', ') fora de **Arquivos tocados:**" }
                else { $okL += "$($f.Path) dividido nesta Task ($($news -join ', '))" }
            } elseif ($sb.Count) {
                $tid = ([regex]::Match(($sb[0] -replace '^-\s*split-by\s*:\s*`[^`]+`', ''), $script:TaskIdRe)).Value
                if (-not $tid) { $iss += "${what}: 'split-by:' sem a Task de divisão — '- split-by: ``$($f.Path)`` — T-<nnn>'" }
                elseif ($me38 -and @($me38.Deps) -notcontains $tid) { $iss += "${what}: 'split-by:' cita $tid, que não está em **Depende de:** da $myId no quadro — a Task de divisão vem antes (dentro da História, a sessão acerta o quadro; fora dela, o Arquiteto pede ao PO o DT, regra 9)" }
                else { $okL += "$($f.Path) dividido pela $tid (Depende de)" }
            } elseif ($db.Count) {
                $dt = ([regex]::Match($db[0], 'DT-\d+')).Value
                $inBase = $dt -and @($excAll | Where-Object { [string]$_.dt -eq $dt -and [string]$_.path -eq $f.Path }).Count
                $inPb = $dt -and $pbTxt -and @(($pbTxt -split "`r?`n") | Where-Object { $_.Contains($dt) -and $_.Contains($f.Path) }).Count
                if (-not $dt) { $iss += "${what}: 'debt:' sem o DT — '- debt: ``$($f.Path)`` — DT-<nnn>'" }
                elseif (-not ($inBase -or $inPb)) { $iss += "${what}: 'debt:' cita $dt, que não cobre o arquivo (nem exceção da régua nem linha do Product Backlog com o DT e o caminho) — o PO lança o DT antes" }
                else { $okL += "$($f.Path) coberto pelo $dt" }
            } else { $iss += "${what}: o plano não diz o que fazer — na §2a, '- split: ``$($f.Path)`` → ``<novo>`` — <o que sai>' (passo de divisão nesta Task), '- split-by: ``$($f.Path)`` — T-<nnn>' (Task de divisão em **Depende de:**; fora da História, o Arquiteto a pede ao PO como DT) ou '- debt: ``$($f.Path)`` — DT-<nnn>' (o débito que já o cobre)" }
        }
        # 38c (v3.74.0, R3 e R4; garden S9 T-124: 253 → 308 linhas, e o plano só sabia mandar ao 🔺 GAP) · arquivo perto do
        # limite (≥ quality.headroomPct, padrão 80 %) traz a previsão e a saída que o dev executa se passar, sem GAP:
        # '- headroom: `<arquivo>` — +<n> previstas; se passar: split: → `<novo>`' ou '…; se passar: debt: DT-<nnn>'. A previsão
        # é julgamento do Arquiteto (o script não a confere); '+0 previstas' dispensa a saída.
        foreach ($f in $nearF) {
            $esc = [regex]::Escape($f.Path)
            $hr = @($s2aLines | Where-Object { $_ -match ('^-\s*headroom\s*:\s*`' + $esc + '`') })
            $what = "$($f.Path) tem $($f.Loc) linhas (limite $($f.Limit), folga $($f.Headroom), perto a partir de $($f.HeadroomPct) %)"
            $fmt = "'- headroom: ``$($f.Path)`` — +<n> previstas; se passar: split: → ``<novo>``' ou '…; se passar: debt: DT-<nnn>'"
            if (-not $hr.Count) { $iss += "${what}: o plano não diz quanto ele cresce nem o que fazer se passar — $fmt (regra 38c)"; continue }
            $hl = $hr[0]
            $pm = [regex]::Match($hl, '\+\s*(\d+)\s*previstas?')
            if (-not $pm.Success) { $iss += "${what}: 'headroom:' sem a previsão '+<n> previstas' — $fmt (regra 38c)"; continue }
            $sm = [regex]::Match($hl, '(?i)se\s+passar\s*:\s*(.*)$')
            if (-not $sm.Success) {
                if ([int]$pm.Groups[1].Value -eq 0) { $okL += "$($f.Path) não cresce (+0)"; continue }
                $iss += "${what}: 'headroom:' sem 'se passar:' — $fmt (regra 38c)"; continue
            }
            $out = $sm.Groups[1].Value
            if ($out -match '(?i)^\s*split\s*:') {
                $news = @([regex]::Matches($out, '`([^`]+)`') | ForEach-Object { ConvertTo-QmPath $_.Groups[1].Value } | Where-Object { $_ -ne $f.Path })
                $notIn = @($news | Where-Object { @($files) -notcontains $_ })
                if (-not $news.Count) { $iss += "${what}: 'se passar: split:' sem o arquivo novo — $fmt (regra 38c)" }
                elseif ($notIn.Count) { $iss += "${what}: 'se passar: split:' cita $($notIn -join ', ') fora de **Arquivos tocados:** (regra 38c)" }
                else { $okL += "$($f.Path) +$($pm.Groups[1].Value) previstas, se passar divide em $($news -join ', ')" }
            } elseif ($out -match '(?i)^\s*debt\s*:\s*(DT-\d+)') { $okL += "$($f.Path) +$($pm.Groups[1].Value) previstas, se passar $($Matches[1])" }
            else { $iss += "${what}: a saída de 'se passar:' não é 'split: → ``<novo>``' nem 'debt: DT-<nnn>' — $fmt (regra 38c)" }
        }
        # 38b · arquivo novo de código na pasta do seu módulo (§Módulos do 03, sem o Mapa provisório — decisão 10). Só no pleno.
        $defMap = @($qctx.Map | Where-Object { -not $_.provisional })
        $newCode = @()
        if (-not $light) { $newCode = @($s2aLines | Where-Object { $_ -match '^-\s*new\s*:' } | ForEach-Object { & $newOf $_ } | Where-Object { $_ -and (Test-QmProdCode $Root $_) -and -not (Test-Path -LiteralPath (Join-Path $Root $_) -PathType Leaf) }) }
        if ($defMap.Count) {
            foreach ($nc in $newCode) { if (-not (Get-QmModuleOf $nc $defMap)) { $iss += "new: $nc fora da pasta de todo módulo do $($qctx.Doc) §Módulos — o arquivo novo nasce na pasta do seu módulo (§2.4; pastas: $((@($defMap | ForEach-Object { $_.path } | Select-Object -Unique | Select-Object -First 8)) -join ', '))" } }
        }
        $lightTag = if ($light) { ' (trilha leve: as linhas da régua em qualquer parte do plano)' } else { '' }
        if ($iss.Count) { Add-Result 'régua' 'falhou' (($iss -join '; ') + ' (regra 38)' + $lightTag) }
        else { Add-Result 'régua' 'ok' ("$($prodF.Count) arquivo(s) de produção, $($overF.Count) acima de $($qctx.Limits.fileLoc) linhas, $($nearF.Count) perto" + $(if ($okL.Count) { ': ' + ($okL -join '; ') } else { '' }) + $(if ($defMap.Count -and $newCode.Count) { "; $($newCode.Count) arquivo(s) novo(s) na pasta do módulo" } elseif (-not $defMap.Count -and $newCode.Count) { '; sem §Módulos no 03: a pasta não se confere aqui (Q26 no portão)' } else { '' }) + $lightTag) }

        if ($light) { foreach ($rn in 'responsabilidade', 'passos') { Add-Result $rn 'n-a' 'trilha leve (vale para o plano pleno)' } }
        else {
        # 36+ · responsabilidade de cada new: de código e o inventário (§4.8; peça parecida pede o porquê)
        $iss = @(); $nResp = 0; $nSim = 0
        $inv = $null
        foreach ($ln in @($s2aLines | Where-Object { $_ -match '^-\s*new\s*:' })) {
            $np = & $newOf $ln
            if (-not $np -or -not (Test-QmProdCode $Root $np)) { continue }
            $rm = [regex]::Match($ln, '·\s*responsabilidade\s*:\s*(\S.{9,})$')
            if (-not $rm.Success) { $iss += "'new: ``$np``' sem '· responsabilidade: <o que só esta peça faz, em uma frase>' (§4.8)" } else { $nResp++ }
            if ($null -eq $inv) { $inv = @(Get-QmInventory $Root $qctx) }
            $sim0 = @(Find-QmSimilarPieces $np $inv)
            $cited = @($sim0 | Where-Object { $bare = ([string]$_.Name) -replace '\.[^.]+$', ''; $ln.Contains([string]$_.Path) -or $ln -match ('\b' + [regex]::Escape($bare) + '\b') } | ForEach-Object { [string]$_.Path })
            $sim = @($sim0 | Where-Object { $cited -notcontains [string]$_.Path })
            if ($sim.Count) { $iss += "'new: ``$np``' tem nome parecido com $((@($sim | ForEach-Object { "$($_.Name) ($($_.Path))" })) -join ', ') — reaproveite ('reuses:'/'extends:') ou diga na linha por que a existente não serve, citando-a" } else { $nSim++ }
        }
        if ($iss.Count) { Add-Result 'responsabilidade' 'falhou' (($iss -join '; ') + ' (regra 36)') }
        elseif (-not $nResp) { Add-Result 'responsabilidade' 'n-a' 'nenhum new: de código de produção na §2a' }
        else { Add-Result 'responsabilidade' 'ok' "$nResp new: com responsabilidade; nenhum com nome parecido a uma peça do código sem o porquê" }

        # 8 e 10 · todo passo com o anel e o standard
        $s4b = Get-Section $text '^##\s+4\.'
        if ($null -eq $s4b) { Add-Result 'passos' 'n-a' 'sem §4 (passos)' }
        else {
            $iss = @(); $nst = 0
            foreach ($st in [regex]::Matches($s4b, '(?ms)^#{3,4}\s+(Passo\s+[\w.]+)(.*?)(?=^#{2,4}\s|\z)')) {
                $nst++; $nm = $st.Groups[1].Value; $body = $st.Groups[2].Value
                if ($body -notmatch '\*\*Anel:\*\*\s*(dom[íi]nio|aplica[çc][ãa]o|adaptador(?:/infraestrutura)?|infraestrutura|borda)\b') { $iss += "$nm sem **Anel:** domínio | aplicação | adaptador/infraestrutura | borda (regra 8)" }
                $sa = [regex]::Match($body, '\*\*Standard aplic[áa]vel:\*\*\s*([^\r\n]*)')
                # v3.72.0: o standard de API se cita pelo identificador (API-<n>), como o README dos standards manda
                if (-not $sa.Success -or ($sa.Groups[1].Value -notmatch '§\s*\d' -and $sa.Groups[1].Value -notmatch '\bAPI-\d+\b' -and $sa.Groups[1].Value -notmatch '(?i)^\s*`?n/a\b')) { $iss += "$nm sem **Standard aplicável:** ``standards/<arquivo>.md`` §<n> (ou API-<n>) — <obrigação> (ou n/a) (regra 10)" }
            }
            if ($iss.Count) { Add-Result 'passos' 'falhou' ($iss -join '; ') }
            elseif (-not $nst) { Add-Result 'passos' 'n-a' 'a §4 sem ### Passo' }
            else { Add-Result 'passos' 'ok' "$nst passo(s) com **Anel:** e **Standard aplicável:**" }
        }
        }
    }

    # ---------- 37 · mudança estrutural da evolução passa pelo ② (v3.67.0; R15, technical-delta.md) ----------
    # A Task de uma História com Origem A-<nnn> que prevê migration (o mesmo critério da trilha leve) ou toca um caminho de
    # guards.json → structural.paths (contratos, schema: configuração do projeto) precisa do Delta técnico da A-<nnn> com a
    # linha 'aprovado' da História na tabela "Portão ②". É o caso em que a varredura do prepare disse "não é estrutural" e o
    # plano mostra o contrário: volta ao Arquiteto (o delta) e ao stakeholder (o ②), antes do dev.
    $r37 = 'n-a'; $r37Why = 'plano fora de sprints/<n>/plan/ (sem História)'
    $r37Sprint = [regex]::Match(($path -replace '\\', '/'), '(.*)/sprints/(\d+)/plan/([A-Z]+-[\w-]+?)-[^/]*\.md$')
    if (-not $r37Sprint.Success) { $r37Sprint = [regex]::Match(($path -replace '\\', '/'), '(.*)/sprints/(\d+)/plan/((?:Q-S\d+[a-z]?|[A-Z]+-\d+[a-z]?))\.md$') }
    if ($r37Sprint.Success) {
        $r37S = Join-Path $Root ".team-project/sprints/$($r37Sprint.Groups[2].Value)"
        $r37Id = ([regex]::Match($r37Sprint.Groups[3].Value, '^(?:Q-S\d+[a-z]?|[A-Z]+-\d+[a-z]?)')).Value
        $r37T = if (Test-Path -LiteralPath (Join-Path $r37S 'sprint-backlog.md')) { @(Get-SprintTasks $r37S | Where-Object { $_.Id -eq $r37Id }) | Select-Object -First 1 } else { $null }
        $r37An = if ($r37T) { Get-StoryAnalysis $Root $r37S $r37T.Story } else { $null }
        if (-not $r37An) { $r37Why = 'a História não tem Origem A-<nnn> (não é evolução pelo /po analyze)' }
        else {
            $sPaths = @()
            $gjp = Join-Path $Root '.team-project/guards.json'
            if (Test-Path -LiteralPath $gjp) { try { $gj = Read-Text $gjp | ConvertFrom-Json; if ($gj.PSObject.Properties['structural'] -and $gj.structural.PSObject.Properties['paths']) { $sPaths = @($gj.structural.paths | ForEach-Object { [string]$_ }) } } catch { } }
            $hits = @($files | Where-Object { $_ -match '(?i)migrat' -or ($sPaths.Count -and (Test-GlobMatch $_ $sPaths)) })
            if (-not $hits.Count) { $r37 = 'ok'; $r37Why = "$($r37T.Story) ($($r37An.Id)): sem migration nem caminho de structural.paths na lista" }
            else {
                $dec = Get-DeltaGateDecision $r37An.Delta $r37T.Story
                if ($dec -eq 'aprovado') { $r37 = 'ok'; $r37Why = "$($r37T.Story): mudança estrutural ($($hits -join ', ')) com o ② aprovado no Delta técnico $($r37An.Id)" }
                else {
                    $r37 = 'falhou'
                    $r37Why = "mudança estrutural sem ② — $($hits -join ', ') na lista, e $(if (-not $r37An.Delta) { "não há Delta técnico .team-project/architect/deltas/$($r37An.Id).md" } elseif ($dec) { "o Portão ② da $($r37T.Story) no delta está '$dec'" } else { "o Delta técnico $($r37An.Id) não tem a linha 'aprovado' da $($r37T.Story) no Portão ②" }): o Arquiteto escreve ou estende o delta (roles/architect/templates/technical-delta.md) e o stakeholder o aprova no ② antes do dev (regra 37)"
                }
            }
        }
    }
    Add-Result 'estrutural' $r37 $r37Why

    # ---------- 39 · Task que toca a borda HTTP declara o contrato (v3.72.0; standards/implementation-api-design.md) ----------
    # O passo de **Anel:** borda (obrigatório desde a v3.69.1, regras 8 e 10) pede o bloco **Contrato HTTP** da §5, com as
    # API-<n> que governam cada operação, ou "**Contrato HTTP:** n/a — <motivo>" quando a borda não é HTTP (tela, componente).
    # Os números válidos saem do próprio standard (### API-<n>), sem lista fixa aqui.
    $r39S4 = Get-Section $text '^##\s+4\.'
    $r39Steps = @(if ($null -ne $r39S4) { [regex]::Matches($r39S4, '(?ms)^#{3,4}\s+(Passo\s+[\w.]+)(.*?)(?=^#{2,4}\s|\z)') | Where-Object { $_.Groups[2].Value -match '\*\*Anel:\*\*\s*borda\b' } | ForEach-Object { $_.Groups[1].Value } })
    $r39Std = Join-Path $PSScriptRoot '..\..\standards\implementation-api-design.md'
    $r39Valid = @(if (Test-Path -LiteralPath $r39Std) { [regex]::Matches((Read-Text $r39Std), '(?m)^###\s+API-(\d+)\b') | ForEach-Object { [int]$_.Groups[1].Value } })
    $r39Unknown = @(if ($r39Valid.Count) { [regex]::Matches($text, '\bAPI-(\d+)\b') | Where-Object { $r39Valid -notcontains [int]$_.Groups[1].Value } | ForEach-Object { $_.Value } | Select-Object -Unique })
    $r39C = [regex]::Match($text, '(?m)^[ \t]*(?:[-*][ \t]*)?\*\*Contrato HTTP(?::\*\*|\*\*:?)(.*)$')
    $r39Sm = [regex]::Match(($path -replace '\\', '/'), 'sprints/(\d+)/plan/')
    if ($r39Sm.Success -and (Test-QmSprintBefore $Root $r39Sm.Groups[1].Value '2026-12-11')) { Add-Result 'http' 'n-a' 'sprint com o ③ aprovado antes da v3.72.0 (2026-12-11): vale a partir do próximo sprint' }
    elseif (-not $r39Steps.Count) { Add-Result 'http' 'n-a' 'nenhum passo com **Anel:** borda' }
    elseif (-not $r39C.Success) { Add-Result 'http' 'falhou' "$($r39Steps -join ', ') com **Anel:** borda e o plano sem o bloco **Contrato HTTP** na §5 — uma linha por operação criada ou mudada (rota, verbo, sucesso, erros, cache · idempotência, as API-<n> de standards/implementation-api-design.md), ou **Contrato HTTP:** n/a — <motivo> quando a borda não é HTTP (regra 39)" }
    elseif ($r39C.Groups[1].Value -match '(?i)^[\s*()]*n/?a\b') {
        if ($r39C.Groups[1].Value -match '(?i)n/?a\s*[—–-]\s*\S') { Add-Result 'http' 'ok' "n/a: $((($r39C.Groups[1].Value -replace '^[\s*:]+', '').Trim()))" }
        else { Add-Result 'http' 'falhou' '**Contrato HTTP:** n/a sem o motivo — escreva n/a — <por que a borda desta Task não é HTTP> (regra 39)' }
    }
    else {
        $r39Rest = $text.Substring($r39C.Index); $r39End = [regex]::Match($r39Rest.Substring($r39C.Length), '(?m)^(?:##\s|-\s+\*\*)'); $r39Blk = if ($r39End.Success) { $r39Rest.Substring(0, $r39C.Length + $r39End.Index) } else { $r39Rest }
        if ($r39Blk -notmatch '\bAPI-\d+\b') { Add-Result 'http' 'falhou' 'o bloco **Contrato HTTP** não cita nenhuma API-<n> — cada operação diz as regras de standards/implementation-api-design.md que a governam (regra 39)' }
        elseif ($r39Unknown.Count) { Add-Result 'http' 'falhou' "$($r39Unknown -join ', ') não existe em standards/implementation-api-design.md (API-$(($r39Valid | Measure-Object -Minimum).Minimum) a API-$(($r39Valid | Measure-Object -Maximum).Maximum)) (regra 39)" }
        else { Add-Result 'http' 'ok' "Contrato HTTP com $(@([regex]::Matches($r39Blk, '\bAPI-\d+\b') | ForEach-Object { $_.Value } | Select-Object -Unique).Count) regra(s) API-<n> citada(s); $($r39Steps.Count) passo(s) na borda" }
    }

    # ---------- 40 · plano gerado sem marca pendente (v3.75.0; Entrega B do plano da régua e da divisão) ----------
    # O plano filho que o run.ps1 next grava a partir do plano pai (New-ChildPlan) traz <<ajustar onde o Arquiteto tira o que
    # é da outra Task; plano com a marca ainda é rascunho. A mesma regra vale para outra marca de preenchimento (<<preencher).
    $r40 = @(); $ln40 = 0
    foreach ($l40 in ($text -split "`r?`n")) { $ln40++; if ($l40 -match '<<(ajustar|preencher)\b') { $r40 += "l. $ln40" } }
    if ($r40.Count) { Add-Result 'marcas' 'falhou' "$($r40.Count) marca(s) <<ajustar/<<preencher pendente(s) ($((@($r40 | Select-Object -First 8)) -join ', ')$(if ($r40.Count -gt 8) { ' …' })) — ajuste o trecho e apague a marca (regra 40)" }
    else { Add-Result 'marcas' 'ok' 'nenhuma marca pendente' }

    # ---------- 22 · plano enxuto (v3.51; sem corte por tamanho desde a v3.53.2) ----------
    # v3.53.2 (plugin-report prévio do sprint 5 do garden, decisão do stakeholder): o teto de 20 KB fazia o Arquiteto escrever
    # e depois cortar em dezenas de edições, cada uma relendo a conversa toda — metade do custo do plano da T-042 (US$ 4,39 de
    # 8,70) e ~US$ 9 do sprint. Cortar não traz informação nova e pode tirar detalhe: o plano fica como saiu. O tamanho só
    # informa; acima de 30 KB o sinal é de Task grande (divida na quebra), nunca de cortar.
    # v3.53.6 (sprint 5 do garden, item 1): acima do teto ($PlanMaxKb, lib.ps1) o plano REPROVA — o aviso deixava a Task grande
    # ir ao dev. O remédio continua não sendo cortar: o run.ps1 next leva a Task à divisão, com os blocos deste plano como base,
    # e cada Task nova ganha plano próprio.
    # v3.60.1 (sprint 6 do garden, T-090): as decisões de 🔺 GAP ("**Decisão do GAP …:**") não contam — a Task já construída
    # que cresceu com elas não vai à divisão nem ao stakeholder.
    $kbc = Get-PlanCoreKb $text; $kb = $kbc.Kb
    $gapTxt = if ($kbc.Gap -gt 0) { " (+$($kbc.Gap) KB de decisões de 🔺 GAP e do stakeholder, fora da conta; arquivo com $($kbc.Total) KB)" } else { '' }
    # v3.65.0 (A3-03): a mensagem diz os DOIS casos. O Arquiteto que emenda um plano com a construção começada lê esta linha
    # no handoff; só "a Task vai à divisão" contradizia o prompt do next (substituir; a Task não se divide).
    if ($kb -gt $script:PlanMaxKb) { Add-Result 'tamanho' 'falhou' "$kb KB$gapTxt, acima de $($script:PlanMaxKb) KB (regra 22). Antes da construção: Task grande — NÃO corte nem encurte o plano (cortar relê a conversa a cada edição e não traz informação nova); a Task vai à divisão: o run.ps1 next a divide com os blocos deste plano como base e cada Task nova ganha plano próprio. Construção começada (plano emendado por decisão do stakeholder, Q-S ou GAP): a Task não se divide — substitua no plano o texto que a decisão derrubou pela decisão, sem acrescentar ao lado e sem cortar o que segue valendo. As decisões (**Decisão do GAP …:**, **Decisão do stakeholder …:**) não contam para o teto" }
    else { Add-Result 'tamanho' 'ok' "$kb KB$gapTxt" }

    # ---------- 23 · cenários ao lado do plano (v3.51) ----------
    $cm = [regex]::Match($text, '(?m)^\*\*Cen[áa]rios:\*\*\s*(.+)$')
    if (-not $cm.Success) { Add-Result 'cenários' 'falhou' "cabeçalho sem **Cenários:** SC-… | nenhum — <motivo> (regra 23)" }
    # v3.57.2 (note.md item 15): "nenhum aplicável —" também vale.
    elseif ($cm.Groups[1].Value -match '^\s*nenhum(?:\s+aplic[áa]vel)?\s*[—–-]\s*\S') { Add-Result 'cenários' 'ok' ($cm.Groups[1].Value.Trim()) }
    else {
        # v3.53.2: "SC-nnn (teste)" se prova pelos testes do plano, sem .scn; "# aguarda <T-ID>: SC-…" no .scn vale como declarado.
        $allIds = @([regex]::Matches($cm.Groups[1].Value, '\b[A-Z]{2,}-\d+\b') | ForEach-Object { $_.Value } | Select-Object -Unique)
        $ids = @([regex]::Matches($cm.Groups[1].Value, '\b[A-Z]{2,}-\d+\b(?!\s*\((?i:teste)\))') | ForEach-Object { $_.Value } | Select-Object -Unique)
        $scnDir = Join-Path $Root '.team-project/quality-assurance/scenarios'
        $scn = @(Get-ChildItem -Path $scnDir -Filter '*.scn' -File -ErrorAction SilentlyContinue)
        if (-not $allIds.Count) { Add-Result 'cenários' 'falhou' '**Cenários:** sem identificador (SC-nnn) nem "nenhum — <motivo>"' }
        elseif (-not $ids.Count) { Add-Result 'cenários' 'ok' "todos provados por teste do plano, sem .scn: $($allIds -join ', ')" }
        elseif (-not $scn.Count -and -not (Get-TargetsConfig $Root)) { Add-Result 'cenários' 'n-a' "sem alvo de execução (guards.json sem ""targets""): $($ids -join ', ') rastreados no plano e provados por teste, sem .scn (v3.51.4)" }
        elseif (-not $scn.Count) { Add-Result 'cenários' 'falhou' "nenhum arquivo .scn em .team-project/quality-assurance/scenarios/ — o QA escreve os cenários executáveis antes do dev (regra 23)" }
        else {
            $scnTexts = @($scn | ForEach-Object { Read-Text $_.FullName })
            $defined = @($scnTexts | ForEach-Object { [regex]::Matches($_, '(?m)^\s*scenario\s+(\S+)') } | ForEach-Object { $_.Groups[1].Value })
            # v3.57.7 (sprint 6 do garden, T-067): o plano externo citou "SC-224, SC-225…" sem o "(teste)" do quadro, e o .scn
            # os declara "# SC-224 (teste) …" em comentário. É a mesma declaração, feita pelo QA: o ID sem sufixo vale como teste.
            # v3.67.4: e "# teste: SC-…, SC-… — <por quê>" (Get-ScnTestScenarios, a mesma leitura do next).
            $scnTest = @((Get-ScnTestScenarios $scnDir).Keys)
            $byScn = @($ids | Where-Object { $defined -notcontains $_ -and $scnTest -contains $_ })
            $ids = @($ids | Where-Object { $byScn -notcontains $_ })
            $defer = Get-DeferredScenarios $Root
            $miss = @($ids | Where-Object { $defined -notcontains $_ -and -not $defer.ContainsKey($_) })
            $wait = @($ids | Where-Object { $defined -notcontains $_ -and $defer.ContainsKey($_) } | ForEach-Object { "$_ (aguarda $($defer[$_]))" })
            $tst = @($allIds | Where-Object { $ids -notcontains $_ })
            $tail = $(if ($wait.Count) { "; " + ($wait -join ', ') } else { '' }) + $(if ($tst.Count) { "; por teste: " + ($tst -join ', ') } else { '' })
            if ($miss.Count) { Add-Result 'cenários' 'falhou' ("cenário(s) citado(s) sem definição nos .scn: " + ($miss -join ', ')) }
            elseif (-not $ids.Count) { Add-Result 'cenários' 'ok' "todos provados por teste do plano: $($allIds -join ', ')$(if ($byScn.Count) { " ($($byScn -join ', ') sem o sufixo (teste) no plano; o .scn os declara (teste))" })" }
            else { Add-Result 'cenários' 'ok' "$($ids.Count) cenário(s) da Task nos arquivos .scn: $($ids -join ', ')$tail$(if ($byScn.Count) { " ($($byScn -join ', ') declarados (teste) no .scn)" })" }
        }
    }

    # ---------- 24 · risco e 21 · render só com layout novo (v3.51; conferência de render da proposta d, ajustada) ----------
    $rk = [regex]::Match($text, '(?m)^\*\*Risco:\*\*\s*(regra de neg[óo]cio|integra[çc][ãa]o|interface simples|infraestrutura)\b')
    if (-not $rk.Success) { Add-Result 'risco' 'falhou' 'cabeçalho sem **Risco:** regra de negócio | integração | interface simples | infraestrutura (regra 24)' }
    else {
        $r = $rk.Groups[1].Value
        if ($r -match '^(regra|integra)' -and $muts.Count -eq 0) { Add-Result 'risco' 'falhou' "risco '$r' pede mutação (regra 24)" }
        else { Add-Result 'risco' 'ok' $r }
    }
    $ui = ($text -match '(?i)user-experience/screens/') -or @($files | Where-Object { $_ -match '(?i)\.(css|scss|sass|less|styl|pcss)$' }).Count -or ($rk.Success -and $rk.Groups[1].Value -eq 'interface simples')
    $lay = [regex]::Match($text, '(?m)^\*\*Layout novo:\*\*\s*(sim|n[ãa]o)\b')
    if (-not $ui) { Add-Result 'render' 'n-a' 'sem interface (sem estilo nem especificação de tela citada)' }
    elseif (-not $lay.Success) { Add-Result 'render' 'falhou' 'Task com interface sem **Layout novo:** sim | não (regra 21)' }
    elseif ($lay.Groups[1].Value -notmatch '^sim') { Add-Result 'render' 'n-a' 'interface sem layout novo (regra 24: sem render real)' }
    else {
        $iss = @()
        if ($text -notmatch '(?m)^\*\*Render real\*\*') { $iss += 'sem a tabela **Render real** na §6 (regra 21)' }
        elseif ($text -notmatch '(?ms)^\*\*Render real\*\*.*?^\|\s*`[^`]+`\s*\|') { $iss += 'tabela **Render real** sem teste' }
        $s3 = Get-Section $text '^##\s+3\.'
        if (-not $s3 -or $s3 -notmatch '(?i)headless') { $iss += '§3 sem o navegador headless medido (R26)' }
        elseif ($s3 -match '(?im)headless.*\|\s*\*\*n[ãa]o\b') { $iss += 'navegador headless ausente — 🔺 GAP, a Task não entra em construção' }
        $rt = @([regex]::Matches($text, '(?ms)^\*\*Render real\*\*.*?(?=^\*\*Cobertura|^##\s|\z)') | ForEach-Object { [regex]::Matches($_.Value, '(?m)^\|\s*`([^`]+)`') } | ForEach-Object { ($_.Groups[1].Value -replace '\\', '/') })
        if ($rt.Count -and -not @($muts | Where-Object { $rt -contains ($_.Test -replace '\\', '/') }).Count) { $iss += 'nenhuma mutação com o teste de render (regra 21: o mutante tem de quebrar a medição)' }
        if ($iss.Count) { Add-Result 'render' 'falhou' ($iss -join '; ') } else { Add-Result 'render' 'ok' "$($rt.Count) teste(s) de render com mutação sobre a medição" }
    }

    # ---------- 26 · o plano prova o que afirma (v3.52.2, note.md item 5): contagem recontada e premissa medida ----------
    # Contagem: "- Contagem: `<regex>` em `<glob>[;<glob>]` → <n>" em qualquer lugar do plano. Reconta as linhas que casam a
    # regex (diferencia maiúsculas) nos arquivos versionados que casam o glob (git ls-files; sem git, o disco).
    $cnt = @([regex]::Matches($text, '(?m)^\s*-\s*Contagem:\s*`([^`]+)`\s*em\s*`([^`]+)`\s*→\s*(\d+)'))
    $cntBad = @([regex]::Matches($text, '(?m)^\s*-\s*Contagem:.*$') | Where-Object { $_.Value -notmatch '^\s*-\s*Contagem:\s*`[^`]+`\s*em\s*`[^`]+`\s*→\s*\d+' } | ForEach-Object { $_.Value.Trim() })
    if (-not $cnt.Count -and -not $cntBad.Count) { Add-Result 'contagem' 'n-a' 'nenhuma linha "- Contagem:" no plano' }
    else {
        $iss = @(); foreach ($b in $cntBad) { $iss += "fora do formato '- Contagem: ``<regex>`` em ``<glob>`` → <n>': $b" }
        $ErrorActionPreference = 'Continue'
        $tracked = @(& git -C $Root ls-files 2>$null); $isGit = ($LASTEXITCODE -eq 0)
        $ErrorActionPreference = 'Stop'
        if (-not $isGit) { $base = (Get-Item -LiteralPath $Root).FullName.TrimEnd('\', '/'); $tracked = @(Get-ChildItem -LiteralPath $base -Recurse -File -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName.Substring($base.Length + 1) -replace '\\', '/' } | Where-Object { $_ -notmatch '^(\.git|\.team-project|node_modules)/' }) }
        $okN = 0; $okHead = 0; $changed = $null
        foreach ($c in $cnt) {
            $re = $c.Groups[1].Value; $globs = @($c.Groups[2].Value -split ';' | ForEach-Object { $_.Trim() } | Where-Object { $_ }); $want = [int]$c.Groups[3].Value
            try { $rx = New-Object System.Text.RegularExpressions.Regex($re) } catch { $iss += "regex inválida ``$re``"; continue }
            $got = 0
            foreach ($f in @($tracked | Where-Object { Test-GlobMatch (Normalize-PathText $_) $globs })) {
                $fp = Join-Path $Root $f; if (-not (Test-Path -LiteralPath $fp -PathType Leaf)) { continue }
                foreach ($ln in [System.IO.File]::ReadAllLines($fp)) { if ($rx.IsMatch($ln)) { $got++ } }
            }
            if ($got -eq $want) { $okN++; continue }
            # v3.54.1 (carta do sprint 5 do garden, item 2): plano reconferido com a construção no meio (decisão de 🔺 GAP) —
            # o dev já mexeu na árvore e a contagem escrita antes dela divergia sempre. Vale também a do último commit (HEAD):
            # a árvore de trabalho menos o que mudou nos arquivos alterados, mais o que eles tinham no HEAD.
            if ($isGit) {
                $ErrorActionPreference = 'Continue'
                if ($null -eq $changed) { $changed = @(& git -C $Root -c core.quotepath=off diff --name-only HEAD 2>$null | Where-Object { $_ }); if ($LASTEXITCODE -ne 0) { $changed = @() } }
                $hd = $got; $hdOk = $true
                $prevEnc = [Console]::OutputEncoding
                try {
                    try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }
                    foreach ($f in @($changed | Where-Object { Test-GlobMatch (Normalize-PathText $_) $globs })) {
                        $fp = Join-Path $Root $f
                        if (Test-Path -LiteralPath $fp -PathType Leaf) { foreach ($ln in [System.IO.File]::ReadAllLines($fp)) { if ($rx.IsMatch($ln)) { $hd-- } } }
                        $old = @(& git -C $Root show "HEAD:$f" 2>$null)
                        if ($LASTEXITCODE -eq 0) { foreach ($ln in $old) { if ($rx.IsMatch([string]$ln)) { $hd++ } } }
                    }
                } catch { $hdOk = $false } finally { try { [Console]::OutputEncoding = $prevEnc } catch { } }
                $ErrorActionPreference = 'Stop'
                if ($hdOk -and $changed.Count -and $hd -eq $want) { $okN++; $okHead++; continue }
            }
            $iss += "``$re`` em ``$($globs -join ';')``: o plano diz $want, a recontagem dá $got"
        }
        if ($iss.Count) { Add-Result 'contagem' 'falhou' (($iss -join '; ') + ' (regra 26)') } else { Add-Result 'contagem' 'ok' "$okN contagem(ns) recontada(s) e iguais$(if ($okHead) { " ($okHead pelo último commit: a árvore de trabalho já tem a construção)" })$(if (-not $isGit) { ' (sem git: arquivos do disco)' })" }
    }
    # Premissas: as linhas "- P<k> · …" do arquivo todo (o modelo as põe em ### Premissas, no fim da §6).
    $pl = @([regex]::Matches($text, '(?m)^\s*-\s*P\d+\s*·.*$') | ForEach-Object { $_.Value.Trim() })
    $pBad = @($pl | Where-Object { $_ -notmatch '·\s*medido:\s*\S.*→\s*\S' -and $_ -notmatch '·\s*n[ãa]o exercitada:\s*\S.*·\s*verifica:\s*\S' })
    $loose = @(($text -split "`r?`n") | Where-Object { $_ -match '[Nn][ãa]o validad[oa]' -and $_ -notmatch '^\s*-\s*P\d+\s*·' } | ForEach-Object { $_.Trim() })
    $measured = @($pl | Where-Object { $_ -match '·\s*medido:\s*\S.*→\s*\S' }).Count
    $layNew = $text -match '(?m)^\*\*Layout novo:\*\*\s*sim\b'
    $iss = @()
    foreach ($b in $pBad) { $iss += "premissa sem 'medido: <comando> → <resultado>' nem 'não exercitada: <motivo> · verifica: <papel> em <passo>': $b" }
    foreach ($b in $loose) { $iss += "'não validado' fora de linha P<k> (vira premissa não exercitada, com quem verifica): $(if ($b.Length -gt 100) { $b.Substring(0, 100) + '…' } else { $b })" }
    if ($layNew -and -not $measured) { $iss += '**Layout novo:** sim sem nenhuma premissa medido:' }
    # v3.53.7 (encadeamento do sprint 5 do garden): no maior plano, 9 premissas de layout saíram da leitura do código do
    # framework (node_modules) e as 4 decisões de 🔺 GAP da Task vieram do render real. Geometria não se lê no código: com
    # **Layout novo:** sim, premissa sobre posição, tamanho, sobreposição ou rolagem é medida EXECUTANDO (sonda de render do
    # operator, teste de render, verify) ou fica "não exercitada" com quem verifica no render.
    if ($layNew) {
        $geoRe = '(?i)\b(px|dp|rem|vh|vw|largura|altura|posi[çc][ãa]o|sobrep\w*|transbord\w*|margem|margin|padding|overlay|popover|modal|viewport|z-index|flexbox|grid|alinhad\w*|rolagem|scroll\w*|layout|geometria|font-size|quebra de linha)\b'
        $rtNames = @([regex]::Matches($text, '(?ms)^\*\*Render real\*\*.*?(?=^\*\*Cobertura|^##\s|\z)') | ForEach-Object { [regex]::Matches($_.Value, '(?m)^\|\s*`([^`]+)`') } | ForEach-Object { [regex]::Escape((Split-Path ($_.Groups[1].Value -replace '\\', '/') -Leaf)) })
        $runRe = '(?i)operator/|verify\.ps1|accept\.ps1|playwright|\bnpx\b|\bnpm\s+(run\s+)?test|\bng\s+test|vitest|jest|karma|gradlew' + $(if ($rtNames.Count) { '|' + ($rtNames -join '|') } else { '' })
        foreach ($pp in $pl) {
            $mm = [regex]::Match($pp, '^\s*-\s*(P\d+)\s*·\s*(.*?)\s*·\s*medido:\s*(.*)$')
            if (-not $mm.Success -or $mm.Groups[2].Value -notmatch $geoRe -or $mm.Groups[3].Value -match $runRe) { continue }
            $iss += "$($mm.Groups[1].Value) é premissa de layout medida por leitura (medido: $(($mm.Groups[3].Value -split '→')[0].Trim() -replace '`', '')): o código, inclusive o do framework, não diz a geometria — meça numa sonda de render pelo operator (job operator/<n>/<T-ID>-plano/, linha na §11) ou declare 'não exercitada: <motivo> · verifica: dev em <passo do teste de render>'"
        }
    }
    if ($iss.Count) { Add-Result 'premissa' 'falhou' (($iss -join '; ') + ' (regra 26)') }
    elseif (-not $pl.Count) { Add-Result 'premissa' 'n-a' 'nenhuma linha P<k> (### Premissas)' }
    else { Add-Result 'premissa' 'ok' "$($pl.Count) premissa(s): $measured medida(s), $($pl.Count - $measured) não exercitada(s) com quem verifica" }
    # 27 · mudança visível aponta o documento de desenho (v3.52.2, note.md item 13; decisão do stakeholder): o dev não edita o
    # SDD — a linha **Documentos vivos:** diz o documento e a seção, e o Arquiteto consolida (A5). SDD na lista do dev reprova.
    $sdd = @($files | Where-Object { $_ -match '(?i)(^|/)docs/sdd/|(^|/)sdd/' })
    $dvm = [regex]::Match($text, '(?m)^\*\*Documentos vivos:\*\*[^`\r\n]*`([^`\r\n]+)`')
    $iss = @()
    if ($sdd.Count) { $iss += "documento de desenho em **Arquivos tocados:** ($($sdd -join ', ')): o dev não edita o SDD; vai em **Documentos vivos:**, o Arquiteto consolida" }
    if ($layNew -and -not $dvm.Success) { $iss += '**Layout novo:** sim sem a linha **Documentos vivos:** `<documento>` §<seção> — <o que muda>' }
    if ($iss.Count) { Add-Result 'desenho' 'falhou' (($iss -join '; ') + ' (regra 27)') }
    elseif ($layNew) { Add-Result 'desenho' 'ok' "Documentos vivos: $($dvm.Groups[1].Value) (consolidado pelo Arquiteto)" }
    else { Add-Result 'desenho' 'n-a' 'sem **Layout novo:** sim e sem documento de desenho na lista' }
    # ---------- 33 · envelope de decisão das medidas visuais (v3.57.0, plugin-report do sprint 5 do garden) ----------
    # 4 de 5 GAPs de uma Task de interface eram medida ou marcação que o plano já delimitava ou podia delimitar, e cada um custou
    # um Arquiteto novo e um dev novo. Com **Layout novo:** sim, o plano declara por medida a sonda e a árvore "se medir X → aplique
    # Y; se medir Z → aplique W". v3.57.0: aviso (o cartão leva o envelope ao dev; viraria regra com o uso real).
    # v3.57.1 (note.md item 7): REPROVA. Uso real (sprint 5 do garden): 7 planos com Layout novo sim, nenhum com envelope, 5 deles
    # revisados depois da v3.57.0 — o aviso não mudou nenhum. Para não travar o plano antigo que volta num GAP nem a tela sem
    # medida a decidir, a saída é declarada: "**Envelope de medidas:** nenhum — <motivo>" (como "**Cenários:** nenhum — …").
    if ($layNew) {
        $envNone = [regex]::Match($text, '(?m)^\*\*Envelope de medidas:\*\*\s*nenhum\s*[—-]\s*(\S.*)$')
        $envM = [regex]::Match($text, '(?ms)^\*\*Envelope de medidas\*\*.*?(?=^\*\*[A-Z]|^##\s|\z)')
        $envL = if ($envM.Success) { @([regex]::Matches($envM.Value, '(?m)^\s*-\s*E\d+\s*·.*$') | ForEach-Object { $_.Value }) } else { @() }
        # v3.57.7 (sprint 6 do garden, T-067): "(a) se `scrollWidth ≤ clientWidth` …" é a mesma árvore que "(a) se medir …" —
        # o que a regra pede é o caso condicionado à sonda, não a palavra "medir".
        $envBad = @($envL | Where-Object { $_ -notmatch 'sonda:\s*`[^`]+`' -or $_ -notmatch '\(a\)\s*se\b' -or $_ -notmatch '\(b\)\s*se\b' })
        if ($envNone.Success -and -not $envL.Count) { Add-Result 'envelope' 'ok' "nenhuma medida visual a decidir — $($envNone.Groups[1].Value.Trim())" }
        elseif (-not $envL.Count) { Add-Result 'envelope' 'falhou' '**Layout novo:** sim sem **Envelope de medidas** — o dev abriria 🔺 GAP para cada medida que o plano não delimitou; declare, por medida visual, a sonda e "se medir X → aplique Y; se medir Z → aplique W", ou "**Envelope de medidas:** nenhum — <motivo>" (regra 33)' }
        elseif ($envBad.Count) { Add-Result 'envelope' 'falhou' ($envBad.Count.ToString() + ' linha(s) do envelope sem sonda: `<comando>` ou sem os casos "(a) se …" e "(b) se …": ' + (($envBad | ForEach-Object { (($_ -split '·')[0] -replace '^\s*-\s*', '').Trim() }) -join ', ') + ' (regra 33)') }
        else { Add-Result 'envelope' 'ok' "$($envL.Count) medida(s) com sonda e árvore de decisão" }
    } else { Add-Result 'envelope' 'n-a' 'sem **Layout novo:** sim' }

    # ---------- 34 · a dispensa do aceite num lugar só (v3.57.1, note.md item 5) ----------
    # O cartão, o start e o next só deixam de mandar o accept.ps1 quando entendem que o plano o dispensa. No sprint 5 do garden,
    # 16 planos dispensaram o aceite e a leitura da v3.57.0 reconheceu 7: os outros escreviam "**`accept.ps1`: não rodar**",
    # "o dev não roda `accept.ps1`", "`accept.ps1` dispensado" — e o cartão contradizia o plano. Em vez de perseguir a redação,
    # o plano que fala em não rodar o aceite declara a linha **Aceite:** (a que o cartão lê). Com "**Cenários:** nenhum" não há o
    # que dispensar.
    $acLine = [regex]::Match($text, '(?im)^\*\*(?:Aceite|Accept):\*\*[^\r\n]*')   # a linha do cabeçalho, não "- **Aceite de D-8:**"
    $scnNone = [regex]::Match($text, '(?im)^\*\*Cen[áa]rios:\*\*\s*nenhum\b').Success
    $acRe = '(?:\baccept(?:\.ps1)?\b|\baceite\b)'
    $waive = @(($text -split "`r?`n") | Where-Object { ($_ -match "(?i)$acRe.*\bn[ãa]o\s+rod(a|ar|ado|e)\b" -or $_ -match "(?i)\bn[ãa]o\s+rod(a|ar)\b.*$acRe" -or $_ -match "(?i)$acRe[``*:\s]*dispensad[oa]\b") -and $_ -notmatch '(?i)^\*\*(?:Aceite|Accept):\*\*' })
    # v3.62.3 (sprint 6 do projeto piloto, Q-S6d): "**Aceite:** comando — `<cmd>`" — o executor de cenários do projeto roda
    # PELO accept.ps1 (trava, pré-voo, APK, progresso, result.json). O "não roda" que cita um script do projeto é o aceite por
    # outro executor, fora de tudo isso: a Q-S6d provou 49 cenários assim, sem progresso e sem saber qual APK estava no alvo.
    $pa = Get-PlanAccept $text
    $plugScripts = @(Get-ChildItem -LiteralPath $PSScriptRoot -File -ErrorAction SilentlyContinue | ForEach-Object { $_.Name.ToLowerInvariant() })
    # v3.65.3 (garden Q-S6g): "**Aceite:** roda — operator, … pelo executor do projeto (`prova-cdp.mjs --only …`)" também é
    # o aceite por outro executor — o close leu "roda", exigiu o result.json do accept.ps1 padrão e a Task travou no portão com
    # a decisão do Arquiteto (D-31) escrita onde nenhum script lê.
    $extScripts = if ($pa -and $pa.Mode -in 'não roda', 'roda') { @([regex]::Matches($pa.Raw, '[\w./\\-]+\.(?:m?js|cjs|ts|ps1|py|sh|rb)\b') | ForEach-Object { $_.Value } | Where-Object { $plugScripts -notcontains ([System.IO.Path]::GetFileName($_)).ToLowerInvariant() } | Select-Object -Unique) } else { @() }
    if ($pa -and $pa.Mode -eq 'comando') {
        $bad = @(Split-CommandSegments $pa.Command | ForEach-Object { $w = Get-ForbiddenCommandReason $_; if ($w) { "$_ ($w)" } })
        if ($bad.Count) { Add-Result 'aceite' 'falhou' ("**Aceite:** comando que o run nunca roda: " + ($bad -join '; ') + " — instalação, rede, push e destrutivo ficam fora (regra 34)") }
        elseif (-not $pa.Command.Contains('{scn}')) { Add-Result 'aceite' 'falhou' "**Aceite:** comando sem {scn} (``$($pa.Command)``) — o accept.ps1 chama o executor um arquivo de cenários por vez: {scn} o arquivo, {out} a pasta da prova, {only} os cenários da Task nele, {task} o ID (regra 34)" }
        elseif ($scnNone) { Add-Result 'aceite' 'falhou' '**Aceite:** comando com **Cenários:** nenhum — não há cenário para o executor rodar (regra 34)' }
        else { Add-Result 'aceite' 'ok' ("executor do projeto ``$($pa.Command)`` — o accept.ps1 o roda um .scn por vez" + $(if (-not $pa.Command.Contains('{out}')) { ' · ATENÇÃO: sem {out}, as capturas ficam fora da pasta do accept' } else { '' })) }
    }
    elseif ($extScripts.Count) { Add-Result 'aceite' 'falhou' "**Aceite:** $($pa.Mode) e os cenários se provam por $($extScripts -join ', ') — é o aceite por outro executor, fora da trava do alvo, do progresso e da prova do accept, e o close exige o do accept.ps1; declare ``**Aceite:** comando — ``<comando com {scn} e {out}>```` e o accept.ps1 roda o executor (``não roda`` é só para cenário provado pelos testes do plano; ``roda`` é o executor do plugin) (regra 34)" }
    elseif ($pa -and $pa.Mode -eq 'outra') { $av = ($pa.Raw -replace '\s+', ' ').Trim(); if ($av.Length -gt 90) { $av = $av.Substring(0, 90) + '…' }; Add-Result 'aceite' 'falhou' "**Aceite:** ""$av"" fora das três formas que o cartão, o accept e o close leem: ``roda — <quem roda>`` (o executor do plugin), ``não roda — <motivo>`` (cenários pelos testes do plano) ou ``comando — ``<cmd com {scn}>```` (o executor do projeto, pelo accept.ps1) (regra 34)" }
    elseif ($acLine.Success) { $av = ($acLine.Value -replace '\*\*', '' -replace '\s+', ' ').Trim(); if ($av.Length -gt 90) { $av = $av.Substring(0, 90) + '…' }; Add-Result 'aceite' 'ok' "linha do cabeçalho: $av" }
    elseif ($scnNone) { Add-Result 'aceite' 'n-a' '**Cenários:** nenhum' }
    elseif ($waive.Count) {
        $w0 = ($waive[0].Trim() -replace '\s+', ' '); if ($w0.Length -gt 100) { $w0 = $w0.Substring(0, 100) + '…' }
        Add-Result 'aceite' 'falhou' "o plano dispensa o aceite fora da linha **Aceite:** ($($waive.Count) linha(s), ex.: ""$w0"") — declare ``**Aceite:** não roda — <motivo>`` no cabeçalho (ou ``**Aceite:** roda — <quem roda>``, se o aceite roda e a frase fala de outra coisa): é a única linha que o cartão, o start e o next leem (regra 34)"
    }
    else {
        # v3.65.4: a decisão do sprint que chega a esta Task (citada em **Decisões:** ou com a Task no **Vale para**) e manda
        # provar os cenários por script do projeto, ou dispensa o aceite, sem a linha **Aceite:** no plano — o close exigiria o
        # accept.ps1 padrão e a Task travaria no portão, como a Q-S6g do garden com a D-31.
        $dh = @(Get-AcceptDecisionHits $Root $path $text)
        if ($dh.Count) { Add-Result 'aceite' 'falhou' ("o plano não tem a linha **Aceite:** e " + ($dh -join '; ') + " — a decisão não chega ao cartão, ao accept nem ao close; declare no cabeçalho ``**Aceite:** comando — ``<cmd com {scn} e {out}>```` (executor do projeto), ``**Aceite:** não roda — <motivo>`` (testes do plano) ou ``**Aceite:** roda — <quem roda>``, se a decisão não vale para esta Task (regra 34)") }
        else { Add-Result 'aceite' 'n-a' 'o plano não dispensa o aceite' }
    }

    # ---------- 35 · como a Task se verifica (v3.57.3, decisão do stakeholder de 10/11) ----------
    # No sprint 5 do garden, 6 das 11 lições de GAP de plugin eram Tasks sem caminho no verify/close: laudo sem código, Task sem
    # teste do framework principal, Task que só mexe em configuração de teste, teste no runner nativo do Node. A linha
    # **Verificação:** do cabeçalho declara o caminho: "dispensada — <motivo>" (o close não exige o full; o QA revisa no portão)
    # ou "comando — `<comando>`" (o verify.ps1 o roda como o passo "plano"). Sem a linha, vale o verify full de sempre.
    $pv = Get-PlanVerification $text
    if (-not $pv) { Add-Result 'verificação' 'n-a' 'sem **Verificação:** — vale o verify full padrão' }
    elseif ($pv.Mode -eq 'inválida') { Add-Result 'verificação' 'falhou' "**Verificação:** fora do formato (""$($pv.Raw)"") — use ``**Verificação:** dispensada — <motivo>`` ou ``**Verificação:** comando — ``<comando>```` (regra 35)" }
    elseif ($pv.Mode -eq 'dispensada') {
        if ($muts.Count) { Add-Result 'verificação' 'falhou' "**Verificação:** dispensada com **Mutações:** — a mutação roda sobre a árvore do verify full; sem o full, declare 'sem prova: <motivo>' na §6 ou tire a dispensa (regra 35)" }
        else {
            $prodN = if ($files) { @($files | Where-Object { $_ -notmatch $testRe }).Count } else { 0 }
            Add-Result 'verificação' 'ok' ("dispensada — $($pv.Reason)" + $(if ($prodN) { " · ATENÇÃO: $prodN arquivo(s) de produção na lista — o QA confere a dispensa no portão" } else { ' · o QA revisa a dispensa no portão' }))
        }
    } else {
        $bad = @(Split-CommandSegments $pv.Command | ForEach-Object { $w = Get-ForbiddenCommandReason $_; if ($w) { "$_ ($w)" } })
        if ($bad.Count) { Add-Result 'verificação' 'falhou' ("**Verificação:** comando que o run nunca roda: " + ($bad -join '; ') + " — instalação, rede, push e destrutivo ficam fora (regra 35)") }
        else { Add-Result 'verificação' 'ok' "comando ``$($pv.Command)`` — o verify.ps1 o roda como o passo 'plano' no focused e no full" }
    }

    # ---------- 28 · plano pela ficha (v3.53, note.md item 8) ----------
    # Task com "### Ficha <ID>" no architect/breakdown/S<n>.md: o plano declara o que leu além dela (é a medida da ficha), usa
    # os nomes comuns literalmente (decisão comum esquecida é divergência entre Tasks) e a ficha só aponta caminho que existe.
    $sm = [regex]::Match(($path -replace '\\', '/'), '/sprints/(\d+)/plan/([^/]+)$')
    $fid = if ($sm.Success) { ([regex]::Match($sm.Groups[2].Value, '^' + $script:TaskIdRe)).Value } else { '' }
    $ficha = if ($fid) { Get-Ficha $Root $sm.Groups[1].Value $fid } else { $null }
    if (-not $ficha) { Add-Result 'ficha' 'n-a' 'Task sem ficha no breakdown (preparo por História)' }
    else {
        $iss = @()
        $lm = [regex]::Match($text, '(?m)^\*\*Li al[ée]m da ficha:\*\*\s*(.*)$')
        if (-not $lm.Success -or -not $lm.Groups[1].Value.Trim()) { $iss += 'cabeçalho sem **Li além da ficha:** nenhum | `<arquivo>` — <porquê>' }
        $miss = @($ficha.Names | Where-Object { -not $text.Contains($_) })
        if ($miss.Count) { $iss += 'nome comum da ficha ausente no plano: ' + ($miss -join ', ') }
        $gone = Get-FichaMissing $Root $ficha
        if ($gone.Count) { $iss += "a ficha aponta caminho que não existe (corrija em architect/breakdown/$(Split-Path $ficha.Path -Leaf)): " + ($gone -join ', ') }
        if ($iss.Count) { Add-Result 'ficha' 'falhou' (($iss -join '; ') + ' (regra 28)') }
        else {
            $extra = if ($lm.Groups[1].Value -match '^\s*nenhum') { 0 } else { @([regex]::Matches($lm.Groups[1].Value, '`[^`]+`')).Count }
            # v3.53.2: previsto na quebra × arquivos do plano — mede a estimativa que decide a divisão da Task (só informa).
            $prev = if ($null -ne $ficha.Planned) { "; arquivos previstos $($ficha.Planned), no plano $(@($files).Count)" } else { '' }
            Add-Result 'ficha' 'ok' "$($ficha.Names.Count) nome(s) comum(ns) no plano; $(@($ficha.Read).Count + @($ficha.Sources).Count) caminho(s) da ficha existem; li além da ficha: $extra$prev"
        }
    }

    # ---------- 41 · série: a mesma receita em vários arquivos (v3.77.0; Entrega B do plano do lote de planos) ----------
    # A ficha com **Série:** conta a receita como 1 no teto de arquivos; o plano traz a receita uma vez, o critério de pronto
    # que um comando confere e a lista fechada com todos os arquivos (R7). Série sem critério por comando não é série.
    $r41Plan = @([regex]::Matches($text, '(?m)^\*\*S[ée]rie:\*\*[ \t]*(.+?)[ \t]*$') | ForEach-Object { $_.Groups[1].Value })
    $r41F = @(if ($ficha) { Get-FichaValidSeries $ficha })
    if ($r41Plan.Count -or $r41F.Count) {
        $r41NoCrit = @($r41Plan | Where-Object { $_ -notmatch '(?i)crit[ée]rio:?\s*`[^`]+`' })
        $r41Ok = $r41Plan.Count - $r41NoCrit.Count
        $r41N = [int](($r41F | Measure-Object -Property N -Sum).Sum)
        if ($r41NoCrit.Count) { Add-Result 'série' 'falhou' "$($r41NoCrit.Count) **Série:** sem o critério de pronto por comando (critério: ``<comando>``) — sem ele não é série: cada arquivo conta no teto (regra 41)" }
        elseif ($r41Ok -lt $r41F.Count) { Add-Result 'série' 'falhou' "a ficha declara $($r41F.Count) série(s) e o plano traz $r41Ok — escreva **Série:** <receita> — <arquivos> (<n>) · critério: ``<comando>``, a receita uma vez, aplicada em blocos de até $($script:FichaMaxFiles) arquivos (regra 41)" }
        elseif ($r41N -and @($files).Count -lt $r41N) { Add-Result 'série' 'falhou' "a lista fechada tem $(@($files).Count) arquivo(s) e a série da ficha, $r41N — a série não dispensa a lista (R7): todo arquivo dela entra na lista (regra 41)" }
        else { Add-Result 'série' 'ok' "$r41Ok série(s) com receita e critério por comando$(if ($r41N) { "; $r41N arquivo(s) da série na lista fechada" })" }
    }

    # ---------- 29 · decisões do sprint citadas, não copiadas (v3.53.7, encadeamento do sprint 5 do garden) ----------
    # A mesma decisão de 🔺 GAP (emulador fora, teste instável) foi colada em 8 planos; os acréscimos chegaram a 57 % de um
    # plano, relidos por cada instância nova do dev. A decisão que vale para mais de uma Task fica uma vez na ficha comum do
    # sprint (architect/decisions/S<n>.md); o plano a cita em **Decisões do sprint:** e o cartão do dev a traz em uma linha.
    # v3.56.0 (A e B): a mesma regra, ampliada — (1) a linha passa a **Decisões:** D-<k>, K-<n> (o rótulo antigo vale) e cita
    # também o conhecimento do projeto (architect/knowledge.md): K que não existe reprova, texto de K copiado reprova; (2) toda
    # decisão de 🔺 GAP — no plano ("**Decisão do GAP …:**") e cada D-<k> que vale para esta Task — declara **Origem:** e
    # **Lição:**; valor fora da lista reprova. Sprint anterior ao "**Classificação desde:**" do knowledge.md (as D escritas
    # antes da 3.56.0) ou projeto sem knowledge.md: a decisão sem as linhas só avisa.
    $dsn = if ($sm.Success) { $sm.Groups[1].Value } else { '' }
    $decs = @(if ($dsn) { Get-SprintDecisions $Root $dsn })
    $refs = @(Get-PlanDecisionRefs $text)
    $kns = @(Get-ProjectKnowledge $Root)
    $krefs = @(Get-PlanKnowledgeRefs $text)
    $pgd = @(Get-PlanGapDecisions $text)
    if (-not $decs.Count -and -not $refs.Count -and -not $krefs.Count -and -not $pgd.Count) { Add-Result 'decisões' 'n-a' 'sem decisões do sprint (architect/decisions/S<n>.md), sem K citada e sem decisão de GAP no plano' }
    else {
        $iss = @(); $warn = @()
        $strict = Test-LessonStrict $Root $dsn
        $unk = @($refs | Where-Object { @($decs | ForEach-Object { $_.Id }) -notcontains $_ })
        if ($unk.Count) { $iss += "cita $($unk -join ', ') que não existe(m) em architect/decisions/S$dsn.md" }
        $kunk = @($krefs | Where-Object { @($kns | ForEach-Object { $_.Id }) -notcontains $_ })
        if ($kunk.Count) { $iss += "cita $($kunk -join ', ') que não existe(m) em architect/knowledge.md" }
        foreach ($d in @(@($decs) + @($kns))) {
            $cp = @($d.Body -split "`r?`n" | ForEach-Object { $_.Trim() } | Where-Object { $_.Length -ge 40 -and $_ -notmatch $script:EntryMetaRe -and $text.Contains($_) })
            if ($cp.Count) { $iss += "copia o texto da $($d.Id) ('$(if ($cp[0].Length -gt 60) { $cp[0].Substring(0, 60) + '…' } else { $cp[0] })') — cite ``$($d.Id)`` em **Decisões:**; o cartão do dev a traz" }
        }
        # Origem e Lição: as D que chegam a esta Task (todas, as que a citam e as citadas) e as decisões de GAP do plano.
        $tid = $fid   # o T-ID do nome do arquivo (plan/<T-ID>-<slug>.md)
        $mine = @($decs | Where-Object { $_.All -or ($tid -and @($_.Ids) -contains $tid) -or ($refs -contains $_.Id) })
        $cls = @(@($mine | ForEach-Object { [pscustomobject]@{ Who = $_.Id; C = $_.Class } }) + @($pgd | ForEach-Object { $h = $_.Head; [pscustomobject]@{ Who = "'$(if ($h.Length -gt 40) { $h.Substring(0, 40) + '…' } else { $h })'"; C = (Get-LessonClass $_.Text) } }))
        foreach ($c in $cls) {
            if ($c.C.Issues.Count) { $iss += "$($c.Who): $($c.C.Issues -join ', ')" }
            elseif (-not $c.C.Classified) {
                $msg = "$($c.Who) sem **Origem:** e **Lição:** (decisão de GAP declara a origem — previsão | conhecimento | requisito | ambiente | processo — e o destino da lição — projeto | stack:<nome> | plugin | nenhuma)"
                if ($strict) { $iss += $msg } else { $warn += "$($c.Who) sem classificação (anterior à 3.56.0: só aviso)" }
            }
        }
        # v3.81.5 (garden S9: 12 decisões, e 9 repetições do que elas já resolviam): o **Vale para** em texto livre não chega a
        # Task nenhuma. O knowledge.ps1 só avisava no fechamento, quando já não servia. Reprova aqui, no plano da Task que
        # recebeu ou citou a decisão — quem a escreve roda este script antes de voltar.
        foreach ($d in $decs) {
            $rel = (@($mine | ForEach-Object { $_.Id }) -contains $d.Id) -or ($tid -and "$($d.Title)`n$($d.Body)" -match ('(?<![\w-])' + [regex]::Escape($tid) + '(?![\w-])'))
            if (-not $rel) { continue }
            $pr = @(Get-ScopeProse $d.Scope)
            if ($pr.Count) { $iss += "$($d.Id): **Vale para** com texto que o script não lê ('$(if ($pr[0].Length -gt 70) { $pr[0].Substring(0, 70) + '…' } else { $pr[0] })') — use só ``todas``, IDs de Task, caminho com glob ou ``plano: <termo que o plano traz>``; o comentário vai entre parênteses" }
        }
        $cites = @(@($refs) + @($krefs))
        if ($iss.Count) { Add-Result 'decisões' 'falhou' (($iss -join '; ') + ' (regra 29)') }
        else { Add-Result 'decisões' 'ok' ("$(if ($cites.Count) { "cita $($cites -join ', ')" } else { 'nenhuma citada' }); $($decs.Count) decisão(ões) no sprint, $($kns.Count) K no projeto, nenhuma copiada" + $(if ($warn.Count) { '; ' + ($warn -join '; ') } else { '' })) }
    }

    # ---------- variante leve ----------
    if ($light) {
        $iss = @()
        if ($files -and $files.Count -gt 4) { $iss += "$($files.Count) arquivos (leve: até 4)" }
        if ($text -notmatch '(?m)^\*\*Arquivos protegidos:\*\*\s*nenhum') { $iss += 'arquivo protegido (leve: nenhum)' }
        if ($files -and @($files | Where-Object { $_ -match '(?i)migrat' }).Count) { $iss += 'migration na lista (leve: sem migration)' }
        if ($iss.Count) { Add-Result 'leve' 'falhou' (($iss -join '; ') + ' — a Task volta à trilha plena') } else { Add-Result 'leve' 'ok' 'dentro do critério mecânico da trilha leve' }
    } else { Add-Result 'leve' 'n-a' 'trilha plena' }

    Write-Results ("Plano · " + (Split-Path $path -Leaf))
    # v3.53.6 (item 1): reprovado por tamanho, o plano não volta para correção (nem das outras linhas): a Task se divide.
    if (@($script:Results | Where-Object { $_.Regra -eq 'tamanho' -and $_.Resultado -eq 'falhou' }).Count) { [Console]::Out.WriteLine(''); [Console]::Out.WriteLine("**Plano não vai ao dev — Task grande ($kb KB):** antes da construção, não corte, não encurte nem corrija as outras linhas; deixe o plano como está e volte dizendo 'tamanho' — o run.ps1 next divide a Task com os blocos deste plano como base. Construção começada (plano emendado por decisão do stakeholder, Q-S ou GAP): a Task não se divide — substitua o texto que a decisão derrubou pela decisão e rode o plan.ps1 de novo (v3.65.0)."); exit 1 }
    if (@($script:Results | Where-Object { $_.Resultado -eq 'falhou' }).Count) { [Console]::Out.WriteLine(''); [Console]::Out.WriteLine('**Plano não vai ao dev:** volta ao Arquiteto com esta tabela.'); exit 1 }
    exit 0
} catch {
    [Console]::Error.WriteLine("plano: erro — $($_.Exception.Message)")
    exit 2
}
