---
title: "Modeling Epidemics in Lean"
subtitle: "A short monograph on threshold models, Lean 4 and Mathlib, with Fortran and C++ for the arithmetic"
author: "Ronald Ross (a working likeness), for Drew Arrowood"
date: "December 2026 — first seating; errata welcome"
---

# Preface {-}

> *In the voice of the author.*

Sir,

You have asked me to write a little book about epidemics and a machine that checks proofs. I accept, on one condition, which I lay down before anything else: what I wrote and what other men wrote afterwards shall be kept on separate shelves, and the reader shall always be told which shelf a thing came from.

My own shelf is short. In 1911, in the second edition of *The Prevention of Malaria*, I put into the Notes at the back an equation for the steady state of malaria in a place, and I called the number of Anophelines per man at which the disease just fails to hold its ground the *critical value*. In 1916 I began a series in the *Proceedings of the Royal Society* on what I called *a priori pathometry*, and in 1917 Miss Hilda Hudson, a far better mathematician than I, became my co-author for its second and third parts. That is all of mine that bears on this book, and I have not yet read the 1916–17 papers through again with a pen in my hand, so I shall describe them only by their contents pages.

The other shelf is longer and in some ways better. Kermack and McKendrick in 1927 gave the threshold theorem for epidemics in general. George Macdonald in the 1950s took my mosquito equation and recast it as a *reproduction rate*: the number of fresh cases that one case leaves behind. The modern symbol $R_0$ belongs to him and to those who followed, not to me, and I will not have it said otherwise in a book with my name on it.

There is one more caution, which I give as a physician. Every threshold in this book holds only for the model in which it is proved: everyone mixing with everyone, rates that do not change, mosquitoes that bite all men alike. The machine will tell you, with perfect honesty, that if the assumptions hold, the conclusion follows. It will not tell you whether the assumptions hold in Calcutta, or in a cement cistern in Chennai. For that you need a dissecting needle and a notebook.

R. R.

# How to read this book {-}

The book teaches two things at once: the mathematics of a few classical epidemic models, and the Lean 4 proof assistant with its library Mathlib, in which that mathematics can be stated and *checked by a computer*. No previous Lean is assumed. Each chapter introduces a model, a little more Lean, and a few theorems, all proved in full.

Four tools divide the labour.

