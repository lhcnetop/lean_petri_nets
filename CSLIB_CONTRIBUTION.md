# Rumo a uma contribuição no CSLib: status e checklist

Este repositório é um **pacote de staging**, não um fork do CSLib. Ele depende do
`cslib` via Lake (`[[require]] name = "cslib"`) só para poder desenvolver e testar
`PetriNet/` contra a árvore real da lib. Quando o conteúdo estiver maduro, os
arquivos serão fisicamente movidos para dentro de um fork de
[`leanprover/cslib`](https://github.com/leanprover/cslib), não copiados/colados
como PR a partir daqui.

Fonte de verdade consultada: `CONTRIBUTING.md` vendorizado em
`.lake/packages/cslib/CONTRIBUTING.md` (revisão `main` no momento em que isso foi
escrito — pode ter mudado, revalidar antes do PR).

## Onde isso deveria morar no CSLib

Petri Nets está listado no `CONTRIBUTING.md` como área bem-vinda, junto de CCS e
pi-calculus, sob "Programming Languages, Models of Computation and Interaction".
CCS é o precedente mais próximo e vive em `Cslib/Languages/CCS/` com
`Basic.lean` (sintaxe/definições) + `Semantics.lean` (instância de `LTS`) +
`BehaviouralTheory.lean` (equivalências).

Proposta de destino final:

```
Cslib/Languages/PetriNet/Basic.lean       (nosso PetriNet/Basic.lean)
Cslib/Languages/PetriNet/Semantics.lean   (nosso PetriNet/Semantics.lean)
CslibTests/PetriNet.lean                  (nosso PetriNetTests/PetriNet.lean)
```

Namespace: `Cslib.PetriNet` (mesmo padrão de `Cslib.CCS`), com `PTNet`
aninhado dentro para permitir a notação de ponto (`N.Enabled`, `N.fire`, etc.).
Já aplicamos essa convenção no código local — a migração deveria ser
essencialmente um `mv`, não uma reescrita.

## Convenções já aplicadas localmente

- [x] Header de copyright + `Authors:` em todo arquivo `.lean`.
- [x] `module` / `public import` / `@[expose] public section` nos arquivos de
      biblioteca (`PetriNet/Basic.lean`, `PetriNet/Semantics.lean`) — confirmado
      que é o padrão em 158/160 arquivos do CSLib real, não opcional.
- [x] Arquivo de teste usa `import` simples (não `module`), como os arquivos
      reais em `CslibTests/`.
- [x] `namespace Cslib.PetriNet` (não `namespace Cslib` genérico) — bate com
      `Cslib.CCS`, `Cslib.LTS` etc.
- [x] Docstring em todo `def`/`theorem`/`structure` público.
- [x] Módulo doc (`/-!  # Título ... ## Main definitions ... ## References -/`)
      no topo de cada arquivo de biblioteca.
- [x] `@[ext]` na `structure PTNet`.
- [x] Zero `sorry`.
- [x] `LICENSE` (Apache 2.0, copiado do CSLib real).

## Pendente — só executável de dentro de um fork real do CSLib

As ferramentas abaixo são scripts/execuções do **próprio pacote `cslib`**
(`lean_exe` no lakefile dele) — não fazem sentido rodados aqui, porque olham
para o import graph do módulo raiz `Cslib` especificamente, não para um pacote
dependente como este. Confirmado lendo `.lake/packages/cslib/scripts/CheckInitImports.lean`.

- [ ] `lake exe checkInitImports` — verifica que todo módulo sob `Cslib.*`
      importa `Cslib.Init` transitivamente. Nossos arquivos já importam
      `Cslib.Init` (diretamente em `Basic.lean`, transitivamente em
      `Semantics.lean`), mas isso só é *verificável de verdade* uma vez que os
      arquivos estejam fisicamente sob `Cslib/`.
- [ ] `lake exe mk_all` — regenera `Cslib.lean` incluindo os novos arquivos.
- [ ] `lake shake --add-public --keep-implied --keep-prefix` — minimiza imports.
- [ ] `lake lint` / `#lint` (linters de ambiente, herdados de Batteries/Mathlib).
- [ ] `lake exe lint-style` (`--fix` corrige automaticamente) — linter de texto/estilo.
- [ ] `lake test` — hoje só valida via `lake build PetriNet PetriNetTests` neste
      pacote; o real usa `testDriver = "CslibTests"` no lakefile do CSLib.

**Não pule esta etapa por parecer redundante** — já achamos um bug real (`def`
vs `abbrev` em `Enabled` quebrando `Decidable` nos testes) e uma colisão real de
nome de `lean_lib` (nosso `CslibTests` local colidindo com o `CslibTests` do
próprio pacote `cslib` como dependência) só rodando o build aqui. É plausível
que o linter/shake real encontrem mais coisas.

## Antes de abrir o PR

- [ ] **Coordenar primeiro.** `CONTRIBUTING.md` pede explicitamente discussão
      prévia (Zulip ou issue) para "novos frameworks fundacionais" antes de
      investir em um PR completo — `PTNet` se qualifica. Rascunho em
      [`PROPOSAL.md`](./PROPOSAL.md), ainda não postado.
- [ ] Verificar se já não existe issue/PR sobre Petri Nets no CSLib — checado
      via `gh issue/pr list --repo leanprover/cslib --search "petri"` em
      2026-07-09: nada encontrado.
- [ ] Título do PR com prefixo obrigatório: `feat: ...` (ou `fix`, `doc`,
      `style`, `refactor`, `test`, `chore`, `perf`).
- [ ] **Divulgação de uso de IA na descrição do PR — obrigatório** (política do
      Mathlib, referenciada no `CONTRIBUTING.md` do CSLib). Rascunho:

  > This PR was developed with assistance from Claude Code (Anthropic,
  > Claude Sonnet models). Claude Code was used to draft the initial `PTNet`/`LTS`
  > formalization, to review and fix a definitional-transparency bug
  > (`Enabled` needed to be `abbrev`, not `def`, for `Decidable` instance
  > synthesis in `decide`-based tests), to add the `toLTS_deterministic` and
  > `reachable_iff_canReach` results connecting `PTNet.Reachable` to CSLib's
  > `LTS.CanReach`, and to restructure the files to match CSLib's `module`/
  > `public import` convention. All Lean code was compiled and reviewed by a
  > human (Luis Henrique Costa Neto) before inclusion.

## Decisões em aberto (não são minhas de tomar sozinho)

- Vale adicionar `BehaviouralTheory.lean` (equivalências específicas de redes,
  ex.: bisimulação preservada por certas transformações) antes do primeiro PR,
  ou o PR inicial fica só com `Basic`/`Semantics` (definição + conexão a `LTS`,
  sem teoria comportamental)?
- Vale propor "safety"/"boundedness"/invariantes de lugar (comuns na literatura
  de redes de Petri) como próximo passo dentro do mesmo working group, ou isso
  é conversa pra depois da coordenação inicial?
