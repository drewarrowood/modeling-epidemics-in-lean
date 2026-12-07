/-
  Chapter 5 — A Ross–Macdonald-type model and R₀ (later framing).

  The two-population equilibrium below is a modern textbook model in the
  Ross–Macdonald family.  The reproduction-number language and the symbol
  R₀ for malaria are Macdonald's (1950s) and later workers', not Ross's.
  The incubation factor `exp(-μ n)` of Macdonald is omitted here.

  Notation: `m` mosquitoes per person, `a` bites per mosquito per day on
  humans, `b` mosquito→human infection probability per bite, `c`
  human→mosquito infection probability per bite, `r` human recovery rate,
  `μ` mosquito death rate.  `x` = proportion of humans infected, `y` =
  proportion of mosquitoes infected.
-/
import Mathlib.Tactic

namespace EpiLean.RossMacdonald

/-- Parameters, all positive. -/
structure Params where
  m : ℝ
  a : ℝ
  b : ℝ
  c : ℝ
  r : ℝ
  μ : ℝ
  hm : 0 < m
  ha : 0 < a
  hb : 0 < b
  hc : 0 < c
  hr : 0 < r
  hμ : 0 < μ

variable (p : Params)

/-- Mosquito → human leg: humans infected by one infected mosquito over
its expected life `1/μ` (it bites `a` times a day, each bite infecting
with probability `b`). -/
noncomputable def legVH : ℝ := p.a * p.b / p.μ
/-- Human → mosquito leg: mosquitoes infected by one infected human over
the infectious period `1/r` (`m` mosquitoes per person, each biting `a`
times a day, each bite infecting the mosquito with probability `c`). -/
noncomputable def legHV : ℝ := p.m * p.a * p.c / p.r

/-- The (Macdonald-style) basic reproduction number. -/
noncomputable def R0 : ℝ := p.m * p.a ^ 2 * p.b * p.c / (p.r * p.μ)

/-- R₀ is the product of the two transmission legs. -/
theorem R0_eq_legs : R0 p = legVH p * legHV p := by
  have := p.hr.ne'; have := p.hμ.ne'
  unfold R0 legVH legHV
  field_simp

theorem R0_pos : 0 < R0 p := by
  have := p.hm; have := p.ha; have := p.hb; have := p.hc; have := p.hr; have := p.hμ
  unfold R0; positivity

/-- Equilibrium equations: human and mosquito infection balances. -/
def IsEquilibrium (x y : ℝ) : Prop :=
  p.r * x = p.m * p.a * p.b * y * (1 - x) ∧ p.μ * y = p.a * p.c * x * (1 - y)

/-- The disease-free state is always an equilibrium. -/
theorem zero_isEquilibrium : IsEquilibrium p 0 0 := by
  simp [IsEquilibrium]

/-- Endemic human prevalence. -/
noncomputable def xStar : ℝ :=
  (p.m * p.a ^ 2 * p.b * p.c - p.r * p.μ) / (p.a * p.c * (p.r + p.m * p.a * p.b))
/-- Endemic mosquito prevalence. -/
noncomputable def yStar : ℝ :=
  p.a * p.c * xStar p / (p.μ + p.a * p.c * xStar p)

/-- If `R₀ > 1`, `(x*, y*)` satisfies both equilibrium equations. -/
theorem star_isEquilibrium (h : 1 < R0 p) : IsEquilibrium p (xStar p) (yStar p) := by
  have hm := p.hm; have ha := p.ha; have hb := p.hb; have hc := p.hc
  have hr := p.hr; have hμ := p.hμ
  have hx : 0 < xStar p := by
    unfold R0 at h
    rw [one_lt_div (by positivity)] at h
    unfold xStar
    apply div_pos (by linarith) (by positivity)
  have hd : 0 < p.μ + p.a * p.c * xStar p := by positivity
  have hd2 : p.a * p.c * (p.r + p.m * p.a * p.b) ≠ 0 := by positivity
  refine ⟨?_, ?_⟩
  · unfold yStar
    field_simp
    unfold xStar
    field_simp
    ring
  · unfold yStar
    field_simp
    ring

/-- **Ross's form recovered.**  Writing `BC = r μ / (a² b c)` and
`C = r / (a b)`, the endemic prevalence is `(m − BC)/(m + C)` — the same
shape as Ross's 1911 equation (ag).  The correspondence of symbols is ours. -/
theorem xStar_ross_form :
    xStar p = (p.m - p.r * p.μ / (p.a ^ 2 * p.b * p.c)) / (p.m + p.r / (p.a * p.b)) := by
  have := p.hm; have := p.ha; have := p.hb; have := p.hc; have := p.hr; have := p.hμ
  unfold xStar
  field_simp
  ring

/-- The endemic prevalence is positive iff `R₀ > 1`. -/
theorem xStar_pos_iff : 0 < xStar p ↔ 1 < R0 p := by
  have := p.hm; have := p.ha; have := p.hb; have := p.hc; have := p.hr; have := p.hμ
  unfold xStar R0
  rw [div_pos_iff_of_pos_right (by positivity), one_lt_div (by positivity), sub_pos]

/-- R₀ > 1 iff the mosquito density exceeds the critical density `BC`. -/
theorem R0_gt_one_iff_m :
    1 < R0 p ↔ p.r * p.μ / (p.a ^ 2 * p.b * p.c) < p.m := by
  have := p.hm; have := p.ha; have := p.hb; have := p.hc; have := p.hr; have := p.hμ
  unfold R0
  rw [one_lt_div (by positivity), div_lt_iff₀ (by positivity)]
  constructor <;> intro h <;> linarith

/-- The biting rate enters R₀ squared: halving `a` quarters R₀. -/
theorem R0_bite_scale (k : ℝ) (hk : 0 < k) :
    R0 { p with a := p.a / k, ha := div_pos p.ha hk } = R0 p / k ^ 2 := by
  have := p.hr.ne'; have := p.hμ.ne'
  unfold R0
  field_simp

/-! ### The square-root convention

Some authors (following the next-generation matrix of Diekmann, Heesterbeek
and Metz, 1990) call `√(legVH · legHV)` the reproduction number, counting
one generation as one host-to-host *half*-cycle.  The threshold is the same. -/

theorem sqrt_threshold (R : ℝ) : 1 < Real.sqrt R ↔ 1 < R := by
  rw [Real.lt_sqrt (by norm_num)]
  norm_num

/-- The next-generation matrix `[[0, legVH], [legHV, 0]]` has `√R₀` as an
eigenvalue: the vector `(√legVH, √legHV)` is scaled by `√(legVH legHV)`. -/
theorem ngm_eigen {u v : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v) :
    u * Real.sqrt v = Real.sqrt (u * v) * Real.sqrt u ∧
    v * Real.sqrt u = Real.sqrt (u * v) * Real.sqrt v := by
  rw [Real.sqrt_mul hu]
  constructor
  · rw [mul_comm (Real.sqrt u), mul_assoc, Real.mul_self_sqrt hu, mul_comm]
  · rw [mul_assoc, mul_comm (Real.sqrt v), Real.mul_self_sqrt hv, mul_comm]

end EpiLean.RossMacdonald
