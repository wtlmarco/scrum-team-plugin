#!/usr/bin/env node
// Medição de custo pelos transcripts do Claude Code (v3.49). Ferramenta do mantenedor do plugin e do benchmark:
// lê a pasta de um projeto em ~/.claude*/projects/<projeto>/ — sessões principais (*.jsonl) e subagentes
// (<sessão>/subagents/agent-*.jsonl + .meta.json) — e mede o que o usage.jsonl (G16) não vê: a sessão principal,
// o custo em US$ pelo modelo servido, as quebras de cache e o que enche o contexto.
//
// Uso:  node scripts/metrics/transcript-metrics.js <comando> <pasta do projeto> [--since <ISO>] [--until <ISO>] [--json <arquivo>]
//   cost     volume × custo por quem (sessão/papel) e modelo; custo sem cache; maiores instâncias
//   breaks   quebras de cache (leu < 90 % do contexto anterior) e o que estava pendente na pausa
//   growth   de onde vem o crescimento do contexto (estimado); --session mede a sessão principal
//   session  chamadas da sessão principal por tipo de trabalho
//   waits    tempo da sessão parada à espera do stakeholder × à espera de agente
//   activity custo por atividade (plano, código, teste, documentação, verificação, aparelho…); --by-role abre por papel
//   reads    custo de cada leitura (Read) enquanto fica no contexto, por papel e arquivo; leituras em partes (v3.71.0)
//   ops      custo por operação e papel; verify do dev por modo e resultado; plan.ps1 por regra; run.ps1 do executor;
//            negações das guardas (v3.71.0)
// Requisito: Node.js 18+. Só lê; não grava nada fora do --json.
'use strict';
const fs = require('fs'), path = require('path');

// US$ por milhão de tokens — preço de API. v3.73.3 (K3): a tabela é a do scripts/checks/prices.json, a mesma do registro
// do time (G16, kanban, consumption.md, /team-usage); antes havia uma cópia aqui que discordava no cache lido. Escrita de
// cache: a entrada × cacheWrite5m ou × cacheWrite1h, pelo campo usage.cache_creation de cada chamada. Haiku 5.5: acima de
// 'above' tokens de prompt, a faixa 'above*'. Modelo fora da tabela: a chamada conta no volume e fica fora do custo.
const PRICE_JSON = JSON.parse(fs.readFileSync(path.join(__dirname, '..', 'checks', 'prices.json'), 'utf8'));
const W5 = PRICE_JSON.cacheWrite5m || 1.25, W1 = PRICE_JSON.cacheWrite1h || 2;
const priceKey = (model) => { const m = /(opus|sonnet|haiku|fable)-(\d+)(?:-(\d{1,2})(?!\d))?/i.exec(String(model || '')); return m ? `${m[1].toLowerCase()}-${m[2]}${m[3] ? '-' + m[3] : ''}` : ''; };
// [entrada, leitura de cache, saída] do modelo; prompt (entrada + cache) acima de 'above' usa a faixa de cima. null = sem preço.
function priceOf(model, prompt = 0) {
  const p = PRICE_JSON.models[priceKey(model)]; if (!p) return null;
  return (p.above && prompt > p.above) ? [p.aboveInput, p.aboveCacheRead, p.aboveOutput] : [p.input, p.cacheRead, p.output];
}
const M = 1e6;

// ---------- argumentos ----------
const argv = process.argv.slice(2);
const cmd = argv[0], root = argv[1];
const opt = (k) => { const i = argv.indexOf(k); return i > 0 ? argv[i + 1] : undefined; };
const SINCE = opt('--since') ? Date.parse(opt('--since')) : 0;
const UNTIL = opt('--until') ? Date.parse(opt('--until')) : Infinity;   // v3.71.0: janela fechada, para repetir uma medição
const JSON_OUT = opt('--json');
if (!cmd || !root || !fs.existsSync(root)) {
  console.error('uso: node transcript-metrics.js <cost|breaks|growth|session|waits|activity|reads|ops> <pasta do projeto> [--since <ISO>] [--until <ISO>] [--json <arquivo>] [--session] [--by-role]');
  process.exit(2);
}

