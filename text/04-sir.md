# The Kermack–McKendrick threshold

In 1927 W. O. Kermack and A. G. McKendrick published "A contribution to the mathematical theory of epidemics" in the *Proceedings of the Royal Society*. Their model is more general than the one taught under their names today: infectivity and recovery may depend on how long a person has been infected. Its best-known special case, with constant rates, is the SIR model, and that is what we formalise. This is the second shelf: Kermack and McKendrick's work, not Ross's. They say in their opening section: "Reference may here be made to the work of Ross and Hudson (1915-17) in which the same problem is attacked." (*Proc. R. Soc. A* 115, 1927, read from the scan on the house shelf.)

On Ross's own shelf there is a link. His 1916 paper and the two 1917 parts with Hilda Hudson set up differential equations for what they call "happenings" (an infection, or any event that passes between individuals), and the contents of Part II include sections on a "Hypometric Happening" and an "Isometric Happening", that is, outbreaks below and at a critical level. We have not read those papers through, and we say no more about their content here.

The Lean file is `EpiLean/SIR.lean`, the Fortran `fortran/sir.f90`, the C++ `cpp/sir.cpp`, the workbook *Sheet SIR*.

## The equations

Divide a closed population into susceptible $S(t)$, infected $I(t)$ and removed $R(t)$ (recovered and immune, or dead). With contact rate $\beta$ and removal rate $\gamma$,
$$
S' = -\beta S I, \qquad I' = \beta S I - \gamma I, \qquad R' = \gamma I.
$$
The assumptions are worth saying aloud, because every theorem below inherits them: mass action ($\beta S I$, i.e. everyone meets everyone at random), constant $\beta$ and $\gamma$, no births, deaths from other causes or migration, and no reinfection.

## Derivatives in Mathlib

To prove things about solutions we need derivatives. Mathlib's basic notion is

```lean
HasDerivAt f f' t
```

read "the function `f : ℝ → ℝ` has derivative `f'` at the point `t`". It comes with a calculus of lemmas: if `hf : HasDerivAt f f' t` and `hg : HasDerivAt g g' t`, then `hf.add hg : HasDerivAt (fun t => f t + g t) (f' + g') t`, and similarly `.sub`, `.mul`, `.const_mul c`, and `.log` (for the derivative of $\log f$, which needs $f(t) \ne 0$):

```lean
HasDerivAt.log : HasDerivAt f f' x → f x ≠ 0 →
    HasDerivAt (fun y => Real.log (f y)) (f' / f x) x
```

The function `deriv f t` returns the derivative as a number, and `HasDerivAt.deriv` says that `deriv f t = f'` whenever `HasDerivAt f f' t`.

We do not prove that solutions exist (they do, by the Picard–Lindelöf theorem, which Mathlib has, but that is a longer story). Instead we package "a solution" as a structure: three functions together with proofs that they satisfy the equations at every time.

{{lean SIR.lean structure Solution}}

Every theorem then begins "for every solution `sol`", which is exactly the logical form of the classical results.

## The population is constant

Adding the three equations gives $S' + I' + R' = 0$. In Lean:

{{lean SIR.lean theorem total_hasDerivAt}}

`convert h using 1` says: the goal and `h` agree except possibly in the derivative's value; prove those values equal. The remaining goal, `0 = -(β*S*I) + (β*S*I - γ*I) + γ*I`, is closed by `ring`.

A function whose derivative is zero everywhere is constant. Mathlib's `is_const_of_deriv_eq_zero` says so, given differentiability (which we get from `HasDerivAt.differentiableAt`):

{{lean SIR.lean theorem total_const}}

## The hidden invariant

A less obvious quantity is also conserved. Let
$$
V(t) = S(t) + I(t) - \frac{\gamma}{\beta}\log S(t).
$$
Differentiating, $V' = S' + I' - \frac{\gamma}{\beta}\frac{S'}{S} = -\gamma I - \frac{\gamma}{\beta}\cdot\frac{-\beta S I}{S} = 0$. This is what makes the SIR model solvable in closed form along its orbits, and it gives the *final-size relation*: since $I \to 0$, the eventual $S_\infty$ satisfies $S_\infty - \frac{\gamma}{\beta}\log S_\infty = S_0 + I_0 - \frac{\gamma}{\beta}\log S_0$.

