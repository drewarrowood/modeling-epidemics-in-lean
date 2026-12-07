/-
  Chapter 3 — Difference equations, iteration and induction.
-/
import Mathlib.Tactic
import Mathlib.Analysis.SpecificLimits.Basic

namespace EpiLean.Iteration

/-! ### A linear generation model

`I (n+1) = q * I n`: each case in generation `n` produces `q` cases in
generation `n+1`.  We define the sequence by recursion on `ℕ`. -/

/-- Cases in generation `n`, starting from `I₀`, with factor `q`. -/
def gen (q I₀ : ℝ) : ℕ → ℝ
  | 0 => I₀
  | n + 1 => q * gen q I₀ n

@[simp] theorem gen_zero (q I₀ : ℝ) : gen q I₀ 0 = I₀ := rfl
@[simp] theorem gen_succ (q I₀ : ℝ) (n : ℕ) : gen q I₀ (n + 1) = q * gen q I₀ n := rfl

/-- Closed form, proved by induction. -/
theorem gen_eq (q I₀ : ℝ) (n : ℕ) : gen q I₀ n = q ^ n * I₀ := by
  induction n with
  | zero => simp
  | succ n ih => rw [gen_succ, ih, pow_succ]; ring

/-- Non-negative data stay non-negative. -/
theorem gen_nonneg {q I₀ : ℝ} (hq : 0 ≤ q) (hI : 0 ≤ I₀) (n : ℕ) : 0 ≤ gen q I₀ n := by
  rw [gen_eq]; positivity

/-- Below threshold (`q ≤ 1`) the generations never increase. -/
theorem gen_antitone {q I₀ : ℝ} (hq0 : 0 ≤ q) (hq1 : q ≤ 1) (hI : 0 ≤ I₀) :
    Antitone (gen q I₀) := by
  apply antitone_nat_of_succ_le
  intro n
  rw [gen_succ]
  have := gen_nonneg hq0 hI n
  nlinarith

/-- Below threshold (`q < 1`) the epidemic dies out: `gen q I₀ n → 0`. -/
theorem gen_tendsto_zero {q I₀ : ℝ} (hq0 : 0 ≤ q) (hq1 : q < 1) :
    Filter.Tendsto (gen q I₀) Filter.atTop (nhds 0) := by
  have h := (tendsto_pow_atTop_nhds_zero_of_lt_one hq0 hq1).mul_const I₀
  simp only [zero_mul] at h
  simpa [funext (gen_eq q I₀)] using h

/-- Above threshold (`q > 1`) a positive seed grows strictly. -/
theorem gen_strictMono {q I₀ : ℝ} (hq : 1 < q) (hI : 0 < I₀) :
    StrictMono (gen q I₀) := by
  apply strictMono_nat_of_lt_succ
  intro n
  rw [gen_succ, gen_eq]
  have : 0 < q ^ n * I₀ := by positivity
  nlinarith

/-- Total cases over the first `n` generations: a geometric sum, bounded by
`I₀ / (1 - q)` when `0 ≤ q < 1`. -/
theorem total_le {q I₀ : ℝ} (hq0 : 0 ≤ q) (hq1 : q < 1) (hI : 0 ≤ I₀) (n : ℕ) :
    ∑ k ∈ Finset.range n, gen q I₀ k ≤ I₀ / (1 - q) := by
  simp_rw [gen_eq, ← Finset.sum_mul]
  have hs : ∑ k ∈ Finset.range n, q ^ k = (1 - q ^ n) / (1 - q) := by
    have := geom_sum_eq (x := q) (ne_of_lt hq1) n
    have h1 : q - 1 ≠ 0 := by linarith
    have h2 : 1 - q ≠ 0 := by linarith
    rw [this, div_eq_div_iff h1 h2]
    ring
  rw [hs, div_mul_eq_mul_div]
  apply div_le_div_of_nonneg_right _ (by linarith)
  have : 0 ≤ q ^ n := by positivity
  nlinarith

/-! ### A non-linear model: discrete SIS

`x (n+1) = x n + h * (β * x n * (1 - x n) - γ * x n)`,
the Euler step of the SIS equation with step `h`.  -/

