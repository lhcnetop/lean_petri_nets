/-
Copyright (c) 2025 Luis Henrique Costa Neto. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Luis Henrique Costa Neto
-/

module

public import EOS.Basic
public import Cslib.Foundations.Semantics.LTS.Bisimulation

/-!
# Teorema principal da dissertação

**Teorema (Cap. 4):** Dado um EOS, existe uma rede P/T (`Cslib.PetriNet.PTNet`) cuja
relação de marcações equivalentes é uma bisimulação entre os sistemas de transição
gerados.
-/

@[expose] public section

namespace Dissertation

open Cslib.PetriNet

variable {k : ℕ} (E : EOS k)

/-- Relação de estados equivalentes entre EOS e rede P/T achatada. -/
def eosStateRel (m : EOSMarking E) (m' : Marking (EOSPlaces E)) : Prop :=
  m' = eosToPTMarking E m

/-- O disparo na rede equivalente corresponde ao disparo no EOS, ponto a ponto. -/
theorem eosEquivNet_fire_eq (m : EOSMarking E) (a : EOSAction k E.T_sys E.T_obj)
    (ha : a.Valid E) :
    (eosEquivNet E).fire (eosToPTMarking E m) ⟨a, ha⟩ = eosToPTMarking E (a.fire E m) := by
  funext p
  obtain ⟨p, i⟩ | p | ⟨i, p⟩ := p
  · simp only [PTNet.fire, eosEquivNet, eosToPTMarking, EOSAction.fire]
    by_cases hij : i = a.netIdx
    · subst hij
      cases a.tSys <;> simp [TauOr.weight]
    · simp [hij]
  · simp only [PTNet.fire, eosEquivNet, eosToPTMarking, EOSAction.fire]
    cases a.tSys <;> simp [TauOr.weight]
  · simp only [PTNet.fire, eosEquivNet, eosToPTMarking, EOSAction.fire]
    by_cases hij : i = a.netIdx
    · subst hij
      rw [Function.update_self]
      cases a.tObj <;> simp [TauOr.weight]
    · rw [Function.update_of_ne hij]
      simp [hij]

/-- A habilitação de uma ação no EOS corresponde à habilitação da ação (tratada como
transição) na rede P/T equivalente. -/
theorem eosEquivNet_enabled_iff (m : EOSMarking E) (a : EOSAction k E.T_sys E.T_obj)
    (ha : a.Valid E) :
    (eosEquivNet E).Enabled (eosToPTMarking E m) ⟨a, ha⟩ ↔ a.Enabled E m := by
  simp only [PTNet.Enabled, EOSAction.Enabled, SysEnabled, ObjEnabled]
  constructor
  · intro h
    refine ⟨?_, ?_⟩
    · cases ha' : a.tObj with
      | tau => trivial
      | some t =>
        intro p
        have := h (Sum.inr (Sum.inr ⟨a.netIdx, p⟩))
        simpa [eosEquivNet, eosToPTMarking, ha'] using this
    · cases ha' : a.tSys with
      | tau => trivial
      | some tHat =>
        refine ⟨fun p => ?_, fun p => ?_⟩
        · have := h (Sum.inl (p, a.netIdx))
          simpa [eosEquivNet, eosToPTMarking, ha'] using this
        · have := h (Sum.inr (Sum.inl p))
          simpa [eosEquivNet, eosToPTMarking, ha'] using this
  · rintro ⟨hobj, hsys⟩ p
    obtain ⟨p, i⟩ | p | ⟨i, p⟩ := p
    · by_cases hij : i = a.netIdx
      · subst hij
        simp only [eosEquivNet, eosToPTMarking]
        revert hsys
        cases a.tSys with
        | tau => intro _; simp
        | some tHat => intro hsys; exact hsys.1 p
      · simp [hij, eosEquivNet, eosToPTMarking]
    · simp only [eosEquivNet, eosToPTMarking]
      revert hsys
      cases a.tSys with
      | tau => intro _; simp
      | some tHat => intro hsys; exact hsys.2 p
    · by_cases hij : i = a.netIdx
      · subst hij
        simp only [eosEquivNet, eosToPTMarking]
        revert hobj
        cases a.tObj with
        | tau => intro _; simp
        | some t => intro hobj; exact hobj p
      · simp [hij, eosEquivNet, eosToPTMarking]

/-- Enunciado do teorema principal (Capítulo 4). -/
theorem eos_bisimulation :
    Cslib.LTS.IsBisimulation (eosToLTS E) (PTNet.toLTS (eosEquivNet E)) (eosStateRel E) := by
  intro m m' hrel a
  obtain ⟨a, ha⟩ := a
  subst hrel
  constructor
  · rintro n ⟨hen, hfire⟩
    refine ⟨eosToPTMarking E n, ⟨?_, ?_⟩, rfl⟩
    · exact (eosEquivNet_enabled_iff E m a ha).mpr hen
    · rw [eosEquivNet_fire_eq E m a ha, hfire]
  · rintro n' ⟨hen', hfire'⟩
    refine ⟨a.fire E m, ⟨(eosEquivNet_enabled_iff E m a ha).mp hen', rfl⟩, ?_⟩
    change n' = eosToPTMarking E (a.fire E m)
    rw [← hfire', eosEquivNet_fire_eq E m a ha]

/-- Lema auxiliar: a construção de marcação é injetiva. -/
theorem eosToPTMarking_injective (m₁ m₂ : EOSMarking E) :
    eosToPTMarking E m₁ = eosToPTMarking E m₂ → m₁ = m₂ := by
  intro h
  obtain ⟨⟨ob₁, bt₁⟩, obj₁⟩ := m₁
  obtain ⟨⟨ob₂, bt₂⟩, obj₂⟩ := m₂
  have hob : ob₁ = ob₂ := funext fun p => funext fun i => congrFun h (Sum.inl (p, i))
  have hbt : bt₁ = bt₂ := funext fun p => congrFun h (Sum.inr (Sum.inl p))
  have hobjf : obj₁ = obj₂ := funext fun i => funext fun p => congrFun h (Sum.inr (Sum.inr ⟨i, p⟩))
  subst hob; subst hbt; subst hobjf; rfl

end Dissertation