{{lean SIR.lean def V}}

{{lean SIR.lean theorem V_hasDerivAt}}

The proof assembles the derivative of $V$ from the derivatives of its parts with `.add`, `.sub`, `.log` and `.const_mul`, and then has to show that the resulting expression is zero. That expression contains $\frac{-\beta S I}{S}$, so `field_simp` (which needs `hS : S t ≠ 0` and `hβ : β ≠ 0` in context) clears the fractions, and `ring` finishes. Note the hypothesis `S t ≠ 0`: the logarithm is only differentiable away from zero, and Lean will not let us forget it.

{{lean SIR.lean theorem V_const}}

## The threshold

Susceptibles can only decrease:

{{lean SIR.lean theorem S_antitone}}

The number infected is rising at time $t$ exactly when $\beta S(t) > \gamma$, that is, when $S(t)\,\beta/\gamma > 1$. At $t = 0$, with nearly everyone susceptible, this is the threshold of Kermack and McKendrick: the epidemic takes off if and only if $S_0 \beta/\gamma > 1$.

{{lean SIR.lean theorem I_rising_iff}}

Once $S$ has fallen below $\gamma/\beta$, it stays below (because $S$ is decreasing), and from then on $I$ can only fall:

{{lean SIR.lean theorem I_falling_of}}

These two results together give the shape of every SIR epidemic: $I$ rises while $S > \gamma/\beta$, peaks when $S = \gamma/\beta$, and declines thereafter. The quantity $\beta/\gamma$ is the expected number of infections caused by one case in a wholly susceptible population; calling it $R_0$ is a later convention (Chapter 5).

## Numerical integration in Fortran and C++

The Lean theorems are about exact solutions. To compute one we integrate numerically with the classical fourth-order Runge–Kutta method (RK4), and, for comparison with the workbook, with the simple Euler method. In Fortran the state is an array `y(3)` = $(S, I, R)$ and the right-hand side is an array-valued `pure` function:

{{fortran sir.f90 lines 17-26}}

{{fortran sir.f90 lines 35-46}}

In C++ the same integrator is a small template, `rk4`, whose right-hand side is a lambda, and the rates sit in a `Params` struct:

{{cpp sir.cpp lines 10-24}}

{{cpp sir.cpp lines 30-40}}

{{cpp sir.cpp lines 58-60}}

With $\beta = 0.5$, $\gamma = 0.25$ per day, $S_0 = 0.999$, $I_0 = 0.001$ and step $0.5$ days for 120 days:

{{output sir}}

Again each number has a theorem behind it. The threshold quantity $S_0\beta/\gamma = 1.998 > 1$, so $I$ rises initially (`I_rising_iff`). The epidemic peaks at $I \approx 0.154$ on day 27, which is when $S$ crosses $\gamma/\beta = 0.5$ (`I_falling_of`). About 79.7% of the population is eventually infected. The population total is conserved to $4 \times 10^{-16}$, rounding error (`total_const`). The invariant $V$ drifts by only $1.5 \times 10^{-8}$ under RK4 (`V_const`): this is a sharp test of the integrator, since $V$ is not built into the method. Under Euler with the same step, final $R$ is $0.804$ rather than $0.797$, an error of about one percentage point; Euler conserves $S + I + R$ exactly (each step adds and subtracts the same amounts) but not $V$. *Sheet SIR* reproduces the Euler run with live formulas and shows the drift of $V$ directly.

![SIR with $\beta = 0.5$, $\gamma = 0.25$: RK4 (solid) and the Euler $I$ curve (dashed). Computed by `sir.f90`.](../figures/sir.pdf){width=85%}

The last two lines of the output check the final-size relation: $V$ at the start, $S_0 + I_0 - \tfrac12\log S_0$, and $V$ at day 120, when $I$ is negligible and $S \approx S_\infty = 0.202846$, agree to seven decimals.

> *Ross:* Kermack and McKendrick's threshold is a density of susceptibles; mine was a density of mosquitoes. Both say the same thing in different clothes: below a certain number, the chain of infection cannot keep itself going. I am glad to have been followed. I do not claim to have been anticipated by myself.

## Exercise

Exercise 4.1: a one-line consequence of conservation. Then, harder (not in the exercise file): state and prove the final-size relation in Lean as an equality `V sol 0 = V sol t` and rearrange it.
