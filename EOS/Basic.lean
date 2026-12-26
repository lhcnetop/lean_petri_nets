/-
Copyright (c) 2026 Luis Henrique Costa Neto, Edward Hermann Haeusler. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Luis Henrique Costa Neto, Edward Hermann Haeusler
-/

module

public import PetriNet.Basic

/-!
# Elementary Object Systems (EOS) under reference semantics

An Elementary Object System consists of a system net whose tokens are either black tokens or
references to object nets, each object net being a P/T net. This file defines the structure of
an EOS and, under reference semantics, its markings, actions, and enabling and firing rules.

## Main definitions

- `ElemObjSys`: an EOS whose object nets are indexed by `Iobj`; the system net and the object
  nets are `WeightedNet`s.
- `ElemObjSys.Ref.Marking`: a marking `(R, M)` under reference semantics.
- `ElemObjSys.Ref.Action`, `ElemObjSys.Ref.Action.Valid`, `ElemObjSys.Ref.Action.Enabled`,
  `ElemObjSys.Ref.Action.fire`: actions, their enabling and firing rules.

## References

* [R. Valk, *Object Petri Nets: Using the Nets-within-Nets Paradigm*][Valk2004]
-/

@[expose] public section

namespace Cslib.PetriNet

/-- `N` extended with the empty transition `τ`, represented by `none`: it is always enabled
and moves no tokens. -/
def WeightedNet.withTau {P T : Type*} (N : WeightedNet P T) : WeightedNet P (Option T) where
  pre p t := t.elim 0 (N.pre p)
  post p t := t.elim 0 (N.post p)

/-- An Elementary Object System: a system net whose places are object places `Pob` and black
token places `Pbt`, object nets indexed by `Iobj`, and an interaction relation. -/
structure ElemObjSys (Pob Pbt Tsys Iobj : Type*) (Pobj Tobj : Iobj → Type*) where
  /-- The system net. -/
  sys : WeightedNet (Pob ⊕ Pbt) Tsys
  /-- The object net `i`. -/
  obj : (i : Iobj) → WeightedNet (Pobj i) (Tobj i)
  /-- The interaction relation: synchronised pairs of system and object net transitions. -/
  rho : Set (Tsys × Σ i, Tobj i)

namespace ElemObjSys.Ref

variable {Pob Pbt Tsys Iobj : Type*} {Pobj Tobj : Iobj → Type*}

/-- A marking of the system net under reference semantics: each object place holds a
multiset of object net indices, each black token place a number of tokens. -/
structure SysMarking (Pob Pbt Iobj : Type*) where
  /-- Object tokens: the number of references to object net `i` in object place `p`. -/
  ob : Pob → Iobj → ℕ
  /-- Black tokens. -/
  bt : Pbt → ℕ

/-- A marking `(R, M)` of an EOS: the system net marking `R` and one marking per
object net. -/
structure Marking (Pob Pbt : Type*) {Iobj : Type*} (Pobj : Iobj → Type*) where
  /-- The system net marking `R`. -/
  sys : SysMarking Pob Pbt Iobj
  /-- The marking `M i` of the object net `i`. -/
  obj : (i : Iobj) → PetriNet.Marking (Pobj i)

/-- The system net marking as seen by object net `j`: object places count only the
references to `j`. -/
def SysMarking.proj (R : SysMarking Pob Pbt Iobj) (j : Iobj) : PetriNet.Marking (Pob ⊕ Pbt) :=
  Sum.elim (fun p => R.ob p j) R.bt

/-- An action `(t̂, j, t)`: a system net transition (or `τ`), the index `j` of an object
net, and a transition of that object net (or `τ`). -/
structure Action (Tsys : Type*) {Iobj : Type*} (Tobj : Iobj → Type*) where
  /-- The system net transition, or `τ` (`none`). -/
  tSys : Option Tsys
  /-- The index of the object net. -/
  netIdx : Iobj
  /-- The object net transition, or `τ` (`none`). -/
  tObj : Option (Tobj netIdx)

/-- An action is valid in `E` if it is not empty and, following [Valk2004], transitions that
take part in the interaction relation only fire together: `(t̂, j, t)` with both transitions
needs the pair in `rho`, `(t̂, j, τ)` (transport) needs `t̂` not to interact, and `(τ, j, t)`
(autonomous firing) needs `t` not to interact. -/
def Action.Valid (E : ElemObjSys Pob Pbt Tsys Iobj Pobj Tobj) (a : Action Tsys Tobj) : Prop :=
  match a.tSys, a.tObj with
  | some tHat, some t => (tHat, ⟨a.netIdx, t⟩) ∈ E.rho
  | some tHat, none => ∀ t', (tHat, t') ∉ E.rho
  | none, some t => ∀ tHat', (tHat', ⟨a.netIdx, t⟩) ∉ E.rho
  | none, none => False

/-- Action `a` is enabled in `(R, M)` if `t` is enabled in object net `j` and `t̂` is enabled
in the system net restricted to references to `j`. -/
def Action.Enabled (E : ElemObjSys Pob Pbt Tsys Iobj Pobj Tobj) (a : Action Tsys Tobj)
    (M : Marking Pob Pbt Pobj) : Prop :=
  (E.obj a.netIdx).withTau.Enabled (M.obj a.netIdx) a.tObj ∧
    E.sys.withTau.Enabled (M.sys.proj a.netIdx) a.tSys

/-- The marking `(R', M')` obtained by firing action `a` from `(R, M)` in `E`. It is only
meaningful when `a` is enabled (otherwise subtraction truncates at `0`, as in
`WeightedNet.firingResult`). -/
def Action.fire [DecidableEq Iobj] (E : ElemObjSys Pob Pbt Tsys Iobj Pobj Tobj)
    (a : Action Tsys Tobj) (M : Marking Pob Pbt Pobj) : Marking Pob Pbt Pobj where
  sys :=
    { ob := fun p i =>
        if i = a.netIdx then E.sys.withTau.firingResult (M.sys.proj i) a.tSys (.inl p)
        else M.sys.ob p i
      bt := fun p => E.sys.withTau.firingResult (M.sys.proj a.netIdx) a.tSys (.inr p) }
  obj := Function.update M.obj a.netIdx
    ((E.obj a.netIdx).withTau.firingResult (M.obj a.netIdx) a.tObj)

/-- The valid actions of an EOS. Invalid actions (interactions not allowed by `rho`) are
labels neither of the EOS nor of the equivalent net. -/
def ValidAction (E : ElemObjSys Pob Pbt Tsys Iobj Pobj Tobj) :=
  {a : Action Tsys Tobj // a.Valid E}

end ElemObjSys.Ref

end Cslib.PetriNet
