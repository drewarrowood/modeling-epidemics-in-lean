/-
  Chapter 4 — The Kermack–McKendrick SIR model (1927, special case).

  We do not construct solutions.  We *assume* functions `S I R : ℝ → ℝ`
  with the stated derivatives (an "SIR solution") and prove facts that
  every such solution must have.
-/
import Mathlib.Tactic
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.Calculus.MeanValue

namespace EpiLean.SIR

/-- A solution of the SIR equations with rates `β γ`:
  `S' = -β S I`,  `I' = β S I - γ I`,  `R' = γ I`. -/
structure Solution (β γ : ℝ) where
  S : ℝ → ℝ
  I : ℝ → ℝ
  R : ℝ → ℝ
  dS : ∀ t, HasDerivAt S (-(β * S t * I t)) t
  dI : ∀ t, HasDerivAt I (β * S t * I t - γ * I t) t
  dR : ∀ t, HasDerivAt R (γ * I t) t

variable {β γ : ℝ}

/-- The total `N = S + I + R` has derivative zero. -/
theorem total_hasDerivAt (sol : Solution β γ) (t : ℝ) :
    HasDerivAt (fun t => sol.S t + sol.I t + sol.R t) 0 t := by
  have h := ((sol.dS t).add (sol.dI t)).add (sol.dR t)
  convert h using 1
  ring

/-- Hence the total population is constant in time. -/
theorem total_const (sol : Solution β γ) (t₁ t₂ : ℝ) :
    sol.S t₁ + sol.I t₁ + sol.R t₁ = sol.S t₂ + sol.I t₂ + sol.R t₂ := by
  have hd : Differentiable ℝ (fun t => sol.S t + sol.I t + sol.R t) :=
    fun t => (total_hasDerivAt sol t).differentiableAt
  exact is_const_of_deriv_eq_zero hd (fun t => (total_hasDerivAt sol t).deriv) t₁ t₂

/-- The Kermack–McKendrick invariant `V = S + I - (γ/β) log S`. -/
noncomputable def V (sol : Solution β γ) (t : ℝ) : ℝ :=
  sol.S t + sol.I t - γ / β * Real.log (sol.S t)

/-- Wherever `S t ≠ 0`, the invariant has zero derivative. -/
theorem V_hasDerivAt (sol : Solution β γ) (hβ : β ≠ 0) (t : ℝ) (hS : sol.S t ≠ 0) :
    HasDerivAt (V sol) 0 t := by
  have hlog := (sol.dS t).log hS
  have h := ((sol.dS t).add (sol.dI t)).sub (hlog.const_mul (γ / β))
  unfold V
  convert h using 1
  field_simp
  ring

/-- If `S` stays positive, `V` is constant along the whole solution. -/
theorem V_const (sol : Solution β γ) (hβ : β ≠ 0) (hS : ∀ t, 0 < sol.S t)
    (t₁ t₂ : ℝ) : V sol t₁ = V sol t₂ := by
  have hd : Differentiable ℝ (V sol) :=
    fun t => (V_hasDerivAt sol hβ t (hS t).ne').differentiableAt
  exact is_const_of_deriv_eq_zero hd
    (fun t => (V_hasDerivAt sol hβ t (hS t).ne').deriv) t₁ t₂

/-- `S` never increases while `S` and `I` are non-negative. -/
theorem S_antitone (sol : Solution β γ) (hβ : 0 ≤ β)
    (hS : ∀ t, 0 ≤ sol.S t) (hI : ∀ t, 0 ≤ sol.I t) : Antitone sol.S := by
  apply antitone_of_deriv_nonpos (fun t => (sol.dS t).differentiableAt)
  intro t
  rw [(sol.dS t).deriv]
  have := mul_nonneg (mul_nonneg hβ (hS t)) (hI t)
  linarith

/-- **Threshold for initial growth.**  With `I t > 0`, `β, γ > 0`, the
number infected is rising at `t` exactly when `S t · β / γ > 1`. -/
theorem I_rising_iff (sol : Solution β γ) (hγ : 0 < γ) (t : ℝ)
    (hI : 0 < sol.I t) :
    0 < deriv sol.I t ↔ 1 < sol.S t * β / γ := by
  rw [(sol.dI t).deriv, one_lt_div hγ]
  constructor
  · intro h
    have : 0 < (β * sol.S t - γ) * sol.I t := by linarith
    have := (pos_iff_pos_of_mul_pos this).mpr hI
    linarith
  · intro h
    have : 0 < (sol.S t * β - γ) * sol.I t := mul_pos (by linarith) hI
    linarith

/-- Once `S` has fallen below `γ / β`, `I` can only fall. -/
theorem I_falling_of (sol : Solution β γ) (hβ : 0 < β) (t : ℝ)
    (hI : 0 ≤ sol.I t) (hS : sol.S t ≤ γ / β) : deriv sol.I t ≤ 0 := by
  rw [(sol.dI t).deriv]
  have : β * sol.S t ≤ γ := by rwa [le_div_iff₀ hβ, mul_comm] at hS
  nlinarith

end EpiLean.SIR