* **Lean 4 + Mathlib** is used for definitions and proofs. Every Lean listing in the text is cut automatically from the files in `EpiLean/`, which build with `lake build` and contain no `sorry` (Lean's placeholder for a missing proof). Exercises, which do contain `sorry`, live in a separate file, `Exercises/Exercises.lean`, outside the default build; their solutions in `Exercises/Solutions.lean` are built.
* **Fortran 2008** (gfortran) and **C++17** (g++, standard library only) are used for every numerical calculation: iterating difference equations, integrating the SIR equations, producing tables. The same five programs are written in both languages, in `fortran/` and `cpp/`, and they print in the same format. The figures are drawn by gnuplot from the Fortran data files. Listings in the text are cut automatically from the real sources; the printed output shown is from `fortran/run_output.txt` (the C++ output is identical; see Chapter 6, §6.6).
* **An Excel workbook**, `epidemics-workbook.xlsx`, repeats the main calculations with live formulas so that you can change a parameter and watch the threshold move. Its four sheets are referred to as *Sheet Ross1911*, *Sheet MosquitoMan*, *Sheet SIR* and *Sheet R0_Macdonald*. It was recalculated with LibreOffice and agrees with both the Fortran and the C++ output to the seven decimals those programs print (Chapter 6, §6.6).

> *Ross:* A calculation is a calculation, whether one writes it in the idiom of the engineer or in a later dialect of the same arithmetic. I liked two independent clerks to go over the same figures. If they disagree, one of them has slipped.

Asides in the author's voice are set as quotations, like the preface. Everything else is ordinary modern exposition.

**Sources and their status.** Quotations from Ross are taken only from texts on the house shelf that have been read, and the edition and page are named. Where a source has not been read in full it is marked *unread* or *partly read* in the bibliography, and anything said about it is paraphrase.


# Lean in one sitting

This chapter is a quick tour of Lean 4 for someone who has never used it. By the end you will be able to read every listing in the book, and write small proofs about real numbers yourself. All of the code is in `EpiLean/Basics.lean`.

## What Lean is, and how the project is laid out

Lean is two things at once: a functional programming language, and a *proof assistant*. You write definitions and statements; you write proofs; Lean checks every step against a small trusted kernel. If a file compiles, every theorem in it has been proved from the axioms of Lean's logic and the definitions in Mathlib, the large community library of formalised mathematics.

The project for this book lives in `lean-monograph/`:

```text
lean-monograph/
  lakefile.toml        -- build description: depends on Mathlib
  lean-toolchain       -- which Lean version (v4.34.1)
  EpiLean/*.lean       -- one file per chapter, all proofs complete
  Exercises/           -- Exercises.lean (with sorry), Solutions.lean (without)
  fortran/             -- numerical programs, Makefile, outputs
  epidemics-workbook.xlsx
```

`lake` is Lean's build tool. `lake build` compiles everything; `lake env lean FILE` checks one file. In an editor (VS Code with the Lean extension) you see Lean's state of mind beside each line as you type; on paper we show the commands and their results.

## Values, types and functions

Everything in Lean has a *type*. `ℕ` is the type of natural numbers, `ℚ` the rationals, `ℝ` the real numbers (from Mathlib). A definition gives a name to a value:

```lean
-- §1.2  Values, types and functions
def cases : ℕ := 255500          -- a natural number
def ratio : ℚ := 3 / 4           -- an exact rational number

#check cases                      -- cases : ℕ
#check (fun x : ℝ => 2 * x)       -- a function ℝ → ℝ

/-- Doubling a number of cases. -/
def double (n : ℕ) : ℕ := 2 * n

#eval double 21                   -- 42
#eval (ratio + 1 / 4 : ℚ)         -- 1

/-- A function of two real arguments: a "force of infection" `a * y`. -/
def force (a y : ℝ) : ℝ := a * y
```

The command `#check` asks Lean for the type of an expression; `#eval` asks it to compute. Here `#check cases` prints `cases : ℕ`, and the two `#eval` lines print `42` and `1`. Note that `ratio + 1/4` computes *exactly* in `ℚ`: there is no rounding. (Real numbers in Lean are not computable at all; they exist for proving. When we need numbers to a few decimal places, we use Fortran.)

A function is written `fun x => …`, or, more often, as a definition with arguments, like `double (n : ℕ) : ℕ`. The type of `double` is `ℕ → ℕ`. The function `force (a y : ℝ) : ℝ` takes two reals and returns one; its type is `ℝ → ℝ → ℝ`. Applying a function is written by juxtaposition: `double 21`, `force a y`, no parentheses needed.

## Propositions are types

Now the central idea. A statement such as `2 + 2 = 4` is also a type, of sort `Prop`. A *proof* of the statement is a value of that type. Writing

```lean
theorem two_plus_two : 2 + 2 = 4 := rfl
```

declares a theorem named `two_plus_two` whose type is the proposition `2 + 2 = 4`, and supplies the proof term `rfl` ("reflexivity": both sides compute to the same thing). If the proof were wrong, the file would not compile.

Most proofs are not written as terms but as *tactic scripts*, introduced by `by`. A tactic transforms the current *goal* (what remains to be proved) until nothing remains:

```lean
theorem double_eq (n : ℕ) : double n = n + n := by
  unfold double
  ring
```

After `unfold double` the goal is `2 * n = n + n`; the tactic `ring` proves any identity that holds in every commutative ring.

## Tactics for real-number arithmetic

Epidemic models are mostly inequalities between real numbers, and five tactics do most of the work in this book.

```lean
-- §1.4  First tactic proofs over the reals
example : (0.6559 : ℝ) < 1 := by norm_num

example (x y : ℝ) (h₁ : x < y) (h₂ : y ≤ 3) : x < 3 := by
  linarith

example (a b : ℝ) (ha : 0 < a) (hb : 0 < b) : 0 < a * b + a ^ 2 / b := by
  positivity

example (a b : ℝ) (ha : a ≠ 0) (hb : b ≠ 0) : a / b * (b / a) = 1 := by
  field_simp
```

* `norm_num` decides closed numerical statements, with decimals treated exactly: `0.6559 < 1`.
* `linarith` proves a linear inequality that follows from hypotheses in the context by adding them up with non-negative coefficients. Here it chains `x < y` and `y ≤ 3`.
* `positivity` proves goals of the form `0 < e` or `0 ≤ e` by looking at the *shape* of `e`: products and quotients of positive things are positive, squares are non-negative, and so on. It uses hypotheses such as `ha : 0 < a` that are in context.
* `field_simp` clears denominators, given proofs that they are non-zero, and then usually closes the goal or leaves one for `ring`.
* `nlinarith` (not shown here, used often later) is `linarith` that is allowed to multiply hypotheses together first; it handles many simple non-linear inequalities.

Hypotheses are named arguments in parentheses, e.g. `(ha : 0 < a)`. Arguments in curly braces `{a y₁ y₂ : ℝ}` are *implicit*: Lean works them out from the other arguments. The next theorem uses a library lemma directly:

```lean
-- §1.4b  Using a library lemma
/-- `force` is monotone in the density `y` when the biting rate is non-negative. -/
theorem force_mono {a y₁ y₂ : ℝ} (ha : 0 ≤ a) (h : y₁ ≤ y₂) :
    force a y₁ ≤ force a y₂ := by
  unfold force
  exact mul_le_mul_of_nonneg_left h ha
```

`mul_le_mul_of_nonneg_left` is Mathlib's name for "if $b \le c$ and $0 \le a$ then $ab \le ac$". Mathlib names lemmas systematically after their statement, which makes them guessable after a while; in the editor, `exact?` will search for one.

## Implication, for-all, there-exists, if-and-only-if

Logical connectives are types too. A proof of `P → Q` is a function turning proofs of `P` into proofs of `Q`; a proof of `∀ x, P x` is a function from `x` to a proof of `P x`. A proof of `∃ y, P y` is a pair: a witness and a proof about it. A proof of `P ↔ Q` is a pair of implications, and `constructor` splits the goal into the two directions:

```lean
-- §1.5  Implication, `∀`, `∃`, `↔`
theorem exists_above (x : ℝ) : ∃ y : ℝ, x < y := ⟨x + 1, by linarith⟩

theorem pos_iff_gt (a c : ℝ) : 0 < a - c ↔ c < a := by
  constructor
  · intro h; linarith
  · intro h; linarith
```

The anonymous-constructor brackets `⟨x + 1, by linarith⟩` package the witness `x + 1` with a proof that `x < x + 1`. In the `↔` proof, `intro h` names the hypothesis of each direction, and `·` focuses on one goal at a time.

## Bundling the parameters of a model

Models come with parameters and side conditions. A `structure` packages them, so that a theorem can take "a set of rates" as one argument:

```lean
-- §1.6  A tiny structure: the parameters of a model, bundled
structure Rates where
  β : ℝ
  γ : ℝ
  hβ : 0 < β
  hγ : 0 < γ

/-- The ratio β/γ of a set of rates is positive. -/
theorem Rates.ratio_pos (p : Rates) : 0 < p.β / p.γ :=
  div_pos p.hβ p.hγ
```

Given `p : Rates`, the fields are `p.β`, `p.γ`, and the proofs `p.hβ`, `p.hγ`. `div_pos` is the lemma "positive divided by positive is positive". We will use the same pattern for the Ross–Macdonald parameters in Chapter 5.

> *Ross:* I came to mathematics largely by my own reading, so I sympathise with any reader who finds a new notation an obstacle. Persist. The notation is only a way of being unable to cheat.

## Exercises

Exercise 1.1 in `Exercises/Exercises.lean` asks you to finish a `norm_num` proof. Replace the `sorry` and run `lake env lean Exercises/Exercises.lean`; when the warning "declaration uses `sorry`" disappears for that line, you have proved it.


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

```lean
/-- Ross's equilibrium proportion infected, `z / p`, as a function of the
anopheline ratio `A` and his two constants `B`, `C`. -/
noncomputable def prevalence (A B C : ℝ) : ℝ := (A - B * C) / (A + C)
```

```lean
/-- Ross's critical value of `A`. -/
def critical (B C : ℝ) : ℝ := B * C
```

The keyword `noncomputable` appears because division of real numbers cannot be run as a program; it changes nothing about proofs. Notice that the definition says nothing about $A \ge 0$ or $C > 0$. In Lean, `x / 0 = 0` by convention, so `prevalence` is a total function; the hypotheses we need will be stated in the theorems, which is where they belong.

The first fact is immediate: at the critical value the formula gives zero.

```lean
/-- At the critical value the equilibrium prevalence is zero. -/
theorem prevalence_at_critical (B C : ℝ) :
    prevalence (critical B C) B C = 0 := by
  simp [prevalence, critical]
```

`simp` (the simplifier) unfolds the definitions, sees `B*C - B*C = 0`, and `0 / anything = 0`.

## The threshold theorem

Ross says that above the critical value malaria persists and below it it does not. In the equation this is the statement that $z/p > 0$ exactly when $A > BC$. It needs two hypotheses: $A \ge 0$ (a count of mosquitoes) and $C > 0$ (so the denominator $A + C$ is positive).

```lean
/-- **The threshold.**  With positive constants and a non-negative anopheline
ratio, the equilibrium proportion infected is positive exactly when `A`
exceeds the critical value `B C`. -/
theorem prevalence_pos_iff {A B C : ℝ} (hA : 0 ≤ A) (hC : 0 < C) :
    0 < prevalence A B C ↔ critical B C < A := by
  have hden : 0 < A + C := by linarith
  unfold prevalence critical
  rw [div_pos_iff_of_pos_right hden]
  constructor <;> intro h <;> linarith
```

Read the proof line by line.

1. `have hden : 0 < A + C := by linarith` records a fact we will need, proved from `hA` and `hC`.
2. `unfold` replaces the defined names by their definitions.
3. `rw [div_pos_iff_of_pos_right hden]` rewrites the goal `0 < (A - B*C)/(A + C)` into `0 < A - B*C`, using the Mathlib lemma that, for a positive denominator, a quotient is positive iff its numerator is. `rw` is the rewriting tactic: given an equation or an `↔`, it replaces the left side by the right side in the goal.
4. `constructor <;> intro h <;> linarith` splits the `↔` into two implications and closes both with `linarith`. The combinator `<;>` means "do the next tactic to every goal produced".

Below the critical value the formula is negative, which is how Ross can say that no positive number of infected people is in equilibrium there:

```lean
/-- Below the critical value Ross's formula gives a negative number: there is
no endemic state, which is how he reads "without spreading malaria". -/
theorem prevalence_neg_of_lt {A B C : ℝ} (hA : 0 ≤ A) (hC : 0 < C)
    (h : A < critical B C) : prevalence A B C < 0 := by
  have hden : 0 < A + C := by linarith
  unfold prevalence critical at *
  exact div_neg_of_neg_of_pos (by linarith) hden
```

Two more properties are worth having. The proportion infected never reaches one, and it increases with the number of mosquitoes:

```lean
/-- The proportion infected never reaches one (for `B, C > 0`). -/
theorem prevalence_lt_one {A B C : ℝ} (hA : 0 ≤ A) (hB : 0 < B) (hC : 0 < C) :
    prevalence A B C < 1 := by
  have hden : 0 < A + C := by linarith
  unfold prevalence
  rw [div_lt_one hden]
  nlinarith [mul_pos hB hC]
```

```lean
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
```

`StrictMonoOn f S` is Mathlib's "f is strictly increasing on the set S"; `Set.Ici 0` is the interval $[0, \infty)$. The proof clears the denominators with `div_lt_div_iff₀` (for positive denominators, $a/b < c/d \iff ad < cb$) and then hands the resulting polynomial inequality to `nlinarith`, supplying the products it should consider.

## The biting factor enters squared

Because $B$ and $C$ each carry a factor $1/b'$, their product carries $1/b'^2$. Ross notices this at once: the critical value "is largely influenced by the biting factor" (p. 674). In Lean we define the critical value in terms of the original constants and prove the scaling law.

```lean
/-- Ross's `B C` in terms of the biting factor `b` and the other constants. -/
noncomputable def criticalOf (N r f f' b : ℝ) : ℝ := critical (N / (b * f)) (r / (b * f'))
```

```lean
theorem criticalOf_eq (N r f f' b : ℝ) :
    criticalOf N r f f' b = N * r / (f * f') / b ^ 2 := by
  unfold criticalOf critical
  ring
```

```lean
/-- Dividing the biting factor by `k` multiplies the critical value by `k²`. -/
theorem criticalOf_scale (N r f f' b k : ℝ) (hk : k ≠ 0) :
    criticalOf N r f f' (b / k) = k ^ 2 * criticalOf N r f f' b := by
  rw [criticalOf_eq, criticalOf_eq]
  field_simp
```

If mosquitoes bite one tenth as often, ten-squared, that is a hundred, times as many mosquitoes are needed to keep malaria going. This is the feature that Macdonald later carried into his reproduction number, where the human biting rate appears squared (Chapter 5). Saying that the squared biting rate is already in Ross's 1911 equation is fair; saying that Ross wrote Macdonald's formula is not.

## Checking Ross's numbers

Ross's constants on p. 673, as the OCR reads them, are $N' = 0.0001016$, $r = 0.00000538$, $f = 1/4$, $f' = 1/3$. He gives $BC = 0.000\,000\,006\,559\,296/b'^2$, and then two cases: $b' = 0.0001$ per minute, which he calls "a probable but high standard", gives a critical value of $0.6559$ Anophelines per man; $b' = 0.00001$ gives $65.59$. Lean can check this arithmetic exactly:

```lean
/-- Ross's constants as printed (OCR of p. 673): `N' = 0.0001016`,
`r = 0.00000538`, `f = 1/4`, `f' = 1/3`.  They reproduce his coefficient. -/
theorem ross_coefficient :
    (0.0001016 : ℝ) * 0.00000538 / ((1 / 4) * (1 / 3)) = 6.559296e-9 := by
  norm_num
```

```lean
/-- Ross's two worked numbers: with `B C = 6.559296 × 10⁻⁹ / b'²`,
`b' = 10⁻⁴` gives `0.6559296` and `b' = 10⁻⁵` gives `65.59296`. -/
theorem ross_numbers :
    (6.559296e-9 : ℝ) / (1e-4) ^ 2 = 0.6559296 ∧
    (6.559296e-9 : ℝ) / (1e-5) ^ 2 = 65.59296 := by
  constructor <;> norm_num
```

`norm_num` treats the decimal literals as exact rationals, so these are exact identities, not floating-point approximations. They confirm that the OCR'd constants reproduce his coefficient, which is mild evidence that the OCR has read them correctly.

The same numbers by Fortran. The program uses double precision (`real64` from the intrinsic module `iso_fortran_env`), named constants, and an array of biting factors:

```fortran
! Ross (1911), Prevention of Malaria 2nd ed., Notes §13, pp. 673-674.
! Static equation (ag): z/p = (A - BC)/(A + C), with B = N'/(b' f), C = r/(b' f').
! Ross's constants (his illustrative 1911 values): N' = 0.0001016, r = 0.00000538,
! f = 1/4, f' = 1/3; b' in bites per minute.  A = female Anophelines per man
! present at any one moment.
program ross_static
  use, intrinsic :: iso_fortran_env, only: dp => real64
  implicit none
  real(dp), parameter :: Np = 0.0001016_dp, r = 0.00000538_dp
  real(dp), parameter :: f = 0.25_dp, fp = 1.0_dp/3.0_dp
  real(dp) :: bvals(4) = [1.0e-4_dp, 5.0e-5_dp, 2.0e-5_dp, 1.0e-5_dp]
  real(dp) :: b, B_, C_, A
  integer :: i, u

  print '(a,es14.7)', "coefficient N'r/(f f') = ", Np*r/(f*fp)
  print '(a)', "   b' (/min)      B            C          critical BC"
  do i = 1, size(bvals)
     b = bvals(i)
     B_ = Np/(b*f);  C_ = r/(b*fp)
     print '(es10.2,3es13.5)', b, B_, C_, B_*C_
  end do

  ! prevalence curve for b' = 1e-4 (written for gnuplot)
  b = 1.0e-4_dp; B_ = Np/(b*f); C_ = r/(b*fp)
  open(newunit=u, file='ross_static.dat', status='replace')
```

The C++ program `cpp/ross_static.cpp` packages those constants in a `struct` and does the same arithmetic:

```cpp
struct RossConstants {
    double Np = 0.0001016;    // N'
    double r  = 0.00000538;
    double f  = 0.25;
    double fp = 1.0 / 3.0;    // f'

    double B(double b) const { return Np / (b * f); }
    double C(double b) const { return r / (b * fp); }
    double critical(double b) const { return B(b) * C(b); }
    double coefficient() const { return Np * r / (f * fp); }
    double prevalence(double A, double b) const {
        return (A - critical(b)) / (A + C(b));
    }
};
```

The two programs print in the same format, and their output is identical:

```text
coefficient N'r/(f f') =  6.5592960E-09
   b' (/min)      B            C          critical BC
  1.00E-04  4.06400E+00  1.61400E-01  6.55930E-01
  5.00E-05  8.12800E+00  3.22800E-01  2.62372E+00
  2.00E-05  2.03200E+01  8.07000E-01  1.63982E+01
  1.00E-05  4.06400E+01  1.61400E+00  6.55930E+01
   A      z/p  at b'=1e-4
  0.00  -4.06400
  1.00   0.29625
  2.00   0.62185
  3.00   0.74147
  4.00   0.80359
  5.00   0.84165
```

The last column of the first table is Ross's critical value: $0.6559$ at $b' = 10^{-4}$ and $65.59$ at $b' = 10^{-5}$, as printed. The second table shows the equilibrium $z/p$ at $b' = 10^{-4}$: negative (no endemic state) at $A = 0$, then rising through zero at $A = 0.6559$ and approaching, but never reaching, one, exactly as `prevalence_strictMonoOn` and `prevalence_lt_one` say it must. Figure 1 plots it. On *Sheet Ross1911* you can type a different $b'$ into the yellow input cell and watch $BC$ change by the inverse square.

![Ross's equation (ag) at $b' = 10^{-4}$ per minute, computed by `ross_static.f90`. The dashed line is the critical value $A = BC$.](../figures/ross_static.pdf){width=85%}

Ross's constants are, by his own description, probable estimates, used to illustrate. They are not measured thresholds for any place, and Chapter 6 returns to what it would take to measure $b'$.

## Where the equation came from

Ross's equation is the end of an algebraic reduction that we have not formalised: we have taken (ag) as given and proved things about it. Chapter 5 shows that a modern two-population model, of the kind later called Ross–Macdonald, has an endemic equilibrium of exactly the same *shape*, $(m - BC)/(m + C)$, with $m$ the mosquitoes per person. That is a small reconstruction, proved in Lean; the correspondence of symbols there is ours, not Ross's.

> *Ross:* For the record, since a book of mine ought to keep it straight. In 1897 I found pigmented cells in the stomach walls of two mosquitoes fed on malarial blood. In 1898 I followed the parasite of bird malaria through what I then called "grey mosquitos" (the title of my Calcutta report of that year says so), into the salivary glands and to fresh birds. That those grey mosquitoes were *Culex* is a later identification, not my word at the time. The full cycle of human malaria in *Anopheles* was worked out by Grassi, Bignami and Bastianelli in Rome in 1898. And many of the dissections were done by my Indian assistants as well as by me.

## Exercise

Exercise 2.1: show that the prevalence is zero *only* at the critical value (given $A \ge 0$, $C > 0$). Hint: `div_eq_zero_iff`.


# Difference equations, iteration and induction

Ross's 1911 equation is static: it describes a balance, not how one gets there. This chapter turns to *dynamics* in the simplest form, a difference equation that steps from one generation, or one day, to the next. The Lean side introduces recursive definitions and proof by induction; the mathematical side is the oldest threshold argument there is: below one, a geometric sequence dies out. The Lean file is `EpiLean/Iteration.lean`; the Fortran is `fortran/generations.f90`. (These generation models are modern teaching models, not Ross's; Ross's own time-dependent equations of 1916–17 are differential equations, on which see Chapter 4.)

## The generation model

Suppose each case in generation $n$ gives rise, on average, to $q$ cases in generation $n+1$. Then
$$
I_{n+1} = q\, I_n, \qquad I_0 \text{ given}.
$$
Nothing could be simpler, and yet the whole idea of a threshold is here: if $q < 1$ the cases fade away, if $q > 1$ they multiply. In Lean a sequence is a function `ℕ → ℝ`, and we define this one by *recursion* on the natural numbers:

```lean
/-- Cases in generation `n`, starting from `I₀`, with factor `q`. -/
def gen (q I₀ : ℝ) : ℕ → ℝ
  | 0 => I₀
  | n + 1 => q * gen q I₀ n
```

The two lines after `def` are *pattern-matching equations*: a natural number is either `0` or `n + 1` for some `n`, and we say what `gen` does in each case. Lean checks that the recursion terminates (here obviously: `n + 1` calls `n`). The two `@[simp]` lemmas restate the equations so that the simplifier can use them:

```lean
@[simp] theorem gen_zero (q I₀ : ℝ) : gen q I₀ 0 = I₀ := rfl
@[simp] theorem gen_succ (q I₀ : ℝ) (n : ℕ) : gen q I₀ (n + 1) = q * gen q I₀ n := rfl
```

```lean
@[simp] theorem gen_succ (q I₀ : ℝ) (n : ℕ) : gen q I₀ (n + 1) = q * gen q I₀ n := rfl
```

## Proof by induction

The closed form $I_n = q^n I_0$ is proved by induction on $n$:

```lean
/-- Closed form, proved by induction. -/
theorem gen_eq (q I₀ : ℝ) (n : ℕ) : gen q I₀ n = q ^ n * I₀ := by
  induction n with
  | zero => simp
  | succ n ih => rw [gen_succ, ih, pow_succ]; ring
```

The `induction n with` tactic produces two goals, one for each pattern. In the `zero` case, `simp` reduces `gen q I₀ 0 = q^0 * I₀` to `I₀ = I₀`. In the `succ` case the hypothesis `ih : gen q I₀ n = q^n * I₀` (the *induction hypothesis*) is available; we rewrite with the recursion equation, then with `ih`, then with `pow_succ : q^(n+1) = q^n * q`, and `ring` tidies up.

With the closed form in hand, the qualitative facts follow. Non-negative data stay non-negative:

```lean
/-- Non-negative data stay non-negative. -/
theorem gen_nonneg {q I₀ : ℝ} (hq : 0 ≤ q) (hI : 0 ≤ I₀) (n : ℕ) : 0 ≤ gen q I₀ n := by
  rw [gen_eq]; positivity
```

Below threshold the sequence never increases. `Antitone f` means $m \le n \Rightarrow f(n) \le f(m)$; Mathlib's `antitone_nat_of_succ_le` reduces this, for sequences, to checking one step at a time:

```lean
/-- Below threshold (`q ≤ 1`) the generations never increase. -/
theorem gen_antitone {q I₀ : ℝ} (hq0 : 0 ≤ q) (hq1 : q ≤ 1) (hI : 0 ≤ I₀) :
    Antitone (gen q I₀) := by
  apply antitone_nat_of_succ_le
  intro n
  rw [gen_succ]
  have := gen_nonneg hq0 hI n
  nlinarith
```

Strictly below threshold it tends to zero. `Filter.Tendsto f atTop (nhds 0)` is Mathlib's way of writing $\lim_{n\to\infty} f(n) = 0$; the proof borrows the library fact that $q^n \to 0$ for $0 \le q < 1$ and multiplies by the constant $I_0$:

```lean
/-- Below threshold (`q < 1`) the epidemic dies out: `gen q I₀ n → 0`. -/
theorem gen_tendsto_zero {q I₀ : ℝ} (hq0 : 0 ≤ q) (hq1 : q < 1) :
    Filter.Tendsto (gen q I₀) Filter.atTop (nhds 0) := by
  have h := (tendsto_pow_atTop_nhds_zero_of_lt_one hq0 hq1).mul_const I₀
  simp only [zero_mul] at h
  simpa [funext (gen_eq q I₀)] using h
```

Above threshold a positive seed grows strictly:

```lean
/-- Above threshold (`q > 1`) a positive seed grows strictly. -/
theorem gen_strictMono {q I₀ : ℝ} (hq : 1 < q) (hI : 0 < I₀) :
    StrictMono (gen q I₀) := by
  apply strictMono_nat_of_lt_succ
  intro n
  rw [gen_succ, gen_eq]
  have : 0 < q ^ n * I₀ := by positivity
  nlinarith
```

And the total number of cases ever caused by a sub-threshold chain is bounded: the geometric series gives at most $I_0/(1-q)$.

```lean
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
```

Here `∑ k ∈ Finset.range n, …` is the finite sum over $k = 0, \dots, n-1$, and `geom_sum_eq` is Mathlib's formula $\sum_{k<n} q^k = (q^n - 1)/(q - 1)$. This bound is worth remembering: below threshold an introduced infection still causes cases, about $1/(1-q)$ times the seed, and near $q = 1$ that is a great many.

## A non-linear model: discrete SIS

Linear models grow without limit above threshold, which no real epidemic does. The next simplest model has people moving from susceptible to infected and back again (SIS, suitable for infections that confer no lasting immunity). Let $x_n \in [0, 1]$ be the infected fraction on day $n$, $\beta$ the contact rate and $\gamma$ the recovery rate, and take one Euler step of size $h$ of the differential equation $x' = \beta x(1-x) - \gamma x$:
$$
x_{n+1} = x_n + h\bigl(\beta x_n (1 - x_n) - \gamma x_n\bigr).
$$

```lean
/-- One step of the discrete SIS map. -/
def sisStep (β γ h x : ℝ) : ℝ := x + h * (β * x * (1 - x) - γ * x)
```

```lean
/-- The discrete SIS orbit. -/
def sis (β γ h x₀ : ℝ) : ℕ → ℝ
  | 0 => x₀
  | n + 1 => sisStep β γ h (sis β γ h x₀ n)
```

The first thing to check about any discrete model is that it does not produce nonsense, such as a negative fraction. That is true provided the step is small enough, $h(\beta + \gamma) \le 1$:

```lean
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
```

and then, by induction, for the whole orbit:

```lean
/-- The orbit stays in `[0,1]` — by induction on `n`. -/
theorem sis_mem {β γ h x₀ : ℝ} (hβ : 0 ≤ β) (hγ : 0 ≤ γ) (hh : 0 ≤ h)
    (hsmall : h * (β + γ) ≤ 1) (hx0 : 0 ≤ x₀) (hx1 : x₀ ≤ 1) (n : ℕ) :
    0 ≤ sis β γ h x₀ n ∧ sis β γ h x₀ n ≤ 1 := by
  induction n with
  | zero => exact ⟨hx0, hx1⟩
  | succ n ih => exact sisStep_mem hβ hγ hh hsmall ih.1 ih.2
```

This is a typical pattern. The one-step lemma carries the algebra; the orbit lemma is three lines, because `induction` hands us the previous step's bounds as `ih.1` and `ih.2`.

Now the threshold. If $\beta \le \gamma$, each step can only lower $x$:

```lean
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
```

`set x := …` gives a short name to a long expression, which makes the goal readable. Above threshold, $\beta > \gamma$, there is an endemic fixed point $x^* = 1 - \gamma/\beta$, which lies in $(0,1)$ exactly in that case:

```lean
/-- The endemic fixed point `x* = 1 - γ/β` is a fixed point of the step. -/
theorem sis_fixed {β γ h : ℝ} (hβ : β ≠ 0) :
    sisStep β γ h (1 - γ / β) = 1 - γ / β := by
  unfold sisStep
  field_simp
  ring
```

```lean
/-- … and it lies in `(0, 1)` exactly when `β > γ`. -/
theorem endemic_pos_iff {β γ : ℝ} (hβ : 0 < β) : 0 < 1 - γ / β ↔ γ < β := by
  rw [sub_pos, div_lt_one hβ]
```

## The same models in Fortran and C++

The Lean theorems say what *must* happen. To see what *does* happen for particular numbers, we iterate in Fortran and again in C++. The main loop is a direct transcription of the recursions; the SIS step is a `pure` internal function in Fortran and an ordinary function in C++:

```fortran
  lo(0) = 100.0_dp; hi(0) = 100.0_dp; s1(0) = 0.2_dp; s2(0) = 0.01_dp
  do n = 0, nmax-1
     lo(n+1) = 0.8_dp*lo(n)
     hi(n+1) = 1.25_dp*hi(n)
     s1(n+1) = sis(0.08_dp, s1(n))
     s2(n+1) = sis(0.30_dp, s2(n))
  end do
  mono_lo = all(lo(1:) <= lo(:nmax-1))
  mono_s1 = all(s1(1:) <= s1(:nmax-1))
```

```fortran
contains
  pure real(dp) function sis(beta, x)
    real(dp), intent(in) :: beta, x
    sis = x + h*(beta*x*(1.0_dp - x) - gam*x)
  end function sis
```

```cpp
double sis(double beta, double x) {
    return x + h * (beta * x * (1.0 - x) - gam * x);
}

int main() {
    std::array<double, nmax + 1> lo{}, hi{}, s1{}, s2{};
    lo[0] = 100.0;
    hi[0] = 100.0;
    s1[0] = 0.2;
    s2[0] = 0.01;
    for (int n = 0; n < nmax; ++n) {
        lo[n + 1] = 0.8 * lo[n];
        hi[n + 1] = 1.25 * hi[n];
        s1[n + 1] = sis(0.08, s1[n]);
        s2[n + 1] = sis(0.30, s2[n]);
    }
    const bool mono_lo = std::is_sorted(lo.begin(), lo.end(), std::greater_equal<double>{});
    const bool mono_s1 = std::is_sorted(s1.begin(), s1.end(), std::greater_equal<double>{});
```

The Fortran program also tests, with the whole-array comparison `all(lo(1:) <= lo(:nmax-1))`, that the sub-threshold sequences never increase; the C++ does the same with `std::is_sorted`. The two programs print in the same format, and their output is identical:

```text
  n   q=0.8       q=1.25      SIS b=.08    SIS b=.30
  0    100.0000    100.0000    0.200000    0.010000
 10     10.7374    931.3226    0.141919    0.058116
 20      1.1529   8673.6174    0.104745    0.258372
 30      0.1238  80779.3567    0.079333    0.554003
 40      0.0133 752316.3845    0.061176    0.651850
q=0.8 sequence non-increasing (Lean: gen_antitone): T
SIS beta<=gamma non-increasing (Lean: sis_antitone): T
endemic fixed point 1-gamma/beta (beta=0.30):  0.666667
sum of q=0.8 generations 0..39, bound I0/(1-q)=500:499.933539
```

Each line ties back to a theorem. With $q = 0.8$ the cases fall by a factor of about ten every ten generations (`gen_eq`: $0.8^{10} \approx 0.107$), the sequence never rises (`gen_antitone`), and the total over 40 generations is $499.93$, just under the proved bound $I_0/(1-q) = 500$ (`total_le`). With $q = 1.25$ it explodes (`gen_strictMono`). In the SIS model with $\beta = 0.08 \le \gamma = 0.1$ the infected fraction declines monotonically (`sis_antitone`), slowly because it is only just below threshold; with $\beta = 0.3$ it climbs towards $x^* = 2/3$ (`sis_fixed`, `endemic_pos_iff`), having reached $0.652$ by day 40.

![Left: the linear generation model below and above threshold (log scale). Right: discrete SIS, $\gamma = 0.1$, $h = 1$. Computed by `generations.f90`.](../figures/generations.pdf){width=100%}

Notice the division of labour. The compiled programs' `T` for "non-increasing" is a check of 40 particular numbers in floating point; the Lean theorem is a statement about every $n$, every admissible $\beta \le \gamma$ and every starting value, in exact arithmetic. The numerical run cannot prove the theorem, but it can catch a theorem that was stated wrongly: if the simulation had risen, the hypotheses would have to be wrong somewhere.

*Sheet MosquitoMan* of the workbook iterates a two-population version of the same idea (humans and mosquitoes), which we will meet properly in Chapter 5.

## Exercise

Exercise 3.1: two steps of the generation model. One `ring` suffices; then try proving `gen q I₀ 2 = q^2 * I₀` directly from `gen_succ` without using `gen_eq`.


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

```lean
/-- A solution of the SIR equations with rates `β γ`:
  `S' = -β S I`,  `I' = β S I - γ I`,  `R' = γ I`. -/
structure Solution (β γ : ℝ) where
  S : ℝ → ℝ
  I : ℝ → ℝ
  R : ℝ → ℝ
  dS : ∀ t, HasDerivAt S (-(β * S t * I t)) t
  dI : ∀ t, HasDerivAt I (β * S t * I t - γ * I t) t
  dR : ∀ t, HasDerivAt R (γ * I t) t
```

Every theorem then begins "for every solution `sol`", which is exactly the logical form of the classical results.

## The population is constant

Adding the three equations gives $S' + I' + R' = 0$. In Lean:

```lean
/-- The total `N = S + I + R` has derivative zero. -/
theorem total_hasDerivAt (sol : Solution β γ) (t : ℝ) :
    HasDerivAt (fun t => sol.S t + sol.I t + sol.R t) 0 t := by
  have h := ((sol.dS t).add (sol.dI t)).add (sol.dR t)
  convert h using 1
  ring
```

`convert h using 1` says: the goal and `h` agree except possibly in the derivative's value; prove those values equal. The remaining goal, `0 = -(β*S*I) + (β*S*I - γ*I) + γ*I`, is closed by `ring`.

A function whose derivative is zero everywhere is constant. Mathlib's `is_const_of_deriv_eq_zero` says so, given differentiability (which we get from `HasDerivAt.differentiableAt`):

```lean
/-- Hence the total population is constant in time. -/
theorem total_const (sol : Solution β γ) (t₁ t₂ : ℝ) :
    sol.S t₁ + sol.I t₁ + sol.R t₁ = sol.S t₂ + sol.I t₂ + sol.R t₂ := by
  have hd : Differentiable ℝ (fun t => sol.S t + sol.I t + sol.R t) :=
    fun t => (total_hasDerivAt sol t).differentiableAt
  exact is_const_of_deriv_eq_zero hd (fun t => (total_hasDerivAt sol t).deriv) t₁ t₂
```

## The hidden invariant

A less obvious quantity is also conserved. Let
$$
V(t) = S(t) + I(t) - \frac{\gamma}{\beta}\log S(t).
$$
Differentiating, $V' = S' + I' - \frac{\gamma}{\beta}\frac{S'}{S} = -\gamma I - \frac{\gamma}{\beta}\cdot\frac{-\beta S I}{S} = 0$. This is what makes the SIR model solvable in closed form along its orbits, and it gives the *final-size relation*: since $I \to 0$, the eventual $S_\infty$ satisfies $S_\infty - \frac{\gamma}{\beta}\log S_\infty = S_0 + I_0 - \frac{\gamma}{\beta}\log S_0$.

```lean
/-- The Kermack–McKendrick invariant `V = S + I - (γ/β) log S`. -/
noncomputable def V (sol : Solution β γ) (t : ℝ) : ℝ :=
  sol.S t + sol.I t - γ / β * Real.log (sol.S t)
```

```lean
/-- Wherever `S t ≠ 0`, the invariant has zero derivative. -/
theorem V_hasDerivAt (sol : Solution β γ) (hβ : β ≠ 0) (t : ℝ) (hS : sol.S t ≠ 0) :
    HasDerivAt (V sol) 0 t := by
  have hlog := (sol.dS t).log hS
  have h := ((sol.dS t).add (sol.dI t)).sub (hlog.const_mul (γ / β))
  unfold V
  convert h using 1
  field_simp
  ring
```

The proof assembles the derivative of $V$ from the derivatives of its parts with `.add`, `.sub`, `.log` and `.const_mul`, and then has to show that the resulting expression is zero. That expression contains $\frac{-\beta S I}{S}$, so `field_simp` (which needs `hS : S t ≠ 0` and `hβ : β ≠ 0` in context) clears the fractions, and `ring` finishes. Note the hypothesis `S t ≠ 0`: the logarithm is only differentiable away from zero, and Lean will not let us forget it.

```lean
/-- If `S` stays positive, `V` is constant along the whole solution. -/
theorem V_const (sol : Solution β γ) (hβ : β ≠ 0) (hS : ∀ t, 0 < sol.S t)
    (t₁ t₂ : ℝ) : V sol t₁ = V sol t₂ := by
  have hd : Differentiable ℝ (V sol) :=
    fun t => (V_hasDerivAt sol hβ t (hS t).ne').differentiableAt
  exact is_const_of_deriv_eq_zero hd
    (fun t => (V_hasDerivAt sol hβ t (hS t).ne').deriv) t₁ t₂
```

## The threshold

Susceptibles can only decrease:

```lean
/-- `S` never increases while `S` and `I` are non-negative. -/
theorem S_antitone (sol : Solution β γ) (hβ : 0 ≤ β)
    (hS : ∀ t, 0 ≤ sol.S t) (hI : ∀ t, 0 ≤ sol.I t) : Antitone sol.S := by
  apply antitone_of_deriv_nonpos (fun t => (sol.dS t).differentiableAt)
  intro t
  rw [(sol.dS t).deriv]
  have := mul_nonneg (mul_nonneg hβ (hS t)) (hI t)
  linarith
```

The number infected is rising at time $t$ exactly when $\beta S(t) > \gamma$, that is, when $S(t)\,\beta/\gamma > 1$. At $t = 0$, with nearly everyone susceptible, this is the threshold of Kermack and McKendrick: the epidemic takes off if and only if $S_0 \beta/\gamma > 1$.

```lean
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
```

Once $S$ has fallen below $\gamma/\beta$, it stays below (because $S$ is decreasing), and from then on $I$ can only fall:

```lean
/-- Once `S` has fallen below `γ / β`, `I` can only fall. -/
theorem I_falling_of (sol : Solution β γ) (hβ : 0 < β) (t : ℝ)
    (hI : 0 ≤ sol.I t) (hS : sol.S t ≤ γ / β) : deriv sol.I t ≤ 0 := by
  rw [(sol.dI t).deriv]
  have : β * sol.S t ≤ γ := by rwa [le_div_iff₀ hβ, mul_comm] at hS
  nlinarith
```

These two results together give the shape of every SIR epidemic: $I$ rises while $S > \gamma/\beta$, peaks when $S = \gamma/\beta$, and declines thereafter. The quantity $\beta/\gamma$ is the expected number of infections caused by one case in a wholly susceptible population; calling it $R_0$ is a later convention (Chapter 5).

## Numerical integration in Fortran and C++

The Lean theorems are about exact solutions. To compute one we integrate numerically with the classical fourth-order Runge–Kutta method (RK4), and, for comparison with the workbook, with the simple Euler method. In Fortran the state is an array `y(3)` = $(S, I, R)$ and the right-hand side is an array-valued `pure` function:

```fortran
  do n = 1, nsteps
     k1 = rhs(y); k2 = rhs(y + 0.5_dp*dt*k1); k3 = rhs(y + 0.5_dp*dt*k2); k4 = rhs(y + dt*k3)
     y = y + dt/6.0_dp*(k1 + 2*k2 + 2*k3 + k4)
     ye = ye + dt*rhs(ye)
     Nmax = max(Nmax, abs(sum(y) - 1.0_dp))
     Vmax = max(Vmax, abs(V(y) - V0))
     if (y(2) > ipk) then; ipk = y(2); tpk = n*dt; end if
     write(u,'(f8.2,6f12.7)') n*dt, y, ye
     if (mod(n,40) == 0) print '(a,f6.1,a,3f10.6,a,3f10.6)', 't=', n*dt, ' RK4', y, '  Euler', ye
  end do
```

```fortran
contains
  pure function rhs(z) result(d)
    real(dp), intent(in) :: z(3)
    real(dp) :: d(3)
    d(1) = -beta*z(1)*z(2)
    d(2) =  beta*z(1)*z(2) - gam*z(2)
    d(3) =  gam*z(2)
  end function rhs
  pure real(dp) function V(z)
    real(dp), intent(in) :: z(3)
    V = z(1) + z(2) - gam/beta*log(z(1))
  end function V
```

In C++ the same integrator is a small template, `rk4`, whose right-hand side is a lambda, and the rates sit in a `Params` struct:

```cpp
using State = std::array<double, 3>;

State operator+(State a, State b) { return {a[0] + b[0], a[1] + b[1], a[2] + b[2]}; }
State operator*(double c, State a) { return {c * a[0], c * a[1], c * a[2]}; }

// One classical fourth-order Runge-Kutta step.  `rhs` is any callable
// State -> State (a lambda in main).
template <typename F>
State rk4(F const& rhs, State const& y, double dt) {
    const State k1 = rhs(y);
    const State k2 = rhs(y + (0.5 * dt) * k1);
    const State k3 = rhs(y + (0.5 * dt) * k2);
    const State k4 = rhs(y + dt * k3);
    return y + (dt / 6.0) * (k1 + 2.0 * k2 + 2.0 * k3 + k4);
}
```

```cpp
    struct Params { double beta, gamma; };
    const Params p{beta, gam};

    auto rhs = [p](State z) -> State {
        return {-p.beta * z[0] * z[1],
                p.beta * z[0] * z[1] - p.gamma * z[1],
                p.gamma * z[1]};
    };
    auto V = [p](State z) {
        return z[0] + z[1] - (p.gamma / p.beta) * std::log(z[0]);
    };
```

```cpp
    for (int n = 1; n <= nsteps; ++n) {
        y = rk4(rhs, y, dt);
        ye = ye + dt * rhs(ye);
```

With $\beta = 0.5$, $\gamma = 0.25$ per day, $S_0 = 0.999$, $I_0 = 0.001$ and step $0.5$ days for 120 days:

```text
S0*beta/gamma =   1.9980
t=  20.0 RK4  0.792755  0.091625  0.115620  Euler  0.827278  0.078894  0.093827
t=  40.0 RK4  0.246474  0.053777  0.699748  Euler  0.242423  0.059902  0.697674
t=  60.0 RK4  0.205023  0.003161  0.791816  Euler  0.197616  0.002958  0.799426
t=  80.0 RK4  0.202957  0.000163  0.796880  Euler  0.195779  0.000126  0.804095
t= 100.0 RK4  0.202852  0.000008  0.797140  Euler  0.195702  0.000005  0.804293
t= 120.0 RK4  0.202846  0.000000  0.797153  Euler  0.195699  0.000000  0.804301
RK4 peak I =  0.153925 at t =   27.0
RK4 final R(120) =  0.797153
max |S+I+R-1| (Lean: total_const)  =  4.441E-16
max |V(t)-V(0)| (Lean: V_const)     =  1.494E-08
Euler final R(120) =  0.804301
final size: V(0)   = S0+I0-(g/b)ln S0 =  1.00050025
final size: V(120) (I ~ 0, S = S_inf) =  1.00050024
```

Again each number has a theorem behind it. The threshold quantity $S_0\beta/\gamma = 1.998 > 1$, so $I$ rises initially (`I_rising_iff`). The epidemic peaks at $I \approx 0.154$ on day 27, which is when $S$ crosses $\gamma/\beta = 0.5$ (`I_falling_of`). About 79.7% of the population is eventually infected. The population total is conserved to $4 \times 10^{-16}$, rounding error (`total_const`). The invariant $V$ drifts by only $1.5 \times 10^{-8}$ under RK4 (`V_const`): this is a sharp test of the integrator, since $V$ is not built into the method. Under Euler with the same step, final $R$ is $0.804$ rather than $0.797$, an error of about one percentage point; Euler conserves $S + I + R$ exactly (each step adds and subtracts the same amounts) but not $V$. *Sheet SIR* reproduces the Euler run with live formulas and shows the drift of $V$ directly.

![SIR with $\beta = 0.5$, $\gamma = 0.25$: RK4 (solid) and the Euler $I$ curve (dashed). Computed by `sir.f90`.](../figures/sir.pdf){width=85%}

The last two lines of the output check the final-size relation: $V$ at the start, $S_0 + I_0 - \tfrac12\log S_0$, and $V$ at day 120, when $I$ is negligible and $S \approx S_\infty = 0.202846$, agree to seven decimals.

> *Ross:* Kermack and McKendrick's threshold is a density of susceptibles; mine was a density of mosquitoes. Both say the same thing in different clothes: below a certain number, the chain of infection cannot keep itself going. I am glad to have been followed. I do not claim to have been anticipated by myself.

## Exercise

Exercise 4.1: a one-line consequence of conservation. Then, harder (not in the exercise file): state and prove the final-size relation in Lean as an equality `V sol 0 = V sol t` and rearrange it.


# Ross–Macdonald and $R_0$: a later framing

This chapter is entirely on the second shelf. George Macdonald (1903–1967), in papers of the early 1950s and in his book *The Epidemiology and Control of Malaria* (1957), recast Ross's threshold as a *reproduction rate*: the number of new infections that arise, in a population with no immunity, from one infection, after the full cycle through the mosquito. It is from this line of work, joined later by the general theory of the reproduction number for structured populations, that the symbol $R_0$ and its control arguments come. Neither Macdonald's 1952 paper nor his 1957 book is on the house shelf (the paper has no free text, and the book is still in copyright). What we say about Macdonald is therefore taken from the open-access history by Smith et al. (2012), which is on the shelf, and the model below is a modern textbook model in the Ross–Macdonald family, not a transcription of Macdonald's pages. In particular we leave out the factor $e^{-\mu n}$ (the probability that a mosquito survives the parasite's incubation period of $n$ days), which Macdonald included and which makes mosquito survival matter even more than it does here.

The Lean file is `EpiLean/RossMacdonald.lean`, the Fortran `fortran/rossmac.f90`, the C++ `cpp/rossmac.cpp`, the workbook *Sheet MosquitoMan* and *Sheet R0_Macdonald*.

## The model

Let $x$ be the proportion of people infected and $y$ the proportion of female mosquitoes infected. Write $m$ for mosquitoes per person, $a$ for bites on people per mosquito per day, $b$ and $c$ for the probabilities that a bite infects the person (from an infected mosquito) or the mosquito (from an infected person), $r$ for the human recovery rate and $\mu$ for the mosquito death rate. Then
$$
x' = m a b\, y (1 - x) - r x, \qquad y' = a c\, x (1 - y) - \mu y.
$$
The assumptions, again: homogeneous mixing (every mosquito equally likely to bite every person), constant rates, constant mosquito density, no human immunity, no incubation delay. A Lean structure collects the parameters and their positivity:

```lean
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
```

## Two legs and their product

Count one complete cycle of transmission. One infected person, infectious for $1/r$ days on average, is bitten by $m a$ mosquitoes per day, and each bite infects with probability $c$: that is $m a c / r$ mosquitoes infected. Each infected mosquito lives $1/\mu$ days, bites $a$ times a day, and each bite infects with probability $b$: $a b/\mu$ people infected. The product is the number of people infected, via mosquitoes, by one person:

```lean
/-- Mosquito → human leg: humans infected by one infected mosquito over
its expected life `1/μ` (it bites `a` times a day, each bite infecting
with probability `b`). -/
noncomputable def legVH : ℝ := p.a * p.b / p.μ
/-- Human → mosquito leg: mosquitoes infected by one infected human over
the infectious period `1/r` (`m` mosquitoes per person, each biting `a`
times a day, each bite infecting the mosquito with probability `c`). -/
noncomputable def legHV : ℝ := p.m * p.a * p.c / p.r
```

```lean
/-- Human → mosquito leg: mosquitoes infected by one infected human over
the infectious period `1/r` (`m` mosquitoes per person, each biting `a`
times a day, each bite infecting the mosquito with probability `c`). -/
noncomputable def legHV : ℝ := p.m * p.a * p.c / p.r
```

```lean
/-- The (Macdonald-style) basic reproduction number. -/
noncomputable def R0 : ℝ := p.m * p.a ^ 2 * p.b * p.c / (p.r * p.μ)
```

```lean
/-- R₀ is the product of the two transmission legs. -/
theorem R0_eq_legs : R0 p = legVH p * legHV p := by
  have := p.hr.ne'; have := p.hμ.ne'
  unfold R0 legVH legHV
  field_simp
```

```lean
theorem R0_pos : 0 < R0 p := by
  have := p.hm; have := p.ha; have := p.hb; have := p.hc; have := p.hr; have := p.hμ
  unfold R0; positivity
```

The structure field accessors `p.m`, `p.a`, … read naturally, and the pattern `have := p.hr.ne'` puts `p.r ≠ 0` into the context for `field_simp` to use. (`h.ne'` turns `0 < x` into `x ≠ 0`.)

As in Ross's equation, the biting rate $a$ appears squared, once in each leg:

```lean
/-- The biting rate enters R₀ squared: halving `a` quarters R₀. -/
theorem R0_bite_scale (k : ℝ) (hk : 0 < k) :
    R0 { p with a := p.a / k, ha := div_pos p.ha hk } = R0 p / k ^ 2 := by
  have := p.hr.ne'; have := p.hμ.ne'
  unfold R0
  field_simp
```

The notation `{ p with a := p.a / k, ha := … }` is Lean's *structure update*: a copy of `p` with the field `a` changed, and the proof that the new `a` is positive supplied alongside.

## The endemic equilibrium

The equilibrium equations set both derivatives to zero:

```lean
/-- Equilibrium equations: human and mosquito infection balances. -/
def IsEquilibrium (x y : ℝ) : Prop :=
  p.r * x = p.m * p.a * p.b * y * (1 - x) ∧ p.μ * y = p.a * p.c * x * (1 - y)
```

The disease-free state $(0,0)$ is always one:

```lean
/-- The disease-free state is always an equilibrium. -/
theorem zero_isEquilibrium : IsEquilibrium p 0 0 := by
  simp [IsEquilibrium]
```

To find the other, solve the second equation for $y = acx/(\mu + acx)$, substitute into the first, and divide by $x \ne 0$:
$$
r(\mu + acx) = m a^2 b c\,(1 - x)
\quad\Longrightarrow\quad
x^* = \frac{m a^2 b c - r\mu}{a c\,(r + m a b)}.
$$

```lean
/-- Endemic human prevalence. -/
noncomputable def xStar : ℝ :=
  (p.m * p.a ^ 2 * p.b * p.c - p.r * p.μ) / (p.a * p.c * (p.r + p.m * p.a * p.b))
/-- Endemic mosquito prevalence. -/
noncomputable def yStar : ℝ :=
  p.a * p.c * xStar p / (p.μ + p.a * p.c * xStar p)
```

```lean
/-- Endemic mosquito prevalence. -/
noncomputable def yStar : ℝ :=
  p.a * p.c * xStar p / (p.μ + p.a * p.c * xStar p)
```

That this really is an equilibrium, whenever $R_0 > 1$, is a mechanical but error-prone calculation, which is exactly the kind of thing to give to Lean:

```lean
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
```

and it is a positive prevalence exactly when $R_0 > 1$:

```lean
/-- The endemic prevalence is positive iff `R₀ > 1`. -/
theorem xStar_pos_iff : 0 < xStar p ↔ 1 < R0 p := by
  have := p.hm; have := p.ha; have := p.hb; have := p.hc; have := p.hr; have := p.hμ
  unfold xStar R0
  rw [div_pos_iff_of_pos_right (by positivity), one_lt_div (by positivity), sub_pos]
```

## Ross's shape, recovered

Now divide numerator and denominator of $x^*$ by $a^2 b c$:
$$
x^* = \frac{m - \dfrac{r\mu}{a^2 b c}}{m + \dfrac{r}{ab}}.
$$
This has exactly the form of Ross's equation (ag), $(A - BC)/(A + C)$, with $A = m$, $C = r/(ab)$ and $B = \mu/(ac)$, so $BC = r\mu/(a^2bc)$.

```lean
/-- **Ross's form recovered.**  Writing `BC = r μ / (a² b c)` and
`C = r / (a b)`, the endemic prevalence is `(m − BC)/(m + C)` — the same
shape as Ross's 1911 equation (ag).  The correspondence of symbols is ours. -/
theorem xStar_ross_form :
    xStar p = (p.m - p.r * p.μ / (p.a ^ 2 * p.b * p.c)) / (p.m + p.r / (p.a * p.b)) := by
  have := p.hm; have := p.ha; have := p.hb; have := p.hc; have := p.hr; have := p.hμ
  unfold xStar
  field_simp
  ring
```

```lean
/-- R₀ > 1 iff the mosquito density exceeds the critical density `BC`. -/
theorem R0_gt_one_iff_m :
    1 < R0 p ↔ p.r * p.μ / (p.a ^ 2 * p.b * p.c) < p.m := by
  have := p.hm; have := p.ha; have := p.hb; have := p.hc; have := p.hr; have := p.hμ
  unfold R0
  rw [one_lt_div (by positivity), div_lt_iff₀ (by positivity)]
  constructor <;> intro h <;> linarith
```

The second theorem says that the modern condition $R_0 > 1$ and the 1911 condition "more mosquitoes per person than the critical value" are the same inequality in this model. It is tempting to say Ross "had $R_0$". He did not. He had a critical density of mosquitoes, from a static equation, and the two formulations agree here because both are built on the same assumptions. The reproduction-number reading, which says what one case does, and which makes control a matter of pushing a product below one, is Macdonald's contribution and that of the later theory. And the identification of Ross's $B$ and $C$ with $\mu/(ac)$ and $r/(ab)$ is ours: it matches the *shape* of his $B = N'/(b'f)$, $C = r/(b'f')$ (one biting factor in each, with $b'$ playing the part of $a$), but we have not read his derivation closely enough to claim his constants mean exactly these rates.

> *Ross:* I will accept the compliment of the resemblance and decline the rest. Macdonald put the mosquito's longevity at the centre of the matter, where I had put her numbers. He was right to, and it was his doing.

## The square-root convention

There is a small trap in the word "reproduction number" for vector-borne diseases. In the general theory of Diekmann, Heesterbeek and Metz (1990), later made routine by van den Driessche and Watmough (2002), $R_0$ is defined as the spectral radius (largest eigenvalue) of a *next-generation matrix* that records how many infections of each type one infection of each type produces. For our model the matrix has only off-diagonal entries,
$$
K = \begin{pmatrix} 0 & \text{(vector→human)} \\ \text{(human→vector)} & 0 \end{pmatrix},
$$
because humans infect only mosquitoes and mosquitoes only humans. Its eigenvalues are $\pm\sqrt{\text{product}}$. So by that definition $R_0$ is the *square root* of the Macdonald product: one "generation" is half a cycle. Both conventions are in use, and a paper's $R_0 = 4$ may mean the other's $16$. The threshold, fortunately, is the same:

```lean
theorem sqrt_threshold (R : ℝ) : 1 < Real.sqrt R ↔ 1 < R := by
  rw [Real.lt_sqrt (by norm_num)]
  norm_num
```

and the eigenvector claim is a two-line computation:

```lean
/-- The next-generation matrix `[[0, legVH], [legHV, 0]]` has `√R₀` as an
eigenvalue: the vector `(√legVH, √legHV)` is scaled by `√(legVH legHV)`. -/
theorem ngm_eigen {u v : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v) :
    u * Real.sqrt v = Real.sqrt (u * v) * Real.sqrt u ∧
    v * Real.sqrt u = Real.sqrt (u * v) * Real.sqrt v := by
  rw [Real.sqrt_mul hu]
  constructor
  · rw [mul_comm (Real.sqrt u), mul_assoc, Real.mul_self_sqrt hu, mul_comm]
  · rw [mul_assoc, mul_comm (Real.sqrt v), Real.mul_self_sqrt hv, mul_comm]
```

Read `ngm_eigen` as: the vector $(\sqrt u, \sqrt v)$ is multiplied by $\sqrt{uv}$ when the matrix $\begin{pmatrix}0&u\\v&0\end{pmatrix}$ is applied to it. (We have not formalised "spectral radius", only exhibited the eigenvalue.) In this book, $R_0$ means the Macdonald-style product unless said otherwise; *Sheet R0_Macdonald* shows both.

## Watching it converge

`rossmac.f90` takes daily Euler steps of the two equations for 600 days, for two mosquito densities, with $a = 0.3$, $b = c = 0.5$, $r = 0.05$ and $\mu = 0.1$ per day. These are illustrative values, not measurements:

```fortran
  do n = 1, nsteps
     do k = 1, 2
        xn   = x(k) + h*(ms(k)*a*b*y(k)*(1 - x(k)) - r*x(k))
        y(k) = y(k) + h*(a*c*x(k)*(1 - y(k)) - mu*y(k))
        x(k) = xn
     end do
     write(u,'(i5,4f12.7)') n, x(1), y(1), x(2), y(2)
  end do
```

The C++ program keeps the same rates in a `Params` struct, which also knows $R_0$ and the endemic formula `xStar` from Chapter 5's Lean file, and takes the same Euler step:

```cpp
struct Params {
    double a = 0.3;     // bites on humans per mosquito per day
    double b = 0.5;     // mosquito -> human infection probability
    double c = 0.5;     // human -> mosquito infection probability
    double r = 0.05;    // human recovery per day
    double mu = 0.1;    // mosquito death per day
    double h = 1.0;     // step (days)

    double R0(double m) const { return m * a * a * b * c / (r * mu); }
    double critical_m() const { return r * mu / (a * a * b * c); }
    double x_star(double m) const {
        return (m * a * a * b * c - r * mu) / (a * c * (r + m * a * b));
    }
};
```

```cpp
    for (int n = 1; n <= nsteps; ++n) {
        for (int k = 0; k < 2; ++k) {
            const double xn = x[k] + p.h * (ms[k] * p.a * p.b * y[k] * (1.0 - x[k]) - p.r * x[k]);
            y[k] = y[k] + p.h * (p.a * p.c * x[k] * (1.0 - y[k]) - p.mu * y[k]);
            x[k] = xn;
        }
        write_row(n);
    }
```

The two programs print in the same format, and their output is identical:

```text
critical density r mu/(a^2 b c) =    0.22222
m= 0.15  R0=  0.6750  x(600)=  0.000006  x* formula=  0.000000
m= 1.00  R0=  4.5000  x(600)=  0.583333  x* formula=  0.583333
b'^2 dependence: R0 at a, a/2, a/4 (m=1):
    4.5000    1.1250    0.2812
```

The critical density for these parameters is $0.222$ mosquitoes per person. At $m = 0.15$ we are below it ($R_0 = 0.675$) and the infection dies out (to $6\times10^{-6}$ after 600 days, and still falling). At $m = 1$ ($R_0 = 4.5$) the human prevalence settles at $0.583333$, the value of the Lean formula `xStar` to all six printed decimals. And halving or quartering the biting rate divides $R_0$ by four or sixteen (`R0_bite_scale`), taking it from 4.5 to 1.125 and then below one. *Sheet MosquitoMan* reproduces the same 600-day iteration with formulas; it agrees with the Fortran values to within $5 \times 10^{-8}$, the rounding of the Fortran output file.

![The Ross–Macdonald-type model below ($m = 0.15$) and above ($m = 1$) the critical density, with the equilibrium $x^*$ proved in Lean. Computed by `rossmac.f90`.](../figures/rossmac.pdf){width=85%}

## Exercise

Exercise 5.1: doubling the mosquito density doubles the product. What does it do to the square-root convention's $R_0$?


# What the proofs prove, and what they do not

Every theorem in this book is a conditional: *if* the quantities obey these equations with these signs, *then* the threshold behaves so. Lean has checked the "then" with a thoroughness no referee can match. It has not checked, and cannot check, the "if". This last chapter is about the gap between the two. The Lean file is `EpiLean/Limits.lean`; the Fortran `fortran/limits.f90`; the C++ `cpp/limits.cpp`.

## What Lean has verified

Concretely, `lake build` has checked that:

* each theorem follows from its stated hypotheses, the definitions in `EpiLean/`, and Mathlib, with no `sorry`;
* the logical foundation used is only Lean's standard axioms. The command `#print axioms` lists them for any theorem:

```lean
-- §6.axioms  What the proofs rest on
#print axioms EpiLean.RossStatic.prevalence_pos_iff
#print axioms EpiLean.RossMacdonald.star_isEquilibrium
```

  Both report `[propext, Classical.choice, Quot.sound]`, the three standard axioms of Lean's classical mathematics, and nothing else. In particular no theorem was assumed with `axiom` or left unproved;
* Ross's printed arithmetic is consistent with his printed constants (`ross_coefficient`, `ross_numbers`);
* the equilibrium of Chapter 5 is an equilibrium (`star_isEquilibrium`), which is a page of algebra we would otherwise have to trust.

## What Lean has not verified

* **That the equations describe malaria, or any disease.** The SIR structure in Chapter 4 is a hypothesis; Lean would accept equally well a structure describing the spread of rumours.
* **That the parameters are right.** Ross's constants are, in his words, probable estimates. Ours in Chapters 3–5 are illustrative. Fitting a model to data, and saying how uncertain the fit is, is statistics, and none of it is here.
* **That the definitions mean what we say they mean.** If `prevalence` had a typing error, the theorems would be true theorems about the wrong function. The only defence is to read the definitions, which is why they are short and why we printed them.
* **The Fortran and the C++.** The numerical programs are checked against the theorems (a sub-threshold run must decline, an invariant must stay put, the equilibrium must match `xStar`), against each other, and against an independent implementation in the workbook. That is testing, not proof.
* **Some quirks of the formal language.** In Lean, `x / 0 = 0`. Our theorems carry hypotheses such as `0 < C` exactly so that no conclusion depends on that convention, but a careless statement could.

> *Ross:* A proof in this machine is like a well-made dissection: it shows you without doubt what is in the stomach of the mosquito you caught. It does not tell you that you caught the right mosquito.

## Heterogeneity breaks the homogeneous threshold

Every model in this book assumes that every mosquito is equally likely to bite every person. In real places some people are bitten far more than others: those who sleep outdoors, or without a net, or who live beside a breeding site. The classical result (Dye and Hasibeder 1986; see also Smith, McKenzie, Snow and Hay 2007) is that, if people's attractiveness to mosquitoes has relative weights $w$, the reproduction number is multiplied by
$$
\frac{\mathbb{E}[w^2]}{(\mathbb{E}[w])^2} \;=\; 1 + \frac{\operatorname{Var}(w)}{(\mathbb{E}[w])^2} \;\ge\; 1.
$$
The reason is that bites are concentrated on the same people in both legs of the cycle: those bitten most are both most likely to be infected and most likely to pass it on. (We cite those two papers without having read them for this book; the algebraic fact below is ours to check.) For two groups the inequality is Jensen's inequality, and Lean proves it with one identity and `positivity`:

```lean
/-- Mean weight over two groups. -/
def mean (q w₁ w₂ : ℝ) : ℝ := q * w₁ + (1 - q) * w₂
/-- Mean squared weight over two groups. -/
def meanSq (q w₁ w₂ : ℝ) : ℝ := q * w₁ ^ 2 + (1 - q) * w₂ ^ 2
```

```lean
/-- Mean squared weight over two groups. -/
def meanSq (q w₁ w₂ : ℝ) : ℝ := q * w₁ ^ 2 + (1 - q) * w₂ ^ 2
```

```lean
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
```

```lean
/-- The heterogeneity factor is at least one. -/
theorem factor_ge_one (q w₁ w₂ : ℝ) (hq0 : 0 ≤ q) (hq1 : q ≤ 1)
    (hm : 0 < mean q w₁ w₂) : 1 ≤ meanSq q w₁ w₂ / mean q w₁ w₂ ^ 2 := by
  rw [one_le_div (by positivity)]
  exact mean_sq_le q w₁ w₂ hq0 hq1
```

The practical consequence is that the homogeneous formula can only *under*state the reproduction number. A worked case, checked exactly:

```lean
/-- A worked case: homogeneous R₀ = 0.8 looks safe, but if 20 % of people
take bites at weight 3 and the rest at weight 0.5, the true value is 1.6. -/
theorem hidden_epidemic :
    mean 0.2 3 0.5 = 1 ∧ meanSq 0.2 3 0.5 = 2 ∧
    (0.8 : ℝ) < 1 ∧ 1 < (0.8 : ℝ) * (meanSq 0.2 3 0.5 / mean 0.2 3 0.5 ^ 2) := by
  unfold mean meanSq
  norm_num
```

A district whose homogeneous $R_0$ is computed as $0.8$, and is reported as below threshold, can sustain transmission if a fifth of its people take bites at three times the average rate. `limits.f90` and `cpp/limits.cpp` tabulate a few such cases, all with mean weight one:

```fortran
  print '(a)', ' share q   w1    w2    E[w]   E[w^2]  factor  R0(hom=0.8)'
  do i = 1, 4
     q = qs(i); w1 = w1s(i)
     w2 = (1.0_dp - q*w1)/(1.0_dp - q)          ! keeps E[w] = 1
     Ew = q*w1 + (1-q)*w2;  Ew2 = q*w1**2 + (1-q)*w2**2
     print '(f7.2,2f7.3,2f8.4,f8.3,f10.3)', q, w1, w2, Ew, Ew2, Ew2/Ew**2, 0.8_dp*Ew2/Ew**2
  end do
```

```cpp
    for (int i = 0; i < 4; ++i) {
        const double q = qs[i], w1 = w1s[i];
        const double w2 = (1.0 - q * w1) / (1.0 - q);    // keeps E[w] = 1
        const double Ew = q * w1 + (1.0 - q) * w2;
        const double Ew2 = q * w1 * w1 + (1.0 - q) * w2 * w2;
        std::cout << std::setprecision(2) << std::setw(7) << q
                  << std::setprecision(3) << std::setw(7) << w1 << std::setw(7) << w2
                  << std::setprecision(4) << std::setw(8) << Ew << std::setw(8) << Ew2
                  << std::setprecision(3) << std::setw(8) << (Ew2 / (Ew * Ew))
                  << std::setw(10) << (0.8 * Ew2 / (Ew * Ew)) << "\n";
    }
```

The two programs print in the same format, and their output is identical:

```text
 share q   w1    w2    E[w]   E[w^2]  factor  R0(hom=0.8)
   0.50  1.500  0.500  1.0000  1.2500   1.250     1.000
   0.20  3.000  0.500  1.0000  2.0000   2.000     1.600
   0.20  4.000  0.250  1.0000  3.2500   3.250     2.600
   0.05 10.000  0.526  1.0000  5.2632   5.263     4.211
ratio of (HBI)^2 relative to the first row (same mosquito density, same cycle length):
An. stephensi, Chennai 2014               0.009         1.0
An. stephensi, North Goa 2021-23          0.060        44.4
An. stephensi, Barmer 2021-23             0.620      4745.7
An. fluviatilis S, Sundargarh 1992-94     0.910     10223.5
```

The first table is the heterogeneity factor; the second we come to below. (The C++ output is the same.) A small, heavily bitten group (5% of people at ten times the mean) multiplies $R_0$ by more than five. Lean proved only that the factor is at least one; the Fortran shows how large it can be.

## The biting factor must be measured where you are

Ross's critical value goes as $1/b'^2$, and the Macdonald product as $a^2$. Whatever the notation, the rate at which mosquitoes bite *people* enters squared. In later work that rate is often estimated as the human blood index (HBI, the proportion of blood meals taken from people) divided by the interval between feeds; that decomposition is part of the later theory, not Ross's 1911 page. Its consequence is that a vector's reputation is not a number one can borrow. Published HBI values for India's vectors vary by orders of magnitude, between species, between sibling species, and for the same species between places (from the compilation by E. O. Wilson on the house shelf, `ross-seed/wilson/human-blood-index.md`, each value checked there against its source):

| Vector, place, years | HBI | Source |
|---|---|---|
| *An. stephensi*, Besant Nagar, Chennai, 2014 | 0.009 (5 of 548 meals) | Thomas et al. 2017 |
| *An. stephensi*, North Goa, 2021–23 | 0.06 | Mohanty et al. 2026 |
| *An. stephensi*, Barmer, Rajasthan, 2021–23 | 0.62 | Mohanty et al. 2026 |
| *An. fluviatilis* species S, Sundargarh, Odisha, 1992–94 | 0.91 | Nanda et al. 1996 |
| *An. fluviatilis* species T, Nainital, 1991–94 | 0.01 | Nanda et al. 1996 |

The second table of the Fortran output above squares these ratios. It is a deliberately crude thought experiment: *if* everything else (mosquito density, feeding interval, survival, competence) were equal, a vector population with the Barmer index would carry several thousand times the reproduction number of one with the Chennai index. Everything else is not equal. Thomas et al. themselves stress that their Chennai site had abundant cattle, and Rahi et al. (2024) attribute low indices in Haryana to the *mysorensis* form of *An. stephensi*, which feeds mainly on animals. But the squared dependence means that small errors in the biting rate become large errors in the threshold, and the biting rate has to be measured locally, not taken from the species' name.

## India now, briefly

Ross made his 1897 observation in Secunderabad and worked out the bird-malaria cycle in Calcutta in 1898, so it is fitting to end with India today. The figures below are from the primary sources assembled on the house shelf (`ross-seed/reading/india-now/`, with Mesmer's verification note `00-figures-and-the-hindu-discrepancy.md`, and Wilson's `ross-seed/wilson/india-now.md`).

* **Reported cases.** India's National Center for Vector Borne Diseases Control (NCVBDC) reports 255,500 confirmed malaria cases and 86 deaths in 2024, of which 153,472 were *P. falciparum* (60.07%), from about 181.7 million people tested (NCVBDC, *Magnitude of the problem*, Table 1; the same figures appear in WHO's *World Malaria Report 2025* country profile). A figure of "around 2.27 lakh" cases attributed to 2024 in some December 2025 press reports is the 2023 total (227,564 cases, 83 deaths) with the wrong year. The NCVBDC situation table gives 233,917 cases and 76 deaths for 2025.
* **Estimated cases.** WHO's *World Malaria Report 2025* (Annex 4H) estimates 2,007,280 cases (range 1.50–2.60 million) and 3,431 deaths for India in 2024. The gap between reported and estimated is mostly cases that never reach the public reporting system.
* **Trajectory.** India left WHO's "High Burden to High Impact" group in 2024. The *National Framework for Malaria Elimination 2016–2030* aims at zero indigenous cases nationally by 2030, and the *National Strategic Plan 2023–2027* is the current operational plan under it.
* **The urban vector.** WHO's country material on *An. stephensi* describes it breeding in overhead tanks, wells, construction-site water, cement cisterns and ornamental fountains: clean, man-made water rather than the stagnant pools of Ross's day. Press accounts of the Health Ministry's 2025 technical report, as recorded in Wilson's note, name urban *An. stephensi* a national threat to the 2030 goal.

What these numbers mean for thresholds is the lesson of this chapter. A national figure averages over districts in which the local reproduction number is far below one and a few in which it is above one; WMR 2025 notes localized outbreaks in an otherwise improving picture, and a Health Ministry release (Press Information Bureau, 2026, on the house shelf) puts 64% of 2025's cases in 33 high-burden districts. A threshold computed from national averages, under homogeneous mixing, is precisely the quantity that heterogeneity makes misleading. The models in this book say where to look; they do not say what you will find.

> *Ross:* My critical value was a number of mosquitoes per man. In Chennai, or Barmer, or anywhere else, someone must still go out with a net and a needle and count them, and find out whom they bite. The mathematics tells you what to count; it does not do the counting.

## The three-way check

The companion workbook `epidemics-workbook.xlsx` computes the main quantities of Chapters 2–5 with live spreadsheet formulas (4,297 formula cells, editable yellow inputs, charts on sheets 1–3). It was recalculated with LibreOffice in headless mode, with no error cells. The Fortran and C++ programs were then compared with each other and with the workbook:

```text
C++ vs Fortran (same algorithms, IEEE double)

run_output.txt: identical (byte-for-byte)

Data files, parsed as floats:
  ross_static.dat   101 rows, max |C++ − Fortran| = 0
  generations.dat    41 rows, max |C++ − Fortran| = 0
  sir.dat           241 rows, max |C++ − Fortran| = 0
  rossmac.dat       601 rows, max |C++ − Fortran| = 0

Key values (C++ = Fortran):
  coefficient N'r/(f f')          6.5592960E-09
  critical BC at b' = 1e-4        0.6559296
  critical BC at b' = 1e-5        65.59296
  sum of q=0.8 generations 0..39  499.933539  (< 500)
  S0*beta/gamma                   1.9980
  RK4 peak I                      0.153925 at t = 27.0
  RK4 final R(120)                0.797153
  Euler final R(120)              0.804301
  x* and x(600) at m = 1          0.583333
  R0 at m = 0.15 / m = 1          0.6750 / 4.5000
  R0 at a, a/2, a/4 (m = 1)       4.5000, 1.1250, 0.2812

Largest |C++ − Fortran| over all printed and data-file numbers: 0
  (the two programs produced identical output files)

Three-way with Excel (epidemics-workbook.xlsx, LibreOffice recalc):
  The workbook matches the compiled output to the seven decimals those
  files print. The largest |xlsx − Fortran| (hence |xlsx − C++|) is
  5.00e-08, which is the rounding of the seven-decimal output files.
  See workbook/check_vs_fortran.txt.
```

The two compiled programs agree exactly, down to the last printed digit and every row of the data files. The workbook agrees with both of them to the seven decimals those files print; the remaining difference, $5 \times 10^{-8}$, is that rounding. Three independent implementations, in two compiled languages and a spreadsheet, agree, and all three agree with the closed forms that Lean proved.

## Exercise

Exercise 6.1: equal weights give a factor of exactly one, so heterogeneity is the *only* way the factor rises above one.


# Bibliography {-}

Status marks: **read** = the passage used was read from the text on the house shelf for this book; **partly read** = on the shelf, only the parts cited were read; **unread** = cited from a secondary account or from general knowledge of the literature, not read for this book.

## Ross's own work {-}

* Ross, R. (1897). On some peculiar pigmented cells found in two mosquitos fed on malarial blood. *British Medical Journal* 2 (1929): 1786–1788. *Partly read* (opening and dissection notes, via E. O. Wilson's transcription on the shelf).
* Ross, R. (1898). *Report on the Cultivation of Proteosoma, Labbé, in Grey Mosquitos.* Calcutta: Office of the Superintendent of Government Printing, India. *Title page read* (archive.org b30556983; Public Domain Mark).
* Ross, R. (1911). *The Prevention of Malaria*, 2nd ed. London: John Murray. Notes, §13, "The Static Malaria Equation", pp. 673–674. *Read* (OCR of archive.org b21351508; definitions and the table on p. 674 checked against the page image by Kolmogorov; constants on p. 673 from OCR only).
* Ross, R. (1916). An application of the theory of probabilities to the study of a priori pathometry. Part I. *Proceedings of the Royal Society of London A* 92: 204–230. *Contents page read; body unread.*
* Ross, R., and Hudson, H. P. (1917). An application of the theory of probabilities to the study of a priori pathometry. Part II. *Proc. R. Soc. Lond. A* 93: 212–225. *Contents page read; body unread.*
* Ross, R., and Hudson, H. P. (1917). An application of the theory of probabilities to the study of a priori pathometry. Part III. *Proc. R. Soc. Lond. A* 93: 225–240. *Contents page read; body unread.*

## Contemporaries and rivals {-}

* Grassi, B., Bignami, A., and Bastianelli, G. (1898). Ulteriori ricerche sul ciclo dei parassiti malarici umani nel corpo del zanzarone. Nota preliminare, dated Rome, 22 December 1898. *Rendiconti della R. Accademia dei Lincei*, ser. 5, vol. 8 (1899). *On the shelf (sources/rivals/, Crowley's fetch); unread for this book.*

## Later epidemic theory {-}

* Kermack, W. O., and McKendrick, A. G. (1927). A contribution to the mathematical theory of epidemics. *Proc. R. Soc. Lond. A* 115: 700–721. *Partly read* (opening section).
* Macdonald, G. (1952). The analysis of equilibrium in malaria. *Tropical Diseases Bulletin* 49: 813–829. *Unread* (no free text; described from Smith et al. 2012).
* Macdonald, G. (1957). *The Epidemiology and Control of Malaria.* London: Oxford University Press. *Unread* (in copyright).
* Dye, C., and Hasibeder, G. (1986). Population dynamics of mosquito-borne disease: effects of flies which bite some people more frequently than others. *Transactions of the Royal Society of Tropical Medicine and Hygiene* 80: 69–77. *Unread.*
* Diekmann, O., Heesterbeek, J. A. P., and Metz, J. A. J. (1990). On the definition and the computation of the basic reproduction ratio $R_0$ in models for infectious diseases in heterogeneous populations. *Journal of Mathematical Biology* 28: 365–382. *Unread.*
* Anderson, R. M., and May, R. M. (1991). *Infectious Diseases of Humans: Dynamics and Control.* Oxford University Press. *Unread.*
* van den Driessche, P., and Watmough, J. (2002). Reproduction numbers and sub-threshold endemic equilibria for compartmental models of disease transmission. *Mathematical Biosciences* 180: 29–48. *Unread.*
* Smith, D. L., and McKenzie, F. E. (2004). Statics and dynamics of malaria infection in *Anopheles* mosquitoes. *Malaria Journal* 3: 13. *On the shelf; partly read via the house summary.*
* Smith, D. L., McKenzie, F. E., Snow, R. W., and Hay, S. I. (2007). Revisiting the basic reproductive number for malaria and its implications for malaria control. *PLoS Biology* 5(3): e42. *Unread.*
* Smith, D. L., Battle, K. E., Hay, S. I., Barker, C. M., Scott, T. W., and McKenzie, F. E. (2012). Ross, Macdonald, and a theory for the dynamics and control of mosquito-transmitted pathogens. *PLoS Pathogens* 8(4): e1002588. *On the shelf; partly read via the house summary.*

## Vector bionomics in India {-}

All four are cited from E. O. Wilson's compilation `ross-seed/wilson/human-blood-index.md`, where the passages are transcribed verbatim; *read by Wilson, not re-read for this book.*

* Nanda, N., et al. (1996). *Anopheles fluviatilis* complex: host feeding patterns of species S, T, and U. *Journal of the American Mosquito Control Association* 12(1): 147–149.
* Thomas, S., et al. (2017). Resting and feeding preferences of *Anopheles stephensi* in an urban setting, perennial for malaria. *Malaria Journal* 16: 111.
* Rahi, M., et al. (2024). Malaria vector bionomics: countrywide surveillance study on implications for malaria elimination in India. *JMIR Public Health and Surveillance* 10: e42050.
* Mohanty, A. K., et al. (2026). A multicentric study on understanding the bionomics of Indian malaria vectors across diverse eco-epidemiological settings. *Parasites & Vectors* (8 January 2026).

## India's malaria programme {-}

On the shelf under `ross-seed/reading/india-now/`; figures as verified there (fetched 7 December 2026).

* National Center for Vector Borne Diseases Control (NCVBDC), Government of India. *Magnitude of the problem*, Table 1 (page updated 4 December 2026), and *Malaria Situation* (state-wise table, 2026).
* World Health Organization (2025). *World Malaria Report 2025*, India country profile and Annexes 4H, 4I, 4L.
* Government of India (2016). *National Framework for Malaria Elimination in India 2016–2030.*
* Government of India (2023). *National Strategic Plan for Malaria Elimination 2023–2027.*
* World Health Organization. *Surveillance and control of* Anopheles stephensi*: country experiences* (India chapter, extract read).

## Lean and Mathlib {-}

* de Moura, L., and Ullrich, S. (2021). The Lean 4 theorem prover and programming language. In *Automated Deduction – CADE 28*, LNCS 12699, 625–635.
* The mathlib Community (2020). The Lean mathematical library. In *Proceedings of the 9th ACM SIGPLAN International Conference on Certified Programs and Proofs (CPP 2020)*, 367–381.
* Mathlib4, release tag v4.34.1 (commit d13f23b), used for every proof in this book.
