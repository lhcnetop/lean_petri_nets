# lean-petri-nets

A Lean 4 formalization of Place/Transition Nets (Petri nets), developed as a
prototype for a future contribution to [CSLib](https://github.com/leanprover/cslib).

This is not a fork of CSLib: it is a separate package that depends on it via Lake,
so that it can be developed and tested against the actual library tree before the
content is moved into a real fork. See [`CSLIB_CONTRIBUTION.md`](./CSLIB_CONTRIBUTION.md)
for the compliance checklist and [`PROPOSAL.md`](./PROPOSAL.md) for the draft
coordination proposal to the CSLib maintainers.

## Contents

- `PetriNet/Basic.lean` — `Marking`, `PTNet`, `Enabled`, `fire`, `Reachable`.
- `PetriNet/Semantics.lean` — `PTNet.toLTS`, connecting P/T nets to CSLib's `LTS`
  framework, with a proof that `Reachable` coincides with `LTS.CanReach`.
- `PetriNetTests/PetriNet.lean` — concrete tests (`loopNet`, `transferNet`).
- `EOS/Basic.lean`, `EOS/Equivalence.lean` — formalization of the equivalence
  (bisimulation) between Elementary Object Systems under reference semantics and
  P/T nets, from Chapter 4 of the author's master's dissertation, built on
  `Cslib.PetriNet.PTNet`. The main theorem is `Dissertation.eos_bisimulation`.
  This part is **out of the scope of the PR** planned for CSLib (which covers only
  `PetriNet/` and `PetriNetTests/`; see `CSLIB_CONTRIBUTION.md`).

No `sorry`. Clean build against `cslib` at revision `main`.

## Build

```
lake build PetriNet PetriNetTests EOS
```

## Status

Working prototype, prior to coordination with the CSLib maintainers (see
`PROPOSAL.md`). No PR has been opened yet.
