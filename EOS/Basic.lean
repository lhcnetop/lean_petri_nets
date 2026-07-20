/-
Copyright (c) 2025 Luis Henrique Costa Neto. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Luis Henrique Costa Neto
-/

module

public import PetriNet.Semantics
public import Mathlib.Data.Finset.Basic

/-!
# Elementary Object Systems (EOS) com semântica de referência

Formalização das Definições `defn:eos_structure`, `eos_marking`, `defn:action`,
`defn:eos_eq_ptnet` e `defn:eq_mark_eos_ptnet` do Capítulo 4 da dissertação
(*Redes de Petri como ferramenta computacional*), construída sobre `Cslib.PetriNet.PTNet`.
-/

@[expose] public section

namespace Dissertation

open Cslib.PetriNet

universe u

/-- Multiconjunto sobre `α`: contagem de ocorrências. -/
abbrev Bag (α : Type*) := α → ℕ

/-- Transição vazia `τ`: não altera marcações. -/
inductive TauOr (T : Type*) where
  | tau : TauOr T
  | some (t : T) : TauOr T
  deriving DecidableEq

/-- Ação `(t̂, j, t)` conforme `defn:action`. -/
structure EOSAction (k : ℕ) (T_sys : Type*) (T_obj : Fin k → Type*) where
  tSys : TauOr T_sys
  netIdx : Fin k
  tObj : TauOr (T_obj netIdx)

/-- Estrutura EOS (`defn:eos_structure`). -/
structure EOS (k : ℕ) where
  P_ob : Type u
  P_bt : Type u
  T_sys : Type u
  preSys : T_sys → P_ob ⊕ P_bt → ℕ
  postSys : T_sys → P_ob ⊕ P_bt → ℕ
  P_obj : Fin k → Type u
  T_obj : Fin k → Type u
  preObj : (i : Fin k) → T_obj i → P_obj i → ℕ
  postObj : (i : Fin k) → T_obj i → P_obj i → ℕ
  rho : Finset (T_sys × Sigma fun i => T_obj i)

/-- Marcação da rede-sistema sob semântica de referência. -/
structure EOSSysMark (E : EOS k) where
  ob : E.P_ob → Bag (Fin k)
  bt : E.P_bt → ℕ

/-- Marcação global EOS: `(R, M)`. -/
structure EOSMarking (E : EOS k) where
  sys : EOSSysMark E
  obj : (i : Fin k) → Marking (E.P_obj i)

/-- Lugares da rede P/T equivalente (`defn:eos_eq_ptnet`). -/
def EOSPlaces (E : EOS k) : Type _ :=
  (E.P_ob × Fin k) ⊕ E.P_bt ⊕ Sigma E.P_obj

/-- Marcação equivalente na rede P/T achatada (`defn:eq_mark_eos_ptnet`). -/
def eosToPTMarking (E : EOS k) (m : EOSMarking E) : Marking (EOSPlaces E) :=
  fun p =>
    match (p : EOSPlaces E) with
    | Sum.inl (p, i) => m.sys.ob p i
    | Sum.inr (Sum.inl p) => m.sys.bt p
    | Sum.inr (Sum.inr ⟨i, p⟩) => m.obj i p

/-- Extensão de um peso `T → P → ℕ` a `TauOr T → P → ℕ`, com `τ` sempre valendo `0`
(a transição vazia não move fichas). -/
def TauOr.weight {T P : Type*} (w : T → P → ℕ) : TauOr T → P → ℕ
  | .tau => fun _ => 0
  | .some t => w t

/-- `t̂` habilitada em `SN` considerando apenas fichas-objeto do tipo `j`
(parte de `defn:action`). -/
def SysEnabled (E : EOS k) (R : EOSSysMark E) (j : Fin k) (tHat : E.T_sys) : Prop :=
  (∀ p, E.preSys tHat (Sum.inl p) ≤ R.ob p j) ∧
  (∀ p, E.preSys tHat (Sum.inr p) ≤ R.bt p)

/-- `t` habilitada em `ON_j` para `m_j` (habilitação usual de redes P/T,
parte de `defn:action`). -/
def ObjEnabled (E : EOS k) (j : Fin k) (m : Marking (E.P_obj j)) (t : E.T_obj j) : Prop :=
  ∀ p, E.preObj j t p ≤ m p

/-- Restrição de `defn:action`: quando `t̂` e `t` são ambos não vazios, o par deve
pertencer à relação de interação `ϱ`. Quando um dos dois é `τ`, a ação é sempre válida
(transporte ou transição autônoma). -/
def EOSAction.Valid (E : EOS k) (a : EOSAction k E.T_sys E.T_obj) : Prop :=
  match a.tSys, a.tObj with
  | .some tHat, .some t => (tHat, ⟨a.netIdx, t⟩) ∈ E.rho
  | _, _ => True