// ---------- leitura ----------
// Evento repetido (mesmo uuid) é cópia: o harness regrava linhas antigas antes de uma compactação, com o timestamp original —
// sem descartar, uma resposta de dias atrás parece uma pausa longa (medido no piloto: uma "parada de 68 h" que não existiu).
const readJsonl = (fp) => {
  const seen = new Set();
  return fs.readFileSync(fp, 'utf8').split('\n').filter(Boolean).map(l => { try { return JSON.parse(l); } catch { return null; } })
    .filter(o => { if (!o) return false; if (o.uuid) { if (seen.has(o.uuid)) return false; seen.add(o.uuid); } return true; });
};
function transcripts() {
  const out = [];
  for (const e of fs.readdirSync(root, { withFileTypes: true })) {
    const p = path.join(root, e.name);
    if (e.isFile() && e.name.endsWith('.jsonl')) out.push({ fp: p, kind: 'sessão', role: 'sessão' });
    if (e.isDirectory() && fs.existsSync(path.join(p, 'subagents'))) {
      for (const f of fs.readdirSync(path.join(p, 'subagents')).filter(f => /^agent-.*\.jsonl$/.test(f))) {
        const fp = path.join(p, 'subagents', f);
        let role = 'subagente';
        try { role = (JSON.parse(fs.readFileSync(fp.replace(/\.jsonl$/, '.meta.json'), 'utf8')).agentType || role).replace(/^team:/, ''); } catch { /* sem meta */ }
        out.push({ fp, kind: 'subagente', role });
      }
    }
  }
  return out;
}
// Chamadas ao modelo: uma por message.id (as linhas do mesmo id são blocos da mesma resposta; vale o último usage).
function calls(events) {
  const list = [], byId = new Map();
  events.forEach((o, idx) => {
    const m = o.message;
    if (o.type !== 'assistant' || !m || !m.usage || m.model === '<synthetic>') return;
    let c = byId.get(m.id);
    if (!c) { c = { id: m.id, idx, ts: Date.parse(o.timestamp), model: m.model, tools: [] }; byId.set(m.id, c); list.push(c); }
    c.u = m.usage; c.last = idx;
    for (const b of m.content || []) if (b.type === 'tool_use') c.tools.push(b);
  });
  for (const c of list) c.ctx = (c.u.input_tokens || 0) + (c.u.cache_creation_input_tokens || 0) + (c.u.cache_read_input_tokens || 0);
  return list;
}
function usd(c) {
  const p = priceOf(c.model, c.ctx); if (!p) return null;
  const u = c.u, cc = u.cache_creation || {};
  const w5 = cc.ephemeral_5m_input_tokens, w1 = cc.ephemeral_1h_input_tokens;
  const w = u.cache_creation_input_tokens || 0;
  const write = (w5 != null || w1 != null) ? ((w5 || 0) * W5 + (w1 || 0) * W1) : w * W5;
  return ((u.input_tokens || 0) * p[0] + write * p[0] + (u.cache_read_input_tokens || 0) * p[1] + (u.output_tokens || 0) * p[2]) / M;
}
const ttlMin = (c) => ((c.u.cache_creation || {}).ephemeral_1h_input_tokens > 0 ? 60 : 5);
const inWindow = (c) => (!SINCE || c.ts >= SINCE) && c.ts <= UNTIL;
const pct = (a, b) => (b ? (100 * a / b).toFixed(0) : '0').padStart(3) + ' %';
const money = (x) => 'US$ ' + x.toFixed(1).padStart(7);
const out = {};
// Raiz do projeto = o cwd mais frequente da sessão principal (o cwd de um subagente muda com Set-Location).
let projectRoot = null;
function findProjectRoot() {
  const count = {};
  for (const t of transcripts().filter(t => t.kind === 'sessão'))
    for (const o of readJsonl(t.fp)) if (o.cwd) { const k = String(o.cwd).replace(/\\/g, '/').toLowerCase().replace(/\/?$/, '/'); count[k] = (count[k] || 0) + 1; }
  projectRoot = Object.entries(count).sort((a, b) => b[1] - a[1]).map(e => e[0])[0] || '';
}
const relPath = (p) => { const s = String(p || '').replace(/\\/g, '/'); return projectRoot && s.toLowerCase().startsWith(projectRoot) ? s.slice(projectRoot.length) : s; };
const pendingCause = (t) => !t ? 'fim de turno' : t.name === 'SubagentHandback' ? 'devolveu e foi retomado depois'
  : t.name === 'Agent' ? 'esperando subagente' : t.name === 'AskUserQuestion' ? 'esperando o stakeholder (formulário)'
  : (t.name === 'PowerShell' || t.name === 'Bash') ? 'comando longo' : 'ferramenta: ' + t.name;

// ---------- cost ----------
function cmdCost() {
  const by = {}, inst = []; let tok = 0, cost = 0, nocache = 0;
  for (const t of transcripts()) {
    let it = 0, iu = 0, n = 0, model = '';
    for (const c of calls(readJsonl(t.fp)).filter(inWindow)) {
      const k = `${t.role} · ${c.model.replace(/^claude-/, '')}`;
      const b = by[k] = by[k] || { calls: 0, tok: 0, usd: 0 };
      const x = usd(c) || 0, p = priceOf(c.model, c.ctx);
      b.calls++; b.tok += c.ctx; b.usd += x; tok += c.ctx; cost += x; it += c.ctx; iu += x; n++; model = c.model;
      if (p) nocache += (c.ctx * p[0] + (c.u.output_tokens || 0) * p[2]) / M;
    }
    if (t.kind === 'subagente' && n) inst.push({ file: path.basename(t.fp), role: t.role, model, calls: n, tok: it, usd: iu });
  }
  console.log(`Total: ${(tok / M).toFixed(0)} M tokens · ${money(cost).trim()} · sem cache seria ${money(nocache).trim()}\n`);
  console.log('quem · modelo                              chamadas    volume   % vol      custo  % custo');
  for (const [k, b] of Object.entries(by).sort((a, b) => b[1].usd - a[1].usd))
    console.log(`${k.padEnd(40)} ${String(b.calls).padStart(7)} ${(b.tok / M).toFixed(1).padStart(8)} M ${pct(b.tok, tok)}  ${money(b.usd)} ${pct(b.usd, cost)}`);
  console.log('\nMaiores instâncias de subagente (volume × custo):');
  for (const i of inst.sort((a, b) => b.tok - a.tok).slice(0, 8))
    console.log(`  ${i.role.padEnd(18)} ${i.model.replace(/^claude-/, '').padEnd(22)} ${String(i.calls).padStart(4)} cham · ${(i.tok / M).toFixed(1).padStart(5)} M (${pct(i.tok, tok).trim()} vol) · ${money(i.usd).trim()} (${pct(i.usd, cost).trim()} custo)`);
  Object.assign(out, { total_tokens: tok, total_usd: cost, nocache_usd: nocache, by, instances: inst });
}

