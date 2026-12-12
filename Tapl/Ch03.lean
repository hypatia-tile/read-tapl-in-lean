import Std.Data.HashSet
open Std
/-!
# Chapter 3: Untyped Arithmetic Expressions

*Types and Programming Languages*, Part I: Untyped Systems.
-/
namespace Tapl.Ch03

section

variable (t s : Term)

inductive Term : Type where
  | true | false | zero
  | succ (t : Term)
  | pred (t : Term)
  | iszero (t : Term)
  | ite (t1 t2 t3 : Term)
  deriving Inhabited, DecidableEq, Hashable

def Term.toString : Term → String
  | zero => "0"
  | true => "t"
  | false => "f"
  | ite t1 t2 t3 => s!"if {toString t1} then {toString t2} else {toString t3}"
  | succ t => s!"s({toString t})"
  | pred t => s!"p({toString t})"
  | iszero t => s!"z({toString t})"

instance : ToString Term where
  toString := Term.toString

def Term.depth (t : Term) : Nat :=
  match t with
  | true | false | zero => 1
  | succ t | pred t | iszero t => 1 + depth t
  | ite t1 t2 t3 => 1 + max (max (depth t1) (depth t2)) (depth t3)

def Term.size (t : Term) : Nat :=
  match t with
  | true | false | zero => 1
  | succ t | pred t | iszero t => 1 + size t
  | ite t1 t2 t3 => 1 + size t1 + size t2 + size t3

def Term.consts (t : Term) := match t with
  | true => HashSet.ofList [true]
  | false => HashSet.ofList [false]
  | zero => HashSet.ofList [zero]
  | succ t | pred t | iszero t => t.consts
  | ite t1 t2 t3 => t1.consts ∪ t2.consts ∪ t3.consts

theorem Term.consts_size : (Term.consts t).size ≤ Term.size t := by
  induction t
  case true =>
    simp only [consts, size]
    apply HashSet.size_ofList_le
  case false =>
    simp only [consts, size]
    apply HashSet.size_ofList_le
  case zero =>
    simp only [consts, size]
    apply HashSet.size_ofList_le
  case succ t ih =>
    simp only [Term.consts, Term.size]
    apply Nat.le_trans ih
    apply Nat.le_add_left
  case pred t ih =>
    simp only [Term.consts, Term.size]
    show t.consts.size ≤ 1 + t.size
    omega
  case iszero t ih =>
    simp only [Term.consts, Term.size]
    show t.consts.size ≤ 1 + t.size
    omega
  case ite t1 t2 t3 ih1 ih2 ih3 =>
    simp only [Term.consts, Term.size]
    show (t1.consts ∪ t2.consts ∪ t3.consts).size ≤ 1 + t1.size + t2.size + t3.size
    have h12 : (t1.consts ∪ t2.consts).size ≤ t1.consts.size + t2.consts.size  
      := HashSet.size_union_le_size_add_size (m₁ := t1.consts) (m₂ := t2.consts)
    have h123 : (t1.consts ∪ t2.consts ∪ t3.consts).size ≤ (t1.consts ∪ t2.consts).size + t3.consts.size
      := HashSet.size_union_le_size_add_size
        (m₁ := t1.consts ∪ t2.consts) (m₂ := t3.consts)
    omega

theorem Term.induction_on_depth (P : Term → Prop)
    (h : ∀ s, (∀ r, r.depth < s.depth → P r) → P s) :
    ∀ s, P s := by
  intro t
  induction heq : depth t using Nat.strongRecOn generalizing t
  case ind n ih =>
    apply h
    intro r hr
    rw [heq] at hr
    apply ih r.depth hr
    rfl

theorem Term.induction_on_size (P : Term → Prop)
    (h : ∀ s, (∀ r, r.size < s.size → P r) → P s) :
    ∀ s, P s := by
  intro t
  induction heq : size t using Nat.strongRecOn generalizing t
  case ind n ih =>
    apply h
    intro r hs
    rw [heq] at hs
    apply ih r.size hs
    rfl

def Term.countByDep (dep : Nat) :=
  match dep with
  | 0 => 0
  | 1 => 3
  | n + 1 =>
    let n := Term.countByDep n
    3 + 3 * n + n * n * n

def Term.listAllByDep (dep : Nat) : List Term :=
  match dep with
  | 0 => []
  | 1 => [true, false, zero]
  | n + 1 =>
    let prev : List Term := listAllByDep n
    let newTerms : List Term := prev.map succ ++ prev.map pred ++ prev.map iszero
    let iteTerms : List Term := Id.run do
      let mut acc := []
      for c in prev do
        for t1 in prev do
          for t2 in prev do
            acc := ite c t1 t2 :: acc
      return acc
    [true, false, zero] ++ newTerms ++ iteTerms

/-- info: [] -/
#guard_msgs in
#eval Term.listAllByDep 0
/-- info: [t, f, 0] -/
#guard_msgs in
#eval Term.listAllByDep 1
#guard (Term.listAllByDep 2).length = Term.countByDep 2
#guard (Term.listAllByDep 3).length = Term.countByDep 3
/-- info: 59439 -/
#guard_msgs in
#eval Term.countByDep 3

end

end Tapl.Ch03
