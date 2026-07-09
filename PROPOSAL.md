# Rascunho: proposta de coordenação para Petri Nets no CSLib

Status: **rascunho, não postado ainda**. Formato segue o que `CONTRIBUTING.md`
pede para propor trabalho novo (seção "Proposing a new working group" /
"Before you start: coordination to avoid rework").

Postar em: [Lean Zulip, canal do CSLib](https://leanprover.zulipchat.com/) ou
como issue em [`leanprover/cslib`](https://github.com/leanprover/cslib/issues).

---

**Topic**

Place/Transition nets (P/T nets), o modelo clássico de Petri Nets (Reisig 1985,
Peterson 1981), como uma nova linguagem/formalismo em `Cslib.Languages`, no
mesmo espírito de `Cslib.CCS`.

Definições centrais: `PTNet P T` (rede com lugares `P` e transições `T`,
descrita por pesos de pré/pós-condição), `Enabled`/`fire` (regra de disparo),
`Reachable` (alcançabilidade, definida indutivamente), e uma instância de
`LTS` conectando o disparo de rede ao framework de sistemas de transição
rotulados já existente no CSLib (`PTNet.toLTS`, com prova de que
`PTNet.Reachable` coincide com `LTS.CanReach` sobre essa instância).

Já existe um protótipo funcional, sem `sorry`, buildando contra a revisão
atual (`main`) do CSLib — ver repositório [link a preencher quando o repo
privado existir].

**Execution plan**

1. PR inicial: `Cslib/Languages/PetriNet/{Basic,Semantics}.lean` +
   `CslibTests/PetriNet.lean` — só a definição do modelo, regra de disparo,
   alcançabilidade, e a ponte para `LTS`. Sem teoria comportamental ainda.
2. PRs subsequentes (sujeitos a discussão): invariantes/lugares-limitados
   (safety, boundedness — propriedades padrão da literatura de redes de
   Petri), e possivelmente uma `BehaviouralTheory.lean` no estilo de
   `Cslib.CCS.BehaviouralTheory` se fizer sentido para o domínio.
3. Cada PR roda os checks padrão do CSLib (`checkInitImports`, `mk_all`,
   `shake`, `lint`, `lint-style`) antes de submeter.

**Collaborators**

Trabalho solo até o momento (Luis Henrique Costa Neto), com assistência de
Claude Code para a formalização — será divulgado na descrição do PR conforme
a política de uso de IA do Mathlib/CSLib.

**Perguntas para os mantenedores**

- `Cslib.Languages.PetriNet` é o lugar certo, ou faz mais sentido em
  `Cslib.Foundations.Semantics` por ser mais "framework genérico" do que
  "linguagem" no sentido de CCS/lambda-calculus?
- Já existe algum trabalho em andamento ou discutido sobre redes de Petri que
  eu deveria conhecer antes de seguir? (Busquei issues/PRs com "petri" no
  repositório em 2026-07-09 e não achei nada, mas pode ter ficado de fora da
  busca ou estar em discussão só no Zulip.)