// ---------- breaks ----------
function cmdBreaks() {
  const res = {}; let lost = 0, base = 0;
  for (const t of transcripts()) {
    const ev = readJsonl(t.fp), cs = calls(ev);
    for (let i = 0; i < cs.length; i++) {
      const c = cs[i]; if (!inWindow(c)) continue;
      base += usd(c) || 0;
      if (!i) continue;
      const p = cs[i - 1], rd = c.u.cache_read_input_tokens || 0;
      if (p.ctx < 20000 || rd >= p.ctx * 0.9) continue;
      const pr = priceOf(c.model, c.ctx); if (!pr) continue;
      const gap = (c.ts - p.ts) / 60e3, ttl = ttlMin(p);
      const between = ev.slice(p.last + 1, c.idx);
      let cause;
      if (p.model !== c.model) cause = `troca de modelo (${p.model} → ${c.model})`;
      else if (between.some(o => o.isCompactSummary || (o.type === 'system' && /compact/.test(o.subtype || '')))) cause = 'compactação do contexto';
      else if (gap > ttl) cause = `cache expirou (pausa > ${ttl} min) · ${pendingCause(p.tools[p.tools.length - 1])}`;
      else cause = 'prefixo mudou sem pausa';
      const extra = (p.ctx - rd) * (pr[0] * (ttl === 60 ? W1 : W5) - pr[1]) / M;
      const k = `${t.kind} · ${t.role} | ${cause}`;
      const r = res[k] = res[k] || { n: 0, tok: 0, usd: 0, gaps: [] };
      r.n++; r.tok += p.ctx - rd; r.usd += extra; r.gaps.push(gap); lost += extra;
    }
  }
  console.log(`Quebras de cache: ${money(lost).trim()} a mais do que ler (${pct(lost, base).trim()} do custo de entrada e cache)\n`);
  for (const [k, r] of Object.entries(res).sort((a, b) => b[1].usd - a[1].usd)) {
    const g = r.gaps.sort((a, b) => a - b);
    console.log(`${String(r.n).padStart(4)}× · ${(r.tok / M).toFixed(1).padStart(5)} M regravados · ${money(r.usd)} · pausa mediana ${g[g.length >> 1].toFixed(0).padStart(4)} min · ${k}`);
  }
  Object.assign(out, { lost_usd: lost, base_usd: base, causes: res });
}

