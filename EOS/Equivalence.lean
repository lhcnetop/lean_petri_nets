/-
Copyright (c) 2026 Luis Henrique Costa Neto, Edward Hermann Haeusler. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Luis Henrique Costa Neto, Edward Hermann Haeusler
-/

module

public import EOS.Semantics
public import PetriNet.Semantics
public import Cslib.Foundations.Semantics.LTS.Bisimulation

/-!
# Equivalence of EOS under reference semantics and P/T nets

This file constructs, for every EOS `E` under reference semantics, an equivalent P/T net
`equivNet E`, and shows that relating an EOS marking to its translation in that net is a
bisimulation between the labelled transition systems they generate, with the same labels on
both sides.

## Main definitions

- `ElemObjSys.Ref.equivNet E`: the equivalent P/T net.
- `ElemObjSys.Ref.toPTMarking`: the translation of EOS markings into markings of that net.

## Main statements

- `ElemObjSys.Ref.equivNet_enabled_iff`: an action is enabled in the EOS iff it is enabled, as a
  transition, in the equivalent net.
- `ElemObjSys.Ref.equivNet_firingResult`: firing commutes with the translation of markings.
- `ElemObjSys.Ref.isBisimulation_stateRel`: the main theorem.
- `ElemObjSys.Ref.toPTMarking_injective`: the translation of markings is injective.

## References

* [R. Valk, *Object Petri Nets: Using the Nets-within-Nets Paradigm*][Valk2004]
-/

@[expose] public section

namespace Cslib.PetriNet.ElemObjSys.Ref

variable {Pob Pbt Tsys Iobj : Type*} {Pobj Tobj : Iobj → Type*}

/-- The places of the equivalent P/T net: one copy of each object place per object net,
the black token places, and the places of all object nets. -/
def Places (Pob Pbt : Type*) {Iobj : Type*} (Pobj : Iobj → Type*) : Type _ :=
  (Pob × Iobj) ⊕ Pbt ⊕ Σ i, Pobj i

/-- The marking of the equivalent P/T net corresponding to an EOS marking. -/
def toPTMarking (m : Marking Pob Pbt Pobj) : PetriNet.Marking (Places Pob Pbt Pobj)
  | .inl (p, i) => m.sys.ob p i
  | .inr (.inl p) => m.sys.bt p
  | .inr (.inr ⟨i, p⟩) => m.obj i p

