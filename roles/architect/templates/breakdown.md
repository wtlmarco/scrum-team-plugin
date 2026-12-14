# Template — Quebra em Tasks e fichas (`breakdown/S<n>.md`)

Salvo em `.team-project/architect/breakdown/S<n>.md` — um arquivo por sprint, uma seção por História, **gravada a cada História concluída** no passo 4 da Planning (v3.49 · R5). Dono: Arquiteto. A sessão transcreve as Tasks para o Sprint Backlog a partir daqui.

**A ficha (v3.53, `note.md` item 8)** é a seção de cada Task que o Arquiteto já escreve aqui ao quebrar a História: o que o plano vai precisar ler. No `sprint run`, o `run.ps1 next` recorta a ficha da Task (mais as decisões comuns da História) em `sprints/<n>/handoff/<T-ID>-ficha.md`, e um Arquiteto novo escreve o plano a partir do recorte — as fichas que leem o mesmo código e as mesmas fontes vão num grupo só (`<T-ID>-grupo.md`, v3.76.0), por isso a ficha aponta faixas e seções, não o arquivo inteiro sem necessidade ([`implementation-plan.md`](implementation-plan.md) regras 25 e 28). Sem ficha, o `run.ps1 next` pede antes as fichas que faltam ao Arquiteto, numa instância curta e sem plano (v3.67.11); só se ele voltar sem elas a História é planejada numa instância só, como antes. **A ficha mora aqui, no breakdown do sprint** (`S<n>.md`; um `S<n>-<tema>.md` ao lado também é lido, depois dele): a Task retomada de outro sprint tem a ficha copiada para cá, com as faixas conferidas no código de hoje — "fichas do S7 mantidas" não vale, o run lê só este arquivo.

**A ficha vira a pasta do plano (v3.60.0).** O `run.ps1 next` **copia para o recorte** os trechos que a ficha aponta — as faixas de **Código a ler:** e as seções de **Fontes:**, com o número da linha — e junta o guia de escrita do plano. O Arquiteto do plano lê esse arquivo uma vez e escreve; antes, ele refazia a busca que eu já tinha feito aqui (no projeto piloto, S6: ~40 chamadas por plano antes de escrever, 84 % do custo). Por isso a faixa precisa ser a que o plano usa: **aponto o trecho que eu li para decidir a quebra**, não só o arquivo.

```markdown
# Quebra em Tasks — Sprint <n>

## Shared parts — sprint <n>
**Shared parts:** nenhuma | 
- `<peça: componente, serviço, estilo, política>` — <o que é> · nasce em T-<nnn> · usada por T-<nnn>, T-<nnn>

## H-<nnn> <título da História>

| Task | Título | Depende de | Critério de pronto | Cenários |
|---|---|---|---|---|
| T-<nnn> | <título> | — \| T-<nnn> | <o que fecha a Task> | SC-<nnn> |

### Decisões comuns — H-<nnn>
- `<nome literal>` — <o que é: tabela, campo, rota, evento, chave> · T-<nnn>, T-<nnn>

### Ficha T-<nnn> — <título>
**Código a ler:**
- `<caminho>:<a>-<b>` — <por que: assinatura a usar, padrão a espelhar, invariante> *(mais faixas do mesmo arquivo na linha: `:<c>-<d>`)*

**Fontes:** `docs/sdd/<documento>.md` §<n> · `standards/<arquivo>.md` §<n> · `.team-project/user-experience/screens/<tela>.md` §<n>–§<m>
**Nomes comuns:** `<nome literal>`, `<nome literal>`
**Arquivos previstos:** <n>
**Série:** <receita em uma frase> — <arquivos ou o glob> (<n>) · critério: `<comando>` *(só a mesma mudança mecânica em vários arquivos; sem série, a linha não entra)*
**Comandos implicados:** nenhum | `<comando>` — <por quê> *(instalação, dependência nova, sync de plataforma: o que a Task exige e o run não libera sozinho)*
```

## Regras da ficha

