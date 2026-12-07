/-
  EXERCISES — this file deliberately contains `sorry`.
  It is NOT part of the default build target.  Solutions: Exercises/Solutions.lean.
-/
import Mathlib.Tactic

namespace EpiLean.Exercises

-- 1.1  (Chapter 1)  Use `norm_num`.
example : (65.59 : ℝ) / 100 < 0.6559 + 0.0001 := by sorry

-- 2.1  (Chapter 2)  Ross's prevalence is zero only at the critical value.
example (A B C : ℝ) (hC : 0 < C) (hA : 0 ≤ A) (h : (A - B * C) / (A + C) = 0) :
    A = B * C := by sorry

-- 3.1  (Chapter 3)  Two generations of growth by factor q.
example (q I₀ : ℝ) : q * (q * I₀) = q ^ 2 * I₀ := by sorry

-- 4.1  (Chapter 4)  If S + I + R = 1 and R = 0 then I = 1 - S.
example (S I R : ℝ) (h : S + I + R = 1) (hR : R = 0) : I = 1 - S := by sorry

-- 5.1  (Chapter 5)  Doubling the mosquito density doubles a product of legs.
example (m a b c r μ : ℝ) :
    (2 * m) * a ^ 2 * b * c / (r * μ) = 2 * (m * a ^ 2 * b * c / (r * μ)) := by sorry

-- 6.1  (Chapter 6)  Equal weights give factor exactly one.
example (q w : ℝ) (hw : w ≠ 0) :
    (q * w ^ 2 + (1 - q) * w ^ 2) / (q * w + (1 - q) * w) ^ 2 = 1 := by sorry

end EpiLean.Exercises
