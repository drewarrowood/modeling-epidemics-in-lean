# Difference equations, iteration and induction

Ross's 1911 equation is static: it describes a balance, not how one gets there. This chapter turns to *dynamics* in the simplest form, a difference equation that steps from one generation, or one day, to the next. The Lean side introduces recursive definitions and proof by induction; the mathematical side is the oldest threshold argument there is: below one, a geometric sequence dies out. The Lean file is `EpiLean/Iteration.lean`; the Fortran is `fortran/generations.f90`. (These generation models are modern teaching models, not Ross's; Ross's own time-dependent equations of 1916–17 are differential equations, on which see Chapter 4.)

## The generation model

Suppose each case in generation $n$ gives rise, on average, to $q$ cases in generation $n+1$. Then
$$
I_{n+1} = q\, I_n, \qquad I_0 \text{ given}.
$$
Nothing could be simpler, and yet the whole idea of a threshold is here: if $q < 1$ the cases fade away, if $q > 1$ they multiply. In Lean a sequence is a function `ℕ → ℝ`, and we define this one by *recursion* on the natural numbers:

{{lean Iteration.lean def gen}}

The two lines after `def` are *pattern-matching equations*: a natural number is either `0` or `n + 1` for some `n`, and we say what `gen` does in each case. Lean checks that the recursion terminates (here obviously: `n + 1` calls `n`). The two `@[simp]` lemmas restate the equations so that the simplifier can use them:

{{lean Iteration.lean theorem gen_zero}}

{{lean Iteration.lean theorem gen_succ}}

## Proof by induction

The closed form $I_n = q^n I_0$ is proved by induction on $n$:

{{lean Iteration.lean theorem gen_eq}}

The `induction n with` tactic produces two goals, one for each pattern. In the `zero` case, `simp` reduces `gen q I₀ 0 = q^0 * I₀` to `I₀ = I₀`. In the `succ` case the hypothesis `ih : gen q I₀ n = q^n * I₀` (the *induction hypothesis*) is available; we rewrite with the recursion equation, then with `ih`, then with `pow_succ : q^(n+1) = q^n * q`, and `ring` tidies up.

With the closed form in hand, the qualitative facts follow. Non-negative data stay non-negative:

{{lean Iteration.lean theorem gen_nonneg}}

Below threshold the sequence never increases. `Antitone f` means $m \le n \Rightarrow f(n) \le f(m)$; Mathlib's `antitone_nat_of_succ_le` reduces this, for sequences, to checking one step at a time:

{{lean Iteration.lean theorem gen_antitone}}

Strictly below threshold it tends to zero. `Filter.Tendsto f atTop (nhds 0)` is Mathlib's way of writing $\lim_{n\to\infty} f(n) = 0$; the proof borrows the library fact that $q^n \to 0$ for $0 \le q < 1$ and multiplies by the constant $I_0$:

{{lean Iteration.lean theorem gen_tendsto_zero}}

Above threshold a positive seed grows strictly:

{{lean Iteration.lean theorem gen_strictMono}}

And the total number of cases ever caused by a sub-threshold chain is bounded: the geometric series gives at most $I_0/(1-q)$.

{{lean Iteration.lean theorem total_le}}

Here `∑ k ∈ Finset.range n, …` is the finite sum over $k = 0, \dots, n-1$, and `geom_sum_eq` is Mathlib's formula $\sum_{k<n} q^k = (q^n - 1)/(q - 1)$. This bound is worth remembering: below threshold an introduced infection still causes cases, about $1/(1-q)$ times the seed, and near $q = 1$ that is a great many.

## A non-linear model: discrete SIS

Linear models grow without limit above threshold, which no real epidemic does. The next simplest model has people moving from susceptible to infected and back again (SIS, suitable for infections that confer no lasting immunity). Let $x_n \in [0, 1]$ be the infected fraction on day $n$, $\beta$ the contact rate and $\gamma$ the recovery rate, and take one Euler step of size $h$ of the differential equation $x' = \beta x(1-x) - \gamma x$:
$$
x_{n+1} = x_n + h\bigl(\beta x_n (1 - x_n) - \gamma x_n\bigr).
$$

{{lean Iteration.lean def sisStep}}

{{lean Iteration.lean def sis}}

The first thing to check about any discrete model is that it does not produce nonsense, such as a negative fraction. That is true provided the step is small enough, $h(\beta + \gamma) \le 1$:

{{lean Iteration.lean theorem sisStep_mem}}

and then, by induction, for the whole orbit:

{{lean Iteration.lean theorem sis_mem}}

This is a typical pattern. The one-step lemma carries the algebra; the orbit lemma is three lines, because `induction` hands us the previous step's bounds as `ih.1` and `ih.2`.

Now the threshold. If $\beta \le \gamma$, each step can only lower $x$:

{{lean Iteration.lean theorem sis_antitone}}

`set x := …` gives a short name to a long expression, which makes the goal readable. Above threshold, $\beta > \gamma$, there is an endemic fixed point $x^* = 1 - \gamma/\beta$, which lies in $(0,1)$ exactly in that case:

{{lean Iteration.lean theorem sis_fixed}}

{{lean Iteration.lean theorem endemic_pos_iff}}

## The same models in Fortran and C++

The Lean theorems say what *must* happen. To see what *does* happen for particular numbers, we iterate in Fortran and again in C++. The main loop is a direct transcription of the recursions; the SIS step is a `pure` internal function in Fortran and an ordinary function in C++:

{{fortran generations.f90 lines 12-20}}

{{fortran generations.f90 lines 37-41}}

{{cpp generations.cpp lines 14-31}}

The Fortran program also tests, with the whole-array comparison `all(lo(1:) <= lo(:nmax-1))`, that the sub-threshold sequences never increase; the C++ does the same with `std::is_sorted`. The two programs print in the same format, and their output is identical:

{{output generations}}

Each line ties back to a theorem. With $q = 0.8$ the cases fall by a factor of about ten every ten generations (`gen_eq`: $0.8^{10} \approx 0.107$), the sequence never rises (`gen_antitone`), and the total over 40 generations is $499.93$, just under the proved bound $I_0/(1-q) = 500$ (`total_le`). With $q = 1.25$ it explodes (`gen_strictMono`). In the SIS model with $\beta = 0.08 \le \gamma = 0.1$ the infected fraction declines monotonically (`sis_antitone`), slowly because it is only just below threshold; with $\beta = 0.3$ it climbs towards $x^* = 2/3$ (`sis_fixed`, `endemic_pos_iff`), having reached $0.652$ by day 40.

![Left: the linear generation model below and above threshold (log scale). Right: discrete SIS, $\gamma = 0.1$, $h = 1$. Computed by `generations.f90`.](../figures/generations.pdf){width=100%}

Notice the division of labour. The compiled programs' `T` for "non-increasing" is a check of 40 particular numbers in floating point; the Lean theorem is a statement about every $n$, every admissible $\beta \le \gamma$ and every starting value, in exact arithmetic. The numerical run cannot prove the theorem, but it can catch a theorem that was stated wrongly: if the simulation had risen, the hypotheses would have to be wrong somewhere.

*Sheet MosquitoMan* of the workbook iterates a two-population version of the same idea (humans and mosquitoes), which we will meet properly in Chapter 5.

## Exercise

Exercise 3.1: two steps of the generation model. One `ring` suffices; then try proving `gen q I₀ 2 = q^2 * I₀` directly from `gen_succ` without using `gen_eq`.