1. **Aponta, nunca reescreve.** Caminho e seção; nada de parafrasear regra do SDD ou do `standards/` — a ficha que reescreve vira uma terceira fonte da verdade.
2. **Código a ler:** só arquivo que **já existe**, um por linha, entre crases e o porquê, **com a faixa que o plano usa** (v3.60.0): `caminho:a-b` — a assinatura, o padrão a espelhar, o teste a estender, o trecho que muda. Mais faixas do mesmo arquivo vão na mesma linha (`:c-d`, `:e`). `caminho:linha` sozinho copia 40 linhas a partir de 5 antes dela; `caminho` sem linha copia o arquivo inteiro só até 150 linhas. Faixa que passa do fim do arquivo é corrigida antes do plano, como caminho que não existe. **A linha é a do código de hoje, na Planning** — as Tasks das Histórias anteriores vão mudar o arquivo antes do plano desta: o `run.ps1 next` traduz a faixa pelo `git diff` desde o último commit antes do início do sprint (ou desde a correção da ficha), copia o trecho no lugar novo e anota o deslocamento; se o próprio trecho mudou, copia o de hoje com ⚠ para o plano conferir. Não reescreva faixas à mão no meio do sprint. O plano lê os trechos e o que mais precisar — o que for além vai na linha `**Li além da ficha:**` do plano (é como se mede a ficha).
3. **Fontes:** as seções do SDD, dos standards e a especificação de tela que valem para a Task, com a seção: `§2.5`, `§2–§7` (da 2 ao fim da 7) ou `§"<texto do título>"`. **História de evolução (Origem `A-<nnn>`, v3.67.0):** o SDD só muda na Task do SDD, no fim da História — a ficha cita também a História congelada (`.team-project/sprints/<n>/stories/H-<nnn>.md`) e, se estrutural, o Delta técnico (`.team-project/architect/deltas/A-<nnn>.md`), que dizem o que o SDD ainda não diz. A **Task do SDD** (Trilha `sdd`) não tem ficha: quem a executa é a consolidação dos documentos vivos. O `run.ps1 next` copia a seção pelo título do markdown; sem §, o documento inteiro só até 150 linhas. `standards/…` resolve no plugin; o resto, na raiz do projeto.
4. **Decisões comuns, uma vez por História:** todo nome que mais de uma Task usa (tabela, campo, rota, evento) nasce aqui, com a grafia final. Cada ficha lista em `**Nomes comuns:**` os que a Task usa; o `plan.ps1` confere que o plano os usa literalmente e que todo caminho da ficha existe.
5. **Dependência é a do quadro** (coluna "Depende de"): o Arquiteto da Task recebe o plano já gravado da Task de que ela depende, e o `run.ps1 next` planeja primeiro a Task cujas dependências já têm plano.
6. **Curta:** até ~25 linhas por ficha. Ficha que cresce está fazendo o plano — o desenho é do plano. A ficha continua curta mesmo com os trechos: quem copia é o script, a ficha só aponta a faixa. Os trechos de uma Task somam até 60 KB no recorte; o que passa fica como nota, para o plano ler no trecho.
7. **Arquivos previstos (v3.53.2): até 6 por Task.** Quantos arquivos a Task deve mudar, produção e teste somados. Acima de 6, **divido a Task aqui**, na quebra (R2), dentro da mesma História: o custo do plano cresce mais rápido que a Task (no projeto piloto, sprint 5: 6 arquivos ≈ US$ 2,5; 9 ≈ US$ 4,7; 12 ≈ US$ 8,7, cada chamada relendo uma conversa maior). Se escapar, o `run.ps1 next` não chama o Arquiteto do plano: pede a divisão primeiro. **O teto conta receitas (v3.77.0):** a **Série:** com critério conta 1, mais os arquivos fora dela (regra 12). O `plan.ps1` mostra o previsto × o do plano, para a retrospectiva calibrar a estimativa.
8. **Caminho com pasta, a partir da raiz** (`.team-project/user-experience/screens/x.md`, não `x.md`). O `run.ps1 next` confere os caminhos da ficha **antes** de chamar o Arquiteto do plano e, se algum não existe, pede a correção numa instância curta. Em **Fontes:**, só é caminho o termo com pasta ou extensão — nome de classe entre crases não é conferido.
9. **Shared parts (v3.66.0, R36 · `standards/implementation-principles.md` §4.6):** a peça que duas ou mais Tasks do sprint tocam igual (o mesmo componente, o mesmo estilo, a mesma política) nasce **numa** Task, a primeira da ordem de construção; as outras dependem dela no quadro e citam no plano `reuses:` com a Task de origem. Sem peça comum, `**Shared parts:** nenhuma`. No sprint 7 do projeto piloto, a lua do semeio "igual à do Geral" e o card do Geral eram a mesma peça em duas Tasks, sem lugar para dizer.
10. **Comandos implicados (v3.66.0):** o comando que a Task exige e que o run não libera sozinho — instalar uma dependência, o sync da plataforma depois dela — vai na ficha, com o porquê. O ③ o apresenta ao stakeholder junto com a Task (é ação externa: dependência nova), e a aprovação dele vira `impasse.ps1 close -Allow "<comando>"` — a sessão o roda em nome da decisão, antes da construção, e o que o run libera por prefixo vai a `runCommands`. No sprint 7 do projeto piloto, o plugin de teclado aprovado no ③ ainda gerou duas perguntas: liberar o `npx cap sync` e rodar o `npm install`.
11. **As medidas vêm no recorte (v3.69.1, régua de qualidade).** O `run.ps1 next` acrescenta ao recorte a seção **Medidas — régua de qualidade**: para cada arquivo da ficha, as linhas contra o limite, a maior complexidade, o módulo do 03 §Módulos, as dependências do módulo e o débito registrado (`DT-<nnn>`), mais a pasta de cada módulo. A ficha não copia número nenhum — quem mede é o script, na hora do recorte. Arquivo acima do limite que a Task vai mexer pede, já na quebra, uma das saídas da regra 38 do plano (`split:`, `split-by: T-<nnn>` ou `debt: DT-<nnn>`); se a saída for outra Task que divide o arquivo, ela entra aqui, antes, e no Depende de.
12. **Série (v3.77.0): a mesma mudança em vários arquivos é uma Task só.** Quando a Task aplica a mesma receita mecânica a vários arquivos, com o mesmo critério de pronto (mover sem mudar o corpo, trocar a mesma chamada, a mesma porta por entidade), escrevo `**Série:** <receita> — <arquivos ou o glob> (<n>) · critério: \`<comando>\``, e não divido a Task pelo teto de 6: a série conta 1, e **Arquivos previstos:** continua com o total. Sem critério que um comando confere (teste que compara, contagem, diff vazio fora do padrão), não é série. Teto da série: `guards.json` → `quality.seriesMax` (padrão 30); acima dele, divido a série em duas Tasks ou faço dela um **Comandos implicados:** (o script que aplica a receita). O que tem decisão própria por arquivo não é série. No projeto piloto, sprint 9: 24 migrações movidas pela mesma receita viraram 5 Tasks, cada uma pagando de novo o plano, o dev, o verify e o fechamento.
