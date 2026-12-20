# lean-petri-nets

A Lean 4 formalization of Elementary Object Systems (EOS, Valk's object nets)
and of their equivalence with Place/Transition nets, built on
[CSLib](https://github.com/leanprover/cslib)'s labelled transition systems.

The main result, from Chapter 4 of the author's master's dissertation, is that an
EOS under reference semantics is bisimilar to its flattened P/T net
(`Dissertation.eos_bisimulation`, stated with `Cslib.LTS.IsBisimulation`).

## Contents

- `EOS/Basic.lean` — EOS definitions, valid actions (interaction relation `rho`),
  enabling and firing rules, the induced `LTS`, the flattened P/T net
  `eosEquivNet` and the marking translation `eosToPTMarking`.
- `EOS/Equivalence.lean` — enabling and firing correspondence lemmas and the
  proof of `eos_bisimulation`.
- `PetriNet/Basic.lean`, `PetriNet/Semantics.lean` — a minimal P/T net core
  (`Marking`, `WeightedNet`, `Enabled`, `firingResult`, `Fires`, `ReachableInd`,
  `WeightedNet.markingLTS`) used by the
  EOS part.
- `PetriNetTests/PetriNet.lean` — small concrete tests for the P/T net core.

No `sorry`.

## Build

```
lake build PetriNet PetriNetTests EOS
```

## Relation to CSLib

A more complete P/T net library, including a verified Karp–Miller algorithm, is
being developed by Franck Cassez
([franck44/petri-nets-lean4](https://github.com/franck44/petri-nets-lean4)) and
discussed on the CSLib Zulip. The P/T net core here is minimal and is not intended
as a competing contribution; the plan is to port the EOS part onto the P/T net
definitions that land in CSLib.

## AI assistance

This development was written with assistance from Claude Code (Anthropic). All Lean
code was compiled and reviewed by the author.

## License

Apache 2.0, see [LICENSE](LICENSE).