/-- Ações válidas de um EOS (`Σ` em `defn:ts_from_eos`, mesmo conjunto que `T_eq` em
`defn:eos_eq_ptnet`): subtipo das ações que satisfazem `EOSAction.Valid`. Ações
inválidas (interação não prevista por `ϱ`) simplesmente não existem como rótulo
possível, nem para o EOS nem para a rede equivalente. -/
def EOSValidAction (E : EOS k) := {a : EOSAction k E.T_sys E.T_obj // a.Valid E}

/-- Pesos da rede P/T equivalente (`defn:eos_eq_ptnet`). -/
def eosEquivNet (E : EOS k) : PTNet (EOSPlaces E) (EOSValidAction E) where
  pre := fun ⟨a, _⟩ p =>
    match (p : EOSPlaces E) with
    | Sum.inl (p, i) =>
        if i = a.netIdx then
          match a.tSys with
          | .tau => 0
          | .some tHat => E.preSys tHat (Sum.inl p)
        else 0
    | Sum.inr (Sum.inl p) =>
        match a.tSys with
        | .tau => 0
        | .some tHat => E.preSys tHat (Sum.inr p)
    | Sum.inr (Sum.inr ⟨i, p⟩) =>
        if h : i = a.netIdx then
          match a.tObj with
          | .tau => 0
          | .some t => E.preObj a.netIdx t (h ▸ p)
        else 0
  post := fun ⟨a, _⟩ p =>
    match (p : EOSPlaces E) with
    | Sum.inl (p, i) =>
        if i = a.netIdx then
          match a.tSys with
          | .tau => 0
          | .some tHat => E.postSys tHat (Sum.inl p)
        else 0
    | Sum.inr (Sum.inl p) =>
        match a.tSys with
        | .tau => 0
        | .some tHat => E.postSys tHat (Sum.inr p)
    | Sum.inr (Sum.inr ⟨i, p⟩) =>
        if h : i = a.netIdx then
          match a.tObj with
          | .tau => 0
          | .some t => E.postObj a.netIdx t (h ▸ p)
        else 0

/-- Ação `a` habilitada na marcação `(R,M)` (`defn:action`): `t` habilitada em `ON_j` e
`t̂` habilitada em `SN` restrito a fichas do tipo `j`; `τ` é sempre habilitada
(`defn:tau`). -/
def EOSAction.Enabled (E : EOS k) (M : EOSMarking E) (a : EOSAction k E.T_sys E.T_obj) :
    Prop :=
  (match a.tObj with
    | .tau => True
    | .some t => ObjEnabled E a.netIdx (M.obj a.netIdx) t) ∧
  (match a.tSys with
    | .tau => True
    | .some tHat => SysEnabled E M.sys a.netIdx tHat)

/-- Efeito de disparar a ação `a` a partir de `(R,M)`, resultando em `(R',M')`
(`defn:action`). Só produz o resultado esperado quando `a` está habilitada em `M`
(caso contrário, satura em `0` pela subtração de naturais, como em `PTNet.fire`). -/
def EOSAction.fire (E : EOS k) (M : EOSMarking E) (a : EOSAction k E.T_sys E.T_obj) :
    EOSMarking E where
  sys :=
    { ob := fun p i =>
        if i = a.netIdx then
          M.sys.ob p i - TauOr.weight E.preSys a.tSys (Sum.inl p)
            + TauOr.weight E.postSys a.tSys (Sum.inl p)
        else M.sys.ob p i
      bt := fun p =>
        M.sys.bt p - TauOr.weight E.preSys a.tSys (Sum.inr p)
          + TauOr.weight E.postSys a.tSys (Sum.inr p) }
  obj := Function.update M.obj a.netIdx
    (fun p =>
      M.obj a.netIdx p - TauOr.weight (E.preObj a.netIdx) a.tObj p
        + TauOr.weight (E.postObj a.netIdx) a.tObj p)

/-- Sistema de transição gerado pelo EOS sob semântica de referência
(`defn:ts_from_eos`): há um passo `(R,M) →a (R',M')` sse `a` é uma ação válida
(garantido pelo subtipo `EOSValidAction`), habilitada em `(R,M)`
(`EOSAction.Enabled`), e `(R',M')` é o resultado de dispará-la (`EOSAction.fire`). -/
noncomputable def eosToLTS (E : EOS k) :
    Cslib.LTS (EOSMarking E) (EOSValidAction E) where
  Tr := fun M ⟨a, _⟩ M' => a.Enabled E M ∧ a.fire E M = M'

end Dissertation
