/-
  Chapter 2 — Ross's static malaria equation (1911).

  Source: R. Ross, *The Prevention of Malaria*, 2nd ed. (John Murray, 1911),
  Notes, §13 "The Static Malaria Equation", pp. 673–674, equation (ag):
      z / p = (A − B C) / (A + C),
  where A is female Anophelines per person, z the number infected, p the
  population.  Ross calls A = B C the "critical value".  The Lean below
  formalises that reduced equation; it is not Ross's own derivation of it.
-/
import Mathlib.Tactic

namespace EpiLean.RossStatic

/-- Ross's equilibrium proportion infected, `z / p`, as a function of the
anopheline ratio `A` and his two constants `B`, `C`. -/
noncomputable def prevalence (A B C : ℝ) : ℝ := (A - B * C) / (A + C)

/-- Ross's critical value of `A`. -/
def critical (B C : ℝ) : ℝ := B * C

/-- At the critical value the equilibrium prevalence is zero. -/
theorem prevalence_at_critical (B C : ℝ) :
    prevalence (critical B C) B C = 0 := by
  simp [prevalence, critical]

/-- **The threshold.**  With positive constants and a non-negative anopheline
ratio, the equilibrium proportion infected is positive exactly when `A`
exceeds the critical value `B C`. -/
theorem prevalence_pos_iff {A B C : ℝ} (hA : 0 ≤ A) (hC : 0 < C) :
    0 < prevalence A B C ↔ critical B C < A := by
  have hden : 0 < A + C := by linarith
  unfold prevalence critical
  rw [div_pos_iff_of_pos_right hden]
  constructor <;> intro h <;> linarith

/-- Below the critical value Ross's formula gives a negative number: there is
no endemic state, which is how he reads "without spreading malaria". -/
theorem prevalence_neg_of_lt {A B C : ℝ} (hA : 0 ≤ A) (hC : 0 < C)
    (h : A < critical B C) : prevalence A B C < 0 := by
  have hden : 0 < A + C := by linarith
  unfold prevalence critical at *
  exact div_neg_of_neg_of_pos (by linarith) hden

/-- The proportion infected never reaches one (for `B, C > 0`). -/
theorem prevalence_lt_one {A B C : ℝ} (hA : 0 ≤ A) (hB : 0 < B) (hC : 0 < C) :
    prevalence A B C < 1 := by
  have hden : 0 < A + C := by linarith
  unfold prevalence
  rw [div_lt_one hden]
  nlinarith [mul_pos hB hC]

/-- More Anophelines, more malaria: the equilibrium is strictly increasing
in `A` (for `A ≥ 0` and positive constants). -/
theorem prevalence_strictMonoOn {B C : ℝ} (hB : 0 < B) (hC : 0 < C) :
    StrictMonoOn (fun A => prevalence A B C) (Set.Ici 0) := by
  intro x hx y hy hxy
  simp only [Set.mem_Ici] at hx hy
  have h1 : 0 < x + C := by linarith
  have h2 : 0 < y + C := by linarith
  show (x - B * C) / (x + C) < (y - B * C) / (y + C)
  rw [div_lt_div_iff₀ h1 h2]
  nlinarith [mul_pos hB hC, mul_pos (mul_pos hB hC) (sub_pos.mpr hxy), mul_pos hC (sub_pos.mpr hxy)]

/-! ### The biting factor enters squared

Ross gives `B = N'/(b' f)` and `C = r/(b' f')` (p. 674), so
`B C = N' r / (b'² f f')`.  We prove the scaling law that follows. -/

/-- Ross's `B C` in terms of the biting factor `b` and the other constants. -/
noncomputable def criticalOf (N r f f' b : ℝ) : ℝ := critical (N / (b * f)) (r / (b * f'))

theorem criticalOf_eq (N r f f' b : ℝ) :
    criticalOf N r f f' b = N * r / (f * f') / b ^ 2 := by
  unfold criticalOf critical
  ring

/-- Dividing the biting factor by `k` multiplies the critical value by `k²`. -/
theorem criticalOf_scale (N r f f' b k : ℝ) (hk : k ≠ 0) :
    criticalOf N r f f' (b / k) = k ^ 2 * criticalOf N r f f' b := by
  rw [criticalOf_eq, criticalOf_eq]
  field_simp

/-- Ross's two worked numbers: with `B C = 6.559296 × 10⁻⁹ / b'²`,
`b' = 10⁻⁴` gives `0.6559296` and `b' = 10⁻⁵` gives `65.59296`. -/
theorem ross_numbers :
    (6.559296e-9 : ℝ) / (1e-4) ^ 2 = 0.6559296 ∧
    (6.559296e-9 : ℝ) / (1e-5) ^ 2 = 65.59296 := by
  constructor <;> norm_num

/-- Ross's constants as printed (OCR of p. 673): `N' = 0.0001016`,
`r = 0.00000538`, `f = 1/4`, `f' = 1/3`.  They reproduce his coefficient. -/
theorem ross_coefficient :
    (0.0001016 : ℝ) * 0.00000538 / ((1 / 4) * (1 / 3)) = 6.559296e-9 := by
  norm_num

end EpiLean.RossStatic
