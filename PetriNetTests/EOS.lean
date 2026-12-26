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

open Cslib PetriNet ElemObjSys.Ref

def syncEOS : ElemObjSys Unit Empty Unit (Fin 1) (fun _ => Unit) (fun _ => Unit) where
  sys := ⟨fun _ _ => 1, fun _ _ => 1⟩
  obj _ := ⟨fun _ _ => 1, fun _ _ => 1⟩
  rho := {((), ⟨0, ()⟩)}

/-- The actions of `syncEOS`. -/
abbrev SyncAction := Action Unit (fun _ : Fin 1 => Unit)

/-- The synchronised action `(t̂, 0, t)`. -/
def syncAction : SyncAction := ⟨some (), 0, some ()⟩

theorem syncAction_valid : syncAction.Valid syncEOS := Set.mem_singleton _

/-- One reference to object net `0` in the object place, one token in the object net. -/
def syncMarking : Marking Unit Empty (fun _ : Fin 1 => Unit) :=
  ⟨⟨fun _ _ => 1, Empty.elim⟩, fun _ _ => 1⟩

theorem syncAction_enabled : syncAction.Enabled syncEOS syncMarking := by
  refine ⟨fun _ => ?_, fun p => ?_⟩
  · simp [WeightedNet.withTau, syncAction, syncEOS, syncMarking]
  · rcases p with _ | ⟨⟨⟩⟩
    exact le_rfl

/-- The synchronised action is a step of the EOS. -/
theorem syncStep : (toLTS syncEOS).Tr syncMarking ⟨syncAction, syncAction_valid⟩
    (syncAction.fire syncEOS syncMarking) :=
  ⟨syncAction_enabled, rfl⟩

-- The bisimulation yields the matching step of the equivalent P/T net.
example : ∃ n, (equivNet syncEOS).markingLTS.Tr (toPTMarking syncMarking)
    ⟨syncAction, syncAction_valid⟩ n :=
  let ⟨n, h, _⟩ := (isBisimulation_stateRel syncEOS rfl _).1 _ syncStep
  ⟨n, h⟩

-- The object transition interacts, so it cannot fire on its own.
example : ¬ (⟨none, 0, some ()⟩ : SyncAction).Valid syncEOS :=
  fun h => h () (Set.mem_singleton _)

-- The empty action is not valid.
example : ¬ (⟨none, 0, none⟩ : SyncAction).Valid syncEOS := id

-- Without the interaction pair, the synchronised action is not valid.
example : ¬ (⟨some (), 0, some ()⟩ : SyncAction).Valid { syncEOS with rho := ∅ } :=
  Set.notMem_empty _

-- Without the interaction pair, the object transition can fire on its own.
example : (⟨none, 0, some ()⟩ : SyncAction).Valid { syncEOS with rho := ∅ } :=
  fun _ => Set.notMem_empty _

end CslibTests
