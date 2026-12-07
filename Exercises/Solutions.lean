/-
  SOLUTIONS to Exercises/Exercises.lean.  No `sorry`; built by `lake build Solutions`.
-/
import Mathlib.Tactic

namespace EpiLean.Solutions

example : (65.59 : ℝ) / 100 < 0.6559 + 0.0001 := by norm_num

example (A B C : ℝ) (hC : 0 < C) (hA : 0 ≤ A) (h : (A - B * C) / (A + C) = 0) :
    A = B * C := by
  have hden : A + C ≠ 0 := by linarith
  rw [div_eq_zero_iff] at h
  rcases h with h | h
  · linarith
  · exact absurd h hden

example (q I₀ : ℝ) : q * (q * I₀) = q ^ 2 * I₀ := by ring

example (S I R : ℝ) (h : S + I + R = 1) (hR : R = 0) : I = 1 - S := by
  subst hR; linarith

example (m a b c r μ : ℝ) :
    (2 * m) * a ^ 2 * b * c / (r * μ) = 2 * (m * a ^ 2 * b * c / (r * μ)) := by
  ring

example (q w : ℝ) (hw : w ≠ 0) :
    (q * w ^ 2 + (1 - q) * w ^ 2) / (q * w + (1 - q) * w) ^ 2 = 1 := by
  have h1 : q * w ^ 2 + (1 - q) * w ^ 2 = w ^ 2 := by ring
  have h2 : q * w + (1 - q) * w = w := by ring
  rw [h1, h2, div_self (pow_ne_zero 2 hw)]

end EpiLean.Solutions