/-- One step of the discrete SIS map. -/
def sisStep (β γ h x : ℝ) : ℝ := x + h * (β * x * (1 - x) - γ * x)

/-- The discrete SIS orbit. -/
def sis (β γ h x₀ : ℝ) : ℕ → ℝ
  | 0 => x₀
  | n + 1 => sisStep β γ h (sis β γ h x₀ n)

/-- The step keeps `x` in `[0, 1]` if the step size is small: `h * (β + γ) ≤ 1`. -/
theorem sisStep_mem {β γ h x : ℝ} (hβ : 0 ≤ β) (hγ : 0 ≤ γ) (hh : 0 ≤ h)
    (hsmall : h * (β + γ) ≤ 1) (hx0 : 0 ≤ x) (hx1 : x ≤ 1) :
    0 ≤ sisStep β γ h x ∧ sisStep β γ h x ≤ 1 := by
  unfold sisStep
  constructor
  · -- x + hβx(1-x) - hγx ≥ x(1 - hγ) ≥ 0
    have : h * γ ≤ 1 := by nlinarith
    nlinarith [mul_nonneg (mul_nonneg hh hβ) (mul_nonneg hx0 (sub_nonneg.mpr hx1)),
               mul_nonneg hx0 (sub_nonneg.mpr this)]
  · nlinarith [mul_nonneg hh hγ, mul_nonneg (mul_nonneg hh hγ) hx0,
               mul_nonneg (sub_nonneg.mpr hx1) (sub_nonneg.mpr hsmall),
               mul_nonneg (mul_nonneg hh hβ) (mul_nonneg (sub_nonneg.mpr hx1) (sub_nonneg.mpr hx1)),
               mul_nonneg hh hβ]

/-- The orbit stays in `[0,1]` — by induction on `n`. -/
theorem sis_mem {β γ h x₀ : ℝ} (hβ : 0 ≤ β) (hγ : 0 ≤ γ) (hh : 0 ≤ h)
    (hsmall : h * (β + γ) ≤ 1) (hx0 : 0 ≤ x₀) (hx1 : x₀ ≤ 1) (n : ℕ) :
    0 ≤ sis β γ h x₀ n ∧ sis β γ h x₀ n ≤ 1 := by
  induction n with
  | zero => exact ⟨hx0, hx1⟩
  | succ n ih => exact sisStep_mem hβ hγ hh hsmall ih.1 ih.2

/-- **Below threshold** (`β ≤ γ`) the infected fraction never rises. -/
theorem sis_antitone {β γ h x₀ : ℝ} (hβ : 0 ≤ β) (hγ : 0 ≤ γ) (hh : 0 ≤ h)
    (hsmall : h * (β + γ) ≤ 1) (hx0 : 0 ≤ x₀) (hx1 : x₀ ≤ 1) (hth : β ≤ γ) :
    Antitone (sis β γ h x₀) := by
  apply antitone_nat_of_succ_le
  intro n
  obtain ⟨h0, h1⟩ := sis_mem hβ hγ hh hsmall hx0 hx1 n
  show sisStep β γ h (sis β γ h x₀ n) ≤ sis β γ h x₀ n
  unfold sisStep
  set x := sis β γ h x₀ n
  have : β * x * (1 - x) - γ * x ≤ 0 := by
    nlinarith [mul_nonneg h0 h0, mul_nonneg hβ (mul_nonneg h0 h0), mul_nonneg h0 (sub_nonneg.mpr hth)]
  nlinarith [mul_nonpos_of_nonneg_of_nonpos hh this]

/-- The endemic fixed point `x* = 1 - γ/β` is a fixed point of the step. -/
theorem sis_fixed {β γ h : ℝ} (hβ : β ≠ 0) :
    sisStep β γ h (1 - γ / β) = 1 - γ / β := by
  unfold sisStep
  field_simp
  ring

/-- … and it lies in `(0, 1)` exactly when `β > γ`. -/
theorem endemic_pos_iff {β γ : ℝ} (hβ : 0 < β) : 0 < 1 - γ / β ↔ γ < β := by
  rw [sub_pos, div_lt_one hβ]

end EpiLean.Iteration