/-- An EOS marking and a marking of the equivalent P/T net are related iff the latter is
the translation of the former. -/
def StateRel (m : Marking Pob Pbt Pobj) (m' : PetriNet.Marking (Places Pob Pbt Pobj)) : Prop :=
  m' = toPTMarking m

/-- The translation of markings is injective. -/
theorem toPTMarking_injective :
    Function.Injective (toPTMarking : Marking Pob Pbt Pobj → _) := by
  rintro ⟨⟨ob₁, bt₁⟩, obj₁⟩ ⟨⟨ob₂, bt₂⟩, obj₂⟩ h
  have hob : ob₁ = ob₂ := funext fun p => funext fun i => congrFun h (.inl (p, i))
  have hbt : bt₁ = bt₂ := funext fun p => congrFun h (.inr (.inl p))
  have hobj : obj₁ = obj₂ := funext fun i => funext fun p => congrFun h (.inr (.inr ⟨i, p⟩))
  subst hob hbt hobj
  rfl

variable [DecidableEq Iobj] (E : ElemObjSys Pob Pbt Tsys Iobj Pobj Tobj)

/-- The weights of the equivalent net, built from the weights `ws` of the system net and
`wo i` of object net `i` (both extended with `τ`). -/
def equivWeight (ws : Pob ⊕ Pbt → Option Tsys → ℕ)
    (wo : (i : Iobj) → Pobj i → Option (Tobj i) → ℕ) :
    Places Pob Pbt Pobj → ValidAction E → ℕ
  | .inl (p, i), a => if i = a.val.netIdx then ws (.inl p) a.val.tSys else 0
  | .inr (.inl p), a => ws (.inr p) a.val.tSys
  | .inr (.inr ⟨i, p⟩), a =>
    if h : i = a.val.netIdx then wo a.val.netIdx (h ▸ p) a.val.tObj else 0

/-- The equivalent P/T net, whose transitions are the valid actions. -/
def equivNet : WeightedNet (Places Pob Pbt Pobj) (ValidAction E) where
  pre := equivWeight E E.sys.withTau.pre fun i => (E.obj i).withTau.pre
  post := equivWeight E E.sys.withTau.post fun i => (E.obj i).withTau.post

/-- Firing an action in the equivalent net corresponds to firing it in the EOS. -/
theorem equivNet_firingResult (m : Marking Pob Pbt Pobj) (a : ValidAction E) :
    (equivNet E).firingResult (toPTMarking m) a = toPTMarking (a.val.fire E m) := by
  obtain ⟨⟨tSys, j, tObj⟩, ha⟩ := a
  funext p
  rcases p with ⟨p, i⟩ | p | ⟨i, p⟩
  · by_cases h : i = j
    · subst h
      simp [WeightedNet.firingResult, toPTMarking, equivNet, equivWeight, Action.fire,
          SysMarking.proj]
    · simp [WeightedNet.firingResult, toPTMarking, equivNet, equivWeight, Action.fire, h]
  · simp [WeightedNet.firingResult, toPTMarking, equivNet, equivWeight, Action.fire,
      SysMarking.proj]
  · by_cases h : i = j
    · subst h
      simp [WeightedNet.firingResult, toPTMarking, equivNet, equivWeight, Action.fire]
    · simp [WeightedNet.firingResult, toPTMarking, equivNet, equivWeight, Action.fire, h]

/-- An action is enabled in the EOS iff it is enabled, as a transition, in the equivalent
P/T net. -/
theorem equivNet_enabled_iff (m : Marking Pob Pbt Pobj) (a : ValidAction E) :
    (equivNet E).Enabled (toPTMarking m) a ↔ a.val.Enabled E m := by
  obtain ⟨⟨tSys, j, tObj⟩, ha⟩ := a
  constructor
  · intro h
    refine ⟨fun p => ?_, fun p => ?_⟩
    · simpa [toPTMarking, equivNet, equivWeight] using h (.inr (.inr ⟨j, p⟩))
    · rcases p with p | p
      · simpa [toPTMarking, equivNet, equivWeight, SysMarking.proj] using h (.inl (p, j))
      · simpa [toPTMarking, equivNet, equivWeight, SysMarking.proj] using h (.inr (.inl p))
  · rintro ⟨hobj, hsys⟩ p
    rcases p with ⟨p, i⟩ | p | ⟨i, p⟩
    · by_cases h : i = j
      · subst h
        simpa [toPTMarking, equivNet, equivWeight, SysMarking.proj] using hsys (.inl p)
      · simp [toPTMarking, equivNet, equivWeight, h]
    · simpa [toPTMarking, equivNet, equivWeight, SysMarking.proj] using hsys (.inr p)
    · by_cases h : i = j
      · subst h
        simpa [toPTMarking, equivNet, equivWeight] using hobj p
      · simp [toPTMarking, equivNet, equivWeight, h]

/-- **Main theorem.** `StateRel` is a bisimulation between the LTS of the EOS and the LTS
of its equivalent P/T net. -/
theorem isBisimulation_stateRel :
    LTS.IsBisimulation (toLTS E) (equivNet E).markingLTS StateRel := by
  intro m m' hrel a
  subst hrel
  constructor
  · rintro n ⟨hen, rfl⟩
    refine ⟨toPTMarking (a.val.fire E m), ⟨?_, fun p => ?_⟩, rfl⟩
    · exact (equivNet_enabled_iff E m a).mpr hen
    · rw [equivNet_firingResult E m a]
  · rintro n' hfires
    refine ⟨a.val.fire E m, ⟨(equivNet_enabled_iff E m a).mp hfires.1, rfl⟩, ?_⟩
    rw [StateRel, hfires.eq_firingResult, equivNet_firingResult E m a]

end Cslib.PetriNet.ElemObjSys.Ref
