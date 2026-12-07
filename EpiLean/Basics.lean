/-
  Chapter 1 — Lean basics.
  Every snippet in Chapter 1 of the monograph is taken from this file.
-/
import Mathlib.Tactic

namespace EpiLean.Basics

-- §1.2  Values, types and functions
def cases : ℕ := 255500          -- a natural number
def ratio : ℚ := 3 / 4           -- an exact rational number

#check cases                      -- cases : ℕ
#check (fun x : ℝ => 2 * x)       -- a function ℝ → ℝ

/-- Doubling a number of cases. -/
def double (n : ℕ) : ℕ := 2 * n

#eval double 21                   -- 42
#eval (ratio + 1 / 4 : ℚ)         -- 1

/-- A function of two real arguments: a "force of infection" `a * y`. -/
def force (a y : ℝ) : ℝ := a * y

-- §1.3  Propositions are types; a proof is a term of that type
theorem two_plus_two : 2 + 2 = 4 := rfl

theorem double_eq (n : ℕ) : double n = n + n := by
  unfold double
  ring

-- §1.4  First tactic proofs over the reals
example : (0.6559 : ℝ) < 1 := by norm_num

example (x y : ℝ) (h₁ : x < y) (h₂ : y ≤ 3) : x < 3 := by
  linarith

example (a b : ℝ) (ha : 0 < a) (hb : 0 < b) : 0 < a * b + a ^ 2 / b := by
  positivity

example (a b : ℝ) (ha : a ≠ 0) (hb : b ≠ 0) : a / b * (b / a) = 1 := by
  field_simp

-- §1.4b  Using a library lemma
/-- `force` is monotone in the density `y` when the biting rate is non-negative. -/
theorem force_mono {a y₁ y₂ : ℝ} (ha : 0 ≤ a) (h : y₁ ≤ y₂) :
    force a y₁ ≤ force a y₂ := by
  unfold force
  exact mul_le_mul_of_nonneg_left h ha

-- §1.5  Implication, `∀`, `∃`, `↔`
theorem exists_above (x : ℝ) : ∃ y : ℝ, x < y := ⟨x + 1, by linarith⟩

theorem pos_iff_gt (a c : ℝ) : 0 < a - c ↔ c < a := by
  constructor
  · intro h; linarith
  · intro h; linarith

-- §1.6  A tiny structure: the parameters of a model, bundled
structure Rates where
  β : ℝ
  γ : ℝ
  hβ : 0 < β
  hγ : 0 < γ

/-- The ratio β/γ of a set of rates is positive. -/
theorem Rates.ratio_pos (p : Rates) : 0 < p.β / p.γ :=
  div_pos p.hβ p.hγ

end EpiLean.Basics
