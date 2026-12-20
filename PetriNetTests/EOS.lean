/-
Copyright (c) 2026 Luis Henrique Costa Neto. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Luis Henrique Costa Neto
-/
import EOS.Equivalence

/-!
# Tests for EOS under reference semantics

`syncEOS` has one object place and one object net with a single place; the system net
transition `t̂` and the object net transition `t` both consume and produce one token, and
`(t̂, t)` is in the interaction relation.
-/

namespace CslibTests

open Cslib PetriNet EOS

def syncEOS : EOS 1 where
  Pob := Unit
  Pbt := Empty
  Tsys := Unit
  sys := ⟨fun _ _ => 1, fun _ _ => 1⟩
  Pobj _ := Unit
  Tobj _ := Unit
  obj _ := ⟨fun _ _ => 1, fun _ _ => 1⟩
  rho := {((), ⟨0, ()⟩)}

/-- The synchronised action `(t̂, 0, t)`. -/
def syncAction : syncEOS.Action := ⟨some (), 0, some ()⟩

/-- The autonomous action `(τ, 0, t)`: object net `0` fires `t` on its own. -/
def autoAction : syncEOS.Action := ⟨none, 0, some ()⟩

theorem syncAction_valid : syncAction.Valid := Set.mem_singleton _

/-- One reference to object net `0` in the object place, one token in the object net. -/
def syncMarking : syncEOS.Marking :=
  ⟨⟨fun _ _ => 1, Empty.elim⟩, fun _ _ => 1⟩

theorem syncAction_enabled : syncAction.Enabled syncMarking := by
  refine ⟨fun _ => ?_, fun p => ?_⟩
  · simp [WeightedNet.withTau, syncAction, syncEOS, syncMarking]
  · rcases p with _ | ⟨⟨⟩⟩
    simp [WeightedNet.withTau, SysMarking.proj, syncAction, syncEOS, syncMarking]

/-- The synchronised action is a step of the EOS. -/
theorem syncStep : syncEOS.toLTS.Tr syncMarking ⟨syncAction, syncAction_valid⟩
    (syncAction.fire syncMarking) :=
  ⟨syncAction_enabled, rfl⟩

-- The bisimulation yields the matching step of the equivalent P/T net.
example : ∃ n, syncEOS.equivNet.markingLTS.Tr (syncEOS.toPTMarking syncMarking)
    ⟨syncAction, syncAction_valid⟩ n :=
  let ⟨n, h, _⟩ := (syncEOS.isBisimulation_stateRel rfl _).1 _ syncStep
  ⟨n, h⟩

-- An action with `τ` is always valid, and here it is enabled.
example : autoAction.Valid := trivial

example : autoAction.Enabled syncMarking := by
  refine ⟨fun _ => ?_, fun _ => ?_⟩ <;>
    simp [WeightedNet.withTau, autoAction, syncEOS, syncMarking]

-- Without the interaction pair, the synchronised action is not valid.
example : ¬ (⟨some (), 0, some ()⟩ : ({ syncEOS with rho := ∅ } : EOS 1).Action).Valid :=
  Set.notMem_empty _

end CslibTests
