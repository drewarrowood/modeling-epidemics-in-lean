# Ross's critical value (1911)

This chapter formalises one equation: the *static malaria equation* that Ross printed in the Notes to the second edition of *The Prevention of Malaria* (1911). We define it in Lean, prove the threshold property that Ross read off from it, prove how the threshold depends on the biting rate, and check his printed numbers. The Lean file is `EpiLean/RossStatic.lean`; the Fortran program is `fortran/ross_static.f90`; the spreadsheet is *Sheet Ross1911*.

## What is on the page, and what is not

The source is Ross, *The Prevention of Malaria*, 2nd ed. (London: John Murray, 1911), Notes, §13, "The Static Malaria Equation", printed pp. 673–674. The text used here is the OCR of the London School of Hygiene and Tropical Medicine copy on archive.org, read for this book, with the definitions of $A$, $B$ and $C$ and the small table on p. 674 checked against the page image by a colleague on the house shelf (Kolmogorov's notes, `ross-seed/kolmogorov/1911-critical-value.md`). The constants on p. 673 are taken from the OCR and have not been checked against the image; treat them as OCR readings.

On those pages Ross substitutes his chosen constants into a more general equation derived earlier in the Notes, neglects two small quantities "when bracketed with unity", and obtains what he numbers equation (ag):
$$
\frac{z}{p} \;=\; \frac{A - BC}{A + C}.
$$
Here $p$ is the human population, $z$ the number infected, and $A$ is, in his words and italics, "the number of *female* Anophelines per man present at *any one moment*" (p. 674). The constants are $B = N'/(b'f)$ and $C = r/(b'f')$, so that
$$
BC \;=\; \frac{N' r}{b'^2 f f'},
$$
where $b'$ is what he calls the biting factor (per minute in his units) and $N'$, $r$, $f$, $f'$ are further constants of his model. Their exact meanings are set out earlier in his Notes, which this book has not read closely; we use only the algebra, and we note that in his notation primed letters belong to the mosquito side and unprimed ones to the human side.

Ross then says (p. 674):

> "The value of A when z = o, that is A = BC, may be called its critical value, because it gives the maximum number of Anophelines per man which may be present without spreading malaria."

(The "o" is the OCR's reading of a zero.) That is the whole of the claim. Three things are *not* on the page and must not be put there: the words "reproduction number"; the symbol $R_0$; and any statement that the result holds outside his assumptions. His equation is a steady-state (equilibrium) result, with constant rates, and with every man equally exposed to every mosquito.

> *Ross:* I called it a critical value, and I meant a number of mosquitoes. If a later man prefers to count cases begotten by cases, he is welcome, but it is his framing, and he must sign it.

## The definition in Lean

We define the right-hand side of (ag) as a function of three real numbers:

{{lean RossStatic.lean def prevalence}}

{{lean RossStatic.lean def critical}}

The keyword `noncomputable` appears because division of real numbers cannot be run as a program; it changes nothing about proofs. Notice that the definition says nothing about $A \ge 0$ or $C > 0$. In Lean, `x / 0 = 0` by convention, so `prevalence` is a total function; the hypotheses we need will be stated in the theorems, which is where they belong.

The first fact is immediate: at the critical value the formula gives zero.

{{lean RossStatic.lean theorem prevalence_at_critical}}

`simp` (the simplifier) unfolds the definitions, sees `B*C - B*C = 0`, and `0 / anything = 0`.

## The threshold theorem

Ross says that above the critical value malaria persists and below it it does not. In the equation this is the statement that $z/p > 0$ exactly when $A > BC$. It needs two hypotheses: $A \ge 0$ (a count of mosquitoes) and $C > 0$ (so the denominator $A + C$ is positive).

{{lean RossStatic.lean theorem prevalence_pos_iff}}

Read the proof line by line.

1. `have hden : 0 < A + C := by linarith` records a fact we will need, proved from `hA` and `hC`.
2. `unfold` replaces the defined names by their definitions.
3. `rw [div_pos_iff_of_pos_right hden]` rewrites the goal `0 < (A - B*C)/(A + C)` into `0 < A - B*C`, using the Mathlib lemma that, for a positive denominator, a quotient is positive iff its numerator is. `rw` is the rewriting tactic: given an equation or an `↔`, it replaces the left side by the right side in the goal.
4. `constructor <;> intro h <;> linarith` splits the `↔` into two implications and closes both with `linarith`. The combinator `<;>` means "do the next tactic to every goal produced".

Below the critical value the formula is negative, which is how Ross can say that no positive number of infected people is in equilibrium there:

{{lean RossStatic.lean theorem prevalence_neg_of_lt}}

Two more properties are worth having. The proportion infected never reaches one, and it increases with the number of mosquitoes:

{{lean RossStatic.lean theorem prevalence_lt_one}}

{{lean RossStatic.lean theorem prevalence_strictMonoOn}}

`StrictMonoOn f S` is Mathlib's "f is strictly increasing on the set S"; `Set.Ici 0` is the interval $[0, \infty)$. The proof clears the denominators with `div_lt_div_iff₀` (for positive denominators, $a/b < c/d \iff ad < cb$) and then hands the resulting polynomial inequality to `nlinarith`, supplying the products it should consider.

## The biting factor enters squared

Because $B$ and $C$ each carry a factor $1/b'$, their product carries $1/b'^2$. Ross notices this at once: the critical value "is largely influenced by the biting factor" (p. 674). In Lean we define the critical value in terms of the original constants and prove the scaling law.

{{lean RossStatic.lean def criticalOf}}

{{lean RossStatic.lean theorem criticalOf_eq}}

{{lean RossStatic.lean theorem criticalOf_scale}}

If mosquitoes bite one tenth as often, ten-squared, that is a hundred, times as many mosquitoes are needed to keep malaria going. This is the feature that Macdonald later carried into his reproduction number, where the human biting rate appears squared (Chapter 5). Saying that the squared biting rate is already in Ross's 1911 equation is fair; saying that Ross wrote Macdonald's formula is not.

## Checking Ross's numbers

Ross's constants on p. 673, as the OCR reads them, are $N' = 0.0001016$, $r = 0.00000538$, $f = 1/4$, $f' = 1/3$. He gives $BC = 0.000\,000\,006\,559\,296/b'^2$, and then two cases: $b' = 0.0001$ per minute, which he calls "a probable but high standard", gives a critical value of $0.6559$ Anophelines per man; $b' = 0.00001$ gives $65.59$. Lean can check this arithmetic exactly:

{{lean RossStatic.lean theorem ross_coefficient}}

{{lean RossStatic.lean theorem ross_numbers}}

`norm_num` treats the decimal literals as exact rationals, so these are exact identities, not floating-point approximations. They confirm that the OCR'd constants reproduce his coefficient, which is mild evidence that the OCR has read them correctly.

The same numbers by Fortran. The program uses double precision (`real64` from the intrinsic module `iso_fortran_env`), named constants, and an array of biting factors:

{{fortran ross_static.f90 lines 1-25}}

The C++ program `cpp/ross_static.cpp` packages those constants in a `struct` and does the same arithmetic:

{{cpp ross_static.cpp lines 11-24}}

The two programs print in the same format, and their output is identical:

{{output ross_static}}

The last column of the first table is Ross's critical value: $0.6559$ at $b' = 10^{-4}$ and $65.59$ at $b' = 10^{-5}$, as printed. The second table shows the equilibrium $z/p$ at $b' = 10^{-4}$: negative (no endemic state) at $A = 0$, then rising through zero at $A = 0.6559$ and approaching, but never reaching, one, exactly as `prevalence_strictMonoOn` and `prevalence_lt_one` say it must. Figure 1 plots it. On *Sheet Ross1911* you can type a different $b'$ into the yellow input cell and watch $BC$ change by the inverse square.

![Ross's equation (ag) at $b' = 10^{-4}$ per minute, computed by `ross_static.f90`. The dashed line is the critical value $A = BC$.](../figures/ross_static.pdf){width=85%}

Ross's constants are, by his own description, probable estimates, used to illustrate. They are not measured thresholds for any place, and Chapter 6 returns to what it would take to measure $b'$.

## Where the equation came from

Ross's equation is the end of an algebraic reduction that we have not formalised: we have taken (ag) as given and proved things about it. Chapter 5 shows that a modern two-population model, of the kind later called Ross–Macdonald, has an endemic equilibrium of exactly the same *shape*, $(m - BC)/(m + C)$, with $m$ the mosquitoes per person. That is a small reconstruction, proved in Lean; the correspondence of symbols there is ours, not Ross's.

> *Ross:* For the record, since a book of mine ought to keep it straight. In 1897 I found pigmented cells in the stomach walls of two mosquitoes fed on malarial blood. In 1898 I followed the parasite of bird malaria through what I then called "grey mosquitos" (the title of my Calcutta report of that year says so), into the salivary glands and to fresh birds. That those grey mosquitoes were *Culex* is a later identification, not my word at the time. The full cycle of human malaria in *Anopheles* was worked out by Grassi, Bignami and Bastianelli in Rome in 1898. And many of the dissections were done by my Indian assistants as well as by me.

## Exercise

Exercise 2.1: show that the prevalence is zero *only* at the critical value (given $A \ge 0$, $C > 0$). Hint: `div_eq_zero_iff`.
