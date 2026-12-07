/-
  Chapter 6 — Limits: heterogeneity breaks the homogeneous threshold.

  Suppose a fraction `q` of people are bitten with relative weight `w₁` and
  the rest with weight `w₂` (e.g. sleeping without nets, or living next to
  a breeding cistern).  In the Ross–Macdonald family with heterogeneous
  biting, the reproduction number is multiplied by `E[w²] / (E[w])²`
  (see Dye & Hasibeder 1986; Smith et al. 2007).  We prove that factor is at
  least one, so the homogeneous formula can only *under*-state R₀.
-/
import Mathlib.Tactic
import EpiLean.RossStatic
import EpiLean.RossMacdonald

namespace EpiLean.Limits

/-- Mean weight over two groups. -/
def mean (q w₁ w₂ : ℝ) : ℝ := q * w₁ + (1 - q) * w₂
/-- Mean squared weight over two groups. -/
def meanSq (q w₁ w₂ : ℝ) : ℝ := q * w₁ ^ 2 + (1 - q) * w₂ ^ 2

/-- Jensen for two points: `(E w)² ≤ E[w²]`. -/
theorem mean_sq_le (q w₁ w₂ : ℝ) (hq0 : 0 ≤ q) (hq1 : q ≤ 1) :
    mean q w₁ w₂ ^ 2 ≤ meanSq q w₁ w₂ := by
  unfold mean meanSq
  have h : meanSq q w₁ w₂ - mean q w₁ w₂ ^ 2 = q * (1 - q) * (w₁ - w₂) ^ 2 := by
    unfold mean meanSq; ring
  have : 0 ≤ q * (1 - q) * (w₁ - w₂) ^ 2 := by
    have : 0 ≤ 1 - q := by linarith
    positivity
  unfold mean meanSq at h
  linarith

/-- The heterogeneity factor is at least one. -/
theorem factor_ge_one (q w₁ w₂ : ℝ) (hq0 : 0 ≤ q) (hq1 : q ≤ 1)
    (hm : 0 < mean q w₁ w₂) : 1 ≤ meanSq q w₁ w₂ / mean q w₁ w₂ ^ 2 := by
  rw [one_le_div (by positivity)]
  exact mean_sq_le q w₁ w₂ hq0 hq1

/-- A worked case: homogeneous R₀ = 0.8 looks safe, but if 20 % of people
take bites at weight 3 and the rest at weight 0.5, the true value is 1.6. -/
theorem hidden_epidemic :
    mean 0.2 3 0.5 = 1 ∧ meanSq 0.2 3 0.5 = 2 ∧
    (0.8 : ℝ) < 1 ∧ 1 < (0.8 : ℝ) * (meanSq 0.2 3 0.5 / mean 0.2 3 0.5 ^ 2) := by
  unfold mean meanSq
  norm_num

/-- What a theorem really says: *if* the model's hypotheses hold, the
conclusion holds.  Lean checks the arrow, never the premises. -/
theorem conditional_shape (H C : Prop) (proof : H → C) (h : H) : C := proof h

-- §6.axioms  What the proofs rest on
#print axioms EpiLean.RossStatic.prevalence_pos_iff
#print axioms EpiLean.RossMacdonald.star_isEquilibrium

end EpiLean.Limits
