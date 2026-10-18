# Draft: coordination proposal for Petri nets in CSLib

Status: **draft, not posted yet**. The format follows what `CONTRIBUTING.md`
asks for when proposing new work (sections "Proposing a new working group" /
"Before you start: coordination to avoid rework").

Post to: [Lean Zulip, CSLib channel](https://leanprover.zulipchat.com/) or
as an issue in [`leanprover/cslib`](https://github.com/leanprover/cslib/issues).

---

**Topic**

Place/Transition nets (P/T nets), the classical Petri net model (Reisig 1985,
Peterson 1981), as a new language/formalism in `Cslib.Languages`, in the
same spirit as `Cslib.CCS`.

Core definitions: `PTNet P T` (a net with places `P` and transitions `T`,
described by pre-/post-condition weights), `Enabled`/`fire` (the firing rule),
`Reachable` (reachability, defined inductively), and an `LTS` instance
connecting net firing to the labelled transition system framework already in
CSLib (`PTNet.toLTS`, with a proof that `PTNet.Reachable` coincides with
`LTS.CanReach` on this instance).

A working prototype already exists, with no `sorry`, building against the
current (`main`) revision of CSLib — see repository [link to be filled in].

**Execution plan**

1. Initial PR: `Cslib/Languages/PetriNet/{Basic,Semantics}.lean` +
   `CslibTests/PetriNet.lean` — only the model definition, firing rule,
   reachability, and the bridge to `LTS`. No behavioural theory yet.
2. Subsequent PRs (subject to discussion): invariants/bounded places
   (safety, boundedness — standard properties in the Petri net
   literature), and possibly a `BehaviouralTheory.lean` in the style of
   `Cslib.CCS.BehaviouralTheory` if it makes sense for the domain.
3. Each PR runs the standard CSLib checks (`checkInitImports`, `mk_all`,
   `shake`, `lint`, `lint-style`) before submission.

**Collaborators**

Solo work so far (Luis Henrique Costa Neto), with assistance from
Claude Code for the formalization — this will be disclosed in the PR description
in accordance with the Mathlib/CSLib AI usage policy.

**Questions for the maintainers**

- Is `Cslib.Languages.PetriNet` the right place, or does it make more sense in
  `Cslib.Foundations.Semantics`, being more of a "generic framework" than a
  "language" in the sense of CCS/lambda calculus?
- Is there any ongoing or previously discussed work on Petri nets that I
  should be aware of before going further? (I searched issues/PRs for "petri" in
  the repository on 2026-07-09 and found nothing, but something may have been
  missed by the search or be discussed only on Zulip.)