// ---------- growth ----------
function readCat(p) {
  const s = relPath(p).toLowerCase();
  if (/(^|\/)(plugins|scrum-team[^/]*)\//.test(s) || s.includes('/.claude') && s.includes('/plugins/')) return 'Read: processo do plugin';
  if (s.includes('.team-project/')) {
    if (/\/plan\/|\/plan\.md$/.test(s)) return 'Read: plano';
    if (/\/delivery\//.test(s) || /delivery\.md$/.test(s)) return 'Read: relatório de entrega';
    if (/\/operator\/|\/verify\/|\.log$/.test(s)) return 'Read: log/relatório de execução';
    return 'Read: outros arquivos de .team-project';
  }
  if (/(^|\/)docs\//.test(s)) return 'Read: docs/ (SDD, specs)';
  if (/(claude|readme)\.md$/.test(s)) return 'Read: README/CLAUDE.md';
  if (/\/temp\/|scratchpad/.test(s)) return 'Read: temporário/scratchpad';
  return 'Read: código-fonte e testes';
}
function cmdCat(c) {
  c = String(c || '').toLowerCase().replace(/\\/g, '/');
  if (c.includes('verify.ps1')) return 'Shell: verify.ps1';
  if (c.includes('scripts/checks')) return 'Shell: conferências do plugin';
  if (/\b(gradle|gradlew|npm|npx|dotnet|jest|vitest|pytest|mvn)\b/.test(c)) return 'Shell: build/teste direto';
  if (/^\s*git\b/.test(c)) return 'Shell: git';
  if (/get-content|select-string|\bcat\b|get-childitem|\bls\b/.test(c)) return 'Shell: leitura/listagem por shell';
  return 'Shell: outros comandos';
}
const size = (x) => x == null ? 0 : typeof x === 'string' ? x.length : Array.isArray(x)
  ? x.reduce((s, i) => s + (i && i.type === 'text' ? (i.text || '').length : i && i.type === 'image' ? 0 : i && 'content' in i ? size(i.content) : JSON.stringify(i).length), 0)
  : JSON.stringify(x).length;
function cmdGrowth() {
  const wantSession = argv.includes('--session');
  const agg = {}, files = {}; let totalP = 0, totalBase = 0, totalG = 0, nAgents = 0;
  findProjectRoot();
  for (const t of transcripts().filter(t => wantSession ? t.kind === 'sessão' : t.kind === 'subagente')) {
    const ev = readJsonl(t.fp);
    const cs = calls(ev).filter(inWindow); if (!cs.length) continue;
    nAgents++;
    const order = new Map(cs.map((c, i) => [c.idx, i + 1]));   // índice do evento → nº da chamada
    const pieces = [], tools = {};
    let pos = 0;
    ev.forEach((o, idx) => {
      if (order.has(idx)) pos = order.get(idx);
      if (o.type === 'assistant' && o.message) {
        for (const b of o.message.content || []) {
          if (b.type === 'text') pieces.push([pos, (b.text || '').length, 'Agente: texto']);
          else if (b.type === 'thinking') pieces.push([pos, (b.thinking || '').length, 'Agente: raciocínio']);
          else if (b.type === 'tool_use') { tools[b.id] = b; pieces.push([pos, size(b.input), 'Chamada: ' + (['Edit', 'Write', 'Agent', 'SendMessage'].includes(b.name) ? b.name : 'outras')]); }
        }
      } else if (o.type === 'user' && o.message) {
        const c = o.message.content;
        if (typeof c === 'string') {
          const cat = pos === 0 ? 'Prompt inicial' : c.includes('<task-notification>') ? 'Mensagens: notificação de agente'
            : /<command-(name|message)>/.test(c) ? 'Mensagens: comando digitado' : o.isMeta ? 'Mensagens: retorno de agente e lembretes' : 'Mensagens: texto do usuário / SendMessage';
          pieces.push([pos, c.length, cat]); return;
        }
        for (const b of c || []) {
          if (b.type !== 'tool_result') continue;
          const tu = tools[b.tool_use_id] || {}, inp = tu.input || {};
          let cat = 'Resultado: ' + (tu.name || '?'), key = null;
          if (tu.name === 'Read') { cat = readCat(inp.file_path); key = relPath(inp.file_path); }
          else if (tu.name === 'PowerShell' || tu.name === 'Bash') cat = cmdCat(inp.command);
          else if (tu.name === 'Grep' || tu.name === 'Glob') cat = 'Busca (Grep/Glob)';
          else if (tu.name === 'Agent' || tu.name === 'SendMessage') cat = 'Resposta de subagente';
          pieces.push([pos, size(b.content), cat, key]);
        }
      } else if (o.type === 'attachment' && o.rendered) pieces.push([pos, size(o.rendered), 'Anexos do harness: ' + ((o.attachment || {}).type || '?')]);
    });
    const N = cs.length, first = cs[0].ctx;
    const growth = cs.reduce((a, c) => a + Math.max(0, c.ctx - first), 0);
    const grow = pieces.filter(p => p[0] >= 1);
    const carried = grow.reduce((a, p) => a + p[1] * Math.max(0, N - p[0]), 0);
    const r = carried ? growth / carried : 0;   // calibra caracteres × chamadas seguintes pelo usage real
    totalP += cs.reduce((a, c) => a + c.ctx, 0); totalBase += first * N;
    for (const [p, ch, cat, key] of grow) {
      const tk = ch * Math.max(0, N - p) * r; totalG += tk;
      const a = agg[cat] = agg[cat] || { n: 0, tok: 0 }; a.n++; a.tok += tk;
      if (key) { const f = files[key] = files[key] || { n: 0, tok: 0, ch: 0 }; f.n++; f.tok += tk; f.ch += ch; }
    }
  }
  console.log(`${wantSession ? 'Sessão principal' : 'Subagentes'}: ${nAgents} transcripts · ${(totalP / M).toFixed(0)} M processados · carga inicial ${pct(totalBase, totalP).trim()} · crescimento ${pct(totalG, totalP).trim()}`);
  console.log('(divisão por fonte ESTIMADA: tamanho do trecho × chamadas seguintes, calibrada pelo usage de cada chamada)\n');
  for (const [k, v] of Object.entries(agg).sort((a, b) => b[1].tok - a[1].tok)) if (v.tok / totalG >= 0.005)
    console.log(`  ${pct(v.tok, totalG)}  ${(v.tok / M).toFixed(1).padStart(6)} M  n=${String(v.n).padStart(5)}  ${k}`);
  console.log('\nArquivos lidos que mais pesam (tokens carregados · leituras · KB por leitura):');
  for (const [k, v] of Object.entries(files).sort((a, b) => b[1].tok - a[1].tok).slice(0, 12))
    console.log(`  ${(v.tok / M).toFixed(1).padStart(5)} M · ${String(v.n).padStart(4)}× · ${(v.ch / v.n / 1024).toFixed(1).padStart(5)} KB  ${k}`);
  Object.assign(out, { processed: totalP, base: totalBase, growth: totalG, sources: agg, files });
}

// ---------- session ----------
function sessionCat(t) {
  const i = t.input || {}, p = String(i.file_path || '').replace(/\\/g, '/').toLowerCase(), c = String(i.command || '').toLowerCase();
  if (t.name === 'Edit' || t.name === 'Write') {
    if (/sprint-backlog\.md$|burndown\.md$/.test(p)) return 'marcador (quadro/burndown)';
    if (/\.active-(task|run|executor|spike)$/.test(p)) return 'marcador .active-*';
    if (/consumption\.md$/.test(p)) return 'consumption.md à mão';
    return 'outra escrita';
  }
  if (t.name === 'PowerShell' || t.name === 'Bash') {
    if (c.includes('consumption.ps1')) return 'consumption.ps1';
    if (c.includes('models.ps1')) return 'models.ps1';
    if (/\.active-(task|run|executor|spike)/.test(c)) return 'marcador .active-*';
    if (/close\.ps1|plan\.ps1|fix\.ps1|verify\.ps1/.test(c)) return 'conferências (close/plan/fix/verify)';
    if (/sprint-backlog|burndown/.test(c)) return 'marcador (quadro/burndown)';
    return 'outro comando';
  }
  return t.name === 'Read' ? 'leitura' : 'ferramenta: ' + t.name;
}
function cmdSession() {
  const agg = {}; let n = 0, tok = 0;
  for (const t of transcripts().filter(t => t.kind === 'sessão')) {
    for (const c of calls(readJsonl(t.fp)).filter(inWindow)) {
      n++; tok += c.ctx;
      const cats = c.tools.length ? [...new Set(c.tools.map(sessionCat))] : ['texto, sem ferramenta (fim de turno)'];
      for (const k of cats) { const a = agg[k] = agg[k] || { n: 0, tok: 0 }; a.n++; a.tok += c.ctx / cats.length; }
    }
  }
  console.log(`Sessão principal: ${n} chamadas · ${(tok / M).toFixed(0)} M tokens · ${n ? (tok / n / 1e3).toFixed(0) : 0} mil por chamada\n`);
  for (const [k, a] of Object.entries(agg).sort((x, y) => y[1].tok - x[1].tok))
    console.log(`  ${String(a.n).padStart(5)} chamadas · ${(a.tok / M).toFixed(1).padStart(6)} M (${pct(a.tok, tok).trim()}) · ${k}`);
  Object.assign(out, { calls: n, tokens: tok, by: agg });
}

// ---------- waits ----------
function cmdWaits() {
  const w = { stakeholder: [], agente: [] }; let forms = 0;
  for (const t of transcripts().filter(t => t.kind === 'sessão')) {
    let lastTs = null, lastTool = null;
    for (const o of readJsonl(t.fp)) {
      const ts = Date.parse(o.timestamp); if (!ts) continue;
      if (o.type === 'assistant' && o.message) {
        for (const b of o.message.content || []) if (b.type === 'tool_use') { lastTool = b.name; if (b.name === 'AskUserQuestion' && ts >= SINCE) forms++; }
        lastTs = ts; continue;
      }
      if (o.type !== 'user' || o.isMeta || !lastTs || ts < SINCE) continue;
      const c = o.message && o.message.content;
      const text = typeof c === 'string' ? c : '';
      const gap = (ts - lastTs) / 60e3;
      if (text.includes('<task-notification>')) w.agente.push(gap);
      else if ((text && !text.startsWith('<system-reminder>') && !text.startsWith('<local-command'))
        || (Array.isArray(c) && lastTool === 'AskUserQuestion' && c.some(b => b.type === 'tool_result'))) w.stakeholder.push(gap);
    }
  }
  const h = (a) => (a.reduce((s, x) => s + x, 0) / 60).toFixed(1);
  const med = (a) => (a.sort((x, y) => x - y)[a.length >> 1] || 0).toFixed(0);
  console.log(`Formulários (AskUserQuestion): ${forms}`);
  console.log(`Sessão parada à espera do stakeholder: ${h(w.stakeholder)} h em ${w.stakeholder.length} esperas · mediana ${med(w.stakeholder)} min`);
  console.log(`Sessão parada à espera de agente:      ${h(w.agente)} h em ${w.agente.length} esperas · mediana ${med(w.agente)} min`);
  console.log('(sessões abertas ao mesmo tempo podem contar a mesma hora duas vezes)');
  Object.assign(out, { forms, waits_min: w });
}

// ---------- activity ----------
// Custo por ATIVIDADE (v3.51), igual para qualquer braço do benchmark, com ou sem o plugin: cada chamada é atribuída à
// atividade das ferramentas que ela usou (a chamada com várias divide o custo por igual). Não muda o comportamento de
// ninguém: lê o transcript depois. Chamada sem ferramenta = raciocínio e relato (o texto que não virou ação).
const isTestPath = (s) => /(^|\/)(test|tests|androidtest|__tests__|spec|specs)\//.test(s) || /(test|tests|spec)\.(kt|kts|java|cs|ts|tsx|js|jsx|py|go)$/.test(s)
  || /\.(test|spec)\.[cm]?[jt]sx?$/.test(s) || /\.scn$/.test(s) || /quality-assurance\/scenarios\//.test(s);
function writeAct(p) {
  const s = relPath(p).toLowerCase();
  if (/\.team-project\/.*\/plan\/|\.team-project\/fixes\/[^/]+\/plan\.md$/.test(s)) return 'plano';
  if (isTestPath(s)) return 'teste';
  if (s.includes('.team-project/') || /(^|\/)work\//.test(s)) return 'registros do processo';
  if (/(^|\/)docs\//.test(s) || /\.(md|txt|adoc|rst)$/.test(s)) return 'documentação';
  return 'código';
}
function shellAct(c) {
  c = String(c || '').toLowerCase().replace(/\\/g, '/');
  if (/\badb\b|emulator|uiautomator|accept\.ps1|playwright|target\.ps1|flaui|screencap/.test(c)) return 'aparelho e cenários';
  if (/verify\.ps1|gate\.ps1|quality\.ps1|\b(gradle|gradlew|npm|npx|dotnet|jest|vitest|pytest|mvn|msbuild|ng)\b/.test(c)) return 'verificação (build, teste, lint)';
  if (/scripts\/checks|records\.ps1|consumption\.ps1|\.active-/.test(c)) return 'orquestração e registros';
  if (/^\s*git\b|[;&|]\s*git\b/.test(c)) return 'versionamento (git)';
  return 'leitura e exploração';
}
function toolAct(t) {
  const i = t.input || {};
  if (['Write', 'Edit', 'NotebookEdit'].includes(t.name)) return writeAct(i.file_path || i.notebook_path);
  if (t.name === 'PowerShell' || t.name === 'Bash') return shellAct(i.command);
  if (t.name === 'Read') return readCat(i.file_path) === 'Read: processo do plugin' ? 'leitura do processo do plugin' : 'leitura e exploração';
  if (['Grep', 'Glob'].includes(t.name)) return 'leitura e exploração';
  if (['Agent', 'SendMessage', 'TaskStop', 'ListAgents', 'Skill', 'AskUserQuestion', 'CronCreate', 'CronDelete', 'TodoWrite'].includes(t.name)) return 'orquestração e registros';
  return 'outros';
}
function cmdActivity() {
  const byRole = argv.includes('--by-role');
  const agg = {}, roles = {}; let total = 0, n = 0;
  findProjectRoot();
  for (const t of transcripts()) {
    for (const c of calls(readJsonl(t.fp)).filter(inWindow)) {
      const x = usd(c) || 0; total += x; n++;
      const acts = c.tools.length ? [...new Set(c.tools.map(toolAct))] : ['raciocínio e relato'];
      for (const k of acts) {
        const a = agg[k] = agg[k] || { n: 0, usd: 0, tok: 0 }; a.n++; a.usd += x / acts.length; a.tok += c.ctx / acts.length;
        if (byRole) { const r = roles[t.role] = roles[t.role] || {}; r[k] = (r[k] || 0) + x / acts.length; }
      }
    }
  }
  console.log(`Custo por atividade: ${n} chamadas · ${money(total).trim()} (a chamada com várias atividades divide o custo por igual)\n`);
  for (const [k, a] of Object.entries(agg).sort((x, y) => y[1].usd - x[1].usd))
    console.log(`  ${k.padEnd(34)} ${String(a.n).padStart(6)} cham · ${money(a.usd)} · ${pct(a.usd, total)}`);
  if (byRole) {
    console.log('\nPor papel (US$):');
    for (const [r, m] of Object.entries(roles).sort((x, y) => Object.values(y[1]).reduce((s, v) => s + v, 0) - Object.values(x[1]).reduce((s, v) => s + v, 0)))
      console.log(`  ${r.padEnd(18)} ` + Object.entries(m).sort((x, y) => y[1] - x[1]).map(([k, v]) => `${k} ${v.toFixed(2)}`).join(' · '));
  }
  Object.assign(out, { total_usd: total, calls: n, activities: agg, roles });
}

// ---------- reads / ops (v3.71.0, M8 do plano de consumo medido) ----------
// Caminho estável para agrupar: o arquivo do plugin pelo caminho dentro dele; o do projeto relativo à raiz, com os números
// de sprint, Task, História, cenário e Correção trocados por marcas; o código-fonte por extensão.
function normPath(p) {
  const s = String(p || '').replace(/\\/g, '/');
  const m = s.match(/\/plugins\/(?:cache\/[^/]+\/[^/]+\/[^/]+|marketplaces\/[^/]+)\/(.*)$/i) || s.match(/scrum-team-plugin\/(.*)$/i);
  if (m) return 'plugin:' + m[1];
  const r = relPath(s);
  if (r === s && /^([a-z]:)?\//i.test(s)) return 'fora:' + path.basename(s);
  if (r.toLowerCase().startsWith('.team-project/'))
    return r.replace(/sprints\/\d+\//, 'sprints/<n>/').replace(/(verify|accept)\/\d+\//, '$1/<n>/').replace(/\b[TF]-\d+[a-z]?(-[\w.-]+)?/g, '<ID>')
      .replace(/\bH-[A-Z0-9]+[\w-]*/g, '<H>').replace(/\bB-\d+/g, '<B>').replace(/\bSC-\d+[\w-]*/g, '<SC>').replace(/\bS\d+\.md$/, 'S<n>.md');
  return 'código:*' + (path.extname(r) || '(sem extensão)');
}
const toolText = (b) => typeof b.content === 'string' ? b.content : Array.isArray(b.content) ? b.content.map(x => (x && x.text) || '').join('') : '';
function toolResults(ev) {
  const res = new Map();
  for (const o of ev) if (o.type === 'user' && o.message && Array.isArray(o.message.content))
    for (const b of o.message.content) if (b.type === 'tool_result') res.set(b.tool_use_id, toolText(b));
  return res;
}
const median = (a) => { const s = [...a].sort((x, y) => x - y); return s.length ? s[s.length >> 1] : 0; };

// Custo de cada leitura (Read) que fica no contexto: o resultado é gravado no cache na chamada seguinte e lido em cada
// chamada depois dela, até o contexto cair à metade (compactação ou limpeza). Tokens pelos caracteres, com a razão
// caracteres/token calibrada nas chamadas que só leram um arquivo (mediana do delta de contexto até a chamada seguinte).
function cmdReads() {
  findProjectRoot();
  const rows = [], calib = [];
  for (const t of transcripts()) {
    const ev = readJsonl(t.fp), cs = calls(ev).filter(inWindow); if (!cs.length) continue;
    const res = toolResults(ev);
    for (let i = 0; i < cs.length; i++) {
      const c = cs[i];
      for (const tu of c.tools) {
        if (tu.name !== 'Read') continue;
        const txt = res.get(tu.id); if (txt == null) continue;
        const chars = txt.length, inp = tu.input || {};
        if (c.tools.length === 1 && i + 1 < cs.length) {
          const d = cs[i + 1].ctx - c.ctx - (c.u.output_tokens || 0);
          if (d > 200 && chars > 2000) calib.push(chars / d);
        }
        let carry = 0, next = null;
        for (let j = i + 1; j < cs.length; j++) { if (cs[j].ctx < cs[j - 1].ctx * 0.5) break; if (!next) next = cs[j]; carry++; }
        rows.push({ role: t.role, file: normPath(inp.file_path), partial: !!(inp.offset || inp.limit), chars, carry, model: c.model,
          ttl1h: !!(next && (next.u.cache_creation || {}).ephemeral_1h_input_tokens > 0) });
      }
    }
  }
  const cpt = calib.length ? median(calib) : 3.3;
  const byFile = {}, byRole = {}; let total = 0;
  for (const r of rows) {
    const p = priceOf(r.model) || [0, 0, 0], tok = r.chars / cpt;
    r.usd = r.carry ? (tok * p[0] * (r.ttl1h ? W1 : W5) + tok * p[1] * (r.carry - 1)) / M : 0;
    total += r.usd;
    const k = `${r.role} · ${r.file}`, f = byFile[k] = byFile[k] || { n: 0, partial: 0, chars: 0, usd: 0 };
    f.n++; f.partial += r.partial ? 1 : 0; f.chars += r.chars; f.usd += r.usd;
    const g = byRole[r.role] = byRole[r.role] || { n: 0, partial: 0, usd: 0 }; g.n++; g.partial += r.partial ? 1 : 0; g.usd += r.usd;
  }
  console.log(`Leituras (Read): ${rows.length} · ${money(total).trim()} enquanto no contexto · ${cpt.toFixed(2)} caracteres/token (calibrado em ${calib.length} leituras)\n`);
  console.log('Por papel:');
  for (const [k, g] of Object.entries(byRole).sort((a, b) => b[1].usd - a[1].usd))
    console.log(`  ${k.padEnd(20)} ${String(g.n).padStart(5)} leituras · ${String(g.partial).padStart(4)} em partes · ${money(g.usd)}`);
  console.log('\nPor papel e arquivo (as que mais custam):');
  for (const [k, f] of Object.entries(byFile).sort((a, b) => b[1].usd - a[1].usd).slice(0, 30))
    console.log(`  ${money(f.usd)} · ${String(f.n).padStart(4)}× (${f.partial} em partes) · ${(f.chars / f.n / 1024).toFixed(1).padStart(5)} KB/leitura · ${k}`);
  Object.assign(out, { chars_per_token: cpt, calib_n: calib.length, total_usd: total, by_role: byRole, by_file: byFile });
}

// Custo por operação e papel (a chamada com várias ferramentas divide o custo por igual) e os contadores que o plano de
// consumo compara a cada sprint: o verify do dev por modo e resultado, o plan.ps1 do Arquiteto por regra reprovada, os
// subcomandos do run.ps1 no executor de Task (e os pares seguidos), e as negações das guardas por papel.
function psKind(cmd) {
  const c = String(cmd || '');
  let m = c.match(/([\w-]+)\.(ps1|mjs|js)\b/); if (m) return m[1] + '.' + m[2];
  m = c.match(/^\s*(?:&\s*)?(git \w+|npx [\w@/.-]+|npm (?:run )?[\w:-]+|adb(?: -s \S+)? \w+|node|Get-Content|Select-String|Get-ChildItem|Test-Path)/i);
  return m ? m[1].replace(/adb -s \S+/, 'adb') : 'outro';
}
function opKey(b) {
  const i = b.input || {};
  if (b.name === 'PowerShell' || b.name === 'Bash') return 'shell ' + psKind(i.command);
  if (b.name === 'Edit' || b.name === 'Write') return b.name + ' ' + normPath(i.file_path);
  if (b.name === 'Read') { const f = normPath(i.file_path); return 'Read ' + (f.startsWith('código:') ? f : f.replace(/\/[^/]*$/, '/…')); }
  if (b.name === 'Grep') { const where = normPath(i.path || projectRoot || '.'); return 'Grep ' + (where.startsWith('plugin:') ? 'plugin' : where.startsWith('.team-project') ? '.team-project' : 'código'); }
  if (b.name === 'Agent') return 'Agent ' + String(i.subagent_type || '').replace(/^team:/, '');
  return b.name;
}
function cmdOps() {
  findProjectRoot();
  const agg = {}, V = {}, PL = { runs: 0, red: 0, perInst: [], keys: {}, rules: {} }, RUN = {}, PAIRS = {}, DENY = {};
  const inc = (o, k, v = 1) => { o[k] = (o[k] || 0) + v; };
  for (const t of transcripts()) {
    const ev = readJsonl(t.fp), cs = calls(ev).filter(inWindow); if (!cs.length) continue;
    const res = toolResults(ev); let planRuns = 0; const seq = [];
    for (const c of cs) {
      const x = usd(c) || 0, r = agg[t.role] = agg[t.role] || {};
      if (!c.tools.length) { const a = r['(sem ferramenta)'] = r['(sem ferramenta)'] || { n: 0, usd: 0 }; a.n++; a.usd += x; continue; }
      const share = x / c.tools.length;
      for (const b of c.tools) {
        const k = opKey(b), a = r[k] = r[k] || { n: 0, usd: 0 }; a.n++; a.usd += share;
        const cmdl = String((b.input || {}).command || ''), o = res.get(b.id) || '';
        const g = o.match(/\[(G\d+)\]/); if (g && /hook error|negad|Deny|\[G\d+\]/i.test(o)) inc(DENY, `${t.role} · ${g[1]}`);
        if (t.role === 'developer' && /verify\.ps1/.test(cmdl)) {
          const mode = (cmdl.match(/-Mode\s+(\w+)/) || [])[1] || '?';
          // pela linha de resumo do verify.ps1 ("verify <modo> <ID> · …"); a mutação e o -Precheck têm resumo próprio: "outro"
          const st = /· RODANDO em processo próprio/.test(o) ? 'rodando' : /: OCUPADO —/.test(o) ? 'ocupado' : /FALHA DE AMBIENTE/.test(o) ? 'ambiente'
            : /· tudo exit 0 ·/.test(o) ? 'verde' : /· \d+ comando\(s\) com falha ·/.test(o) ? 'vermelho' : 'outro';
          const kk = `${mode} · ${st} · ${c.model.replace(/^claude-/, '')}`, v = V[kk] = V[kk] || { n: 0, usd: 0 }; v.n++; v.usd += share;
        }
        if (t.role === 'architect' && /plan\.ps1/.test(cmdl)) {
          PL.runs++; planRuns++;
          const bad = [...o.matchAll(/^\|\s*([^|]+?)\s*\|\s*falhou\s*\|(.*)$/gm)];
          if (bad.length) PL.red++;
          for (const m of bad) { inc(PL.keys, m[1]); for (const rr of m[2].matchAll(/regra\s+(\d+[a-z]?)/gi)) inc(PL.rules, 'regra ' + rr[1]); }
        }
        if (t.role === 'task-runner' && /run\.ps1/.test(cmdl)) { const sub = (cmdl.match(/run\.ps1['"]?\s+(\w+)/) || [])[1] || '?'; inc(RUN, sub); seq.push(sub); }
      }
    }
    if (t.role === 'architect' && planRuns) PL.perInst.push(planRuns);
    for (let i = 1; i < seq.length; i++) inc(PAIRS, seq[i - 1] + '→' + seq[i]);
  }
  for (const [role, r] of Object.entries(agg).sort((a, b) => Object.values(b[1]).reduce((s, v) => s + v.usd, 0) - Object.values(a[1]).reduce((s, v) => s + v.usd, 0))) {
    console.log(`\n== ${role} · ${money(Object.values(r).reduce((s, v) => s + v.usd, 0)).trim()}`);
    for (const [k, a] of Object.entries(r).sort((x, y) => y[1].usd - x[1].usd).slice(0, 12)) console.log(`  ${k.slice(0, 66).padEnd(67)} ${String(a.n).padStart(5)} · ${money(a.usd)}`);
  }
  const top = (o, n = 15) => Object.entries(o).sort((a, b) => b[1] - a[1]).slice(0, n).map(([k, v]) => `${k} ×${v}`).join(' · ') || 'nenhum';
  console.log('\n== verify do dev (modo · resultado · modelo)');
  for (const [k, v] of Object.entries(V).sort((a, b) => b[1].n - a[1].n)) console.log(`  ${k.padEnd(40)} ${String(v.n).padStart(5)} · ${money(v.usd)}`);
  console.log(`\n== plan.ps1 do Arquiteto: ${PL.runs} execuções · ${PL.red} reprovadas · ${PL.perInst.length} instâncias · mediana ${median(PL.perInst)} por instância`);
  console.log(`  linhas reprovadas: ${top(PL.keys)}`);
  console.log(`  regras citadas nelas: ${top(PL.rules)}`);
  console.log(`\n== run.ps1 no executor de Task: ${top(RUN, 20)}`);
  console.log(`  pares seguidos: ${top(PAIRS, 10)}`);
  console.log(`\n== negações das guardas (papel · guarda): ${top(DENY, 20)}`);
  Object.assign(out, { by_role: agg, verify: V, plan: PL, run_subcommands: RUN, run_pairs: PAIRS, denials: DENY });
}

const table = { cost: cmdCost, breaks: cmdBreaks, growth: cmdGrowth, session: cmdSession, waits: cmdWaits, activity: cmdActivity, reads: cmdReads, ops: cmdOps };
if (!table[cmd]) { console.error(`comando desconhecido: ${cmd}`); process.exit(2); }
table[cmd]();
if (JSON_OUT) fs.writeFileSync(JSON_OUT, JSON.stringify(out, null, 1));
