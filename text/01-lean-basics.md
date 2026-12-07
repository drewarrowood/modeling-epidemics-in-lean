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

{{lean Basics.lean region §1.2}}

The command `#check` asks Lean for the type of an expression; `#eval` asks it to compute. Here `#check cases` prints `cases : ℕ`, and the two `#eval` lines print `42` and `1`. Note that `ratio + 1/4` computes *exactly* in `ℚ`: there is no rounding. (Real numbers in Lean are not computable at all; they exist for proving. When we need numbers to a few decimal places, we use Fortran.)

A function is written `fun x => …`, or, more often, as a definition with arguments, like `double (n : ℕ) : ℕ`. The type of `double` is `ℕ → ℕ`. The function `force (a y : ℝ) : ℝ` takes two reals and returns one; its type is `ℝ → ℝ → ℝ`. Applying a function is written by juxtaposition: `double 21`, `force a y`, no parentheses needed.

## Propositions are types

Now the central idea. A statement such as `2 + 2 = 4` is also a type, of sort `Prop`. A *proof* of the statement is a value of that type. Writing

{{lean Basics.lean theorem two_plus_two}}

declares a theorem named `two_plus_two` whose type is the proposition `2 + 2 = 4`, and supplies the proof term `rfl` ("reflexivity": both sides compute to the same thing). If the proof were wrong, the file would not compile.

Most proofs are not written as terms but as *tactic scripts*, introduced by `by`. A tactic transforms the current *goal* (what remains to be proved) until nothing remains:

{{lean Basics.lean theorem double_eq}}

After `unfold double` the goal is `2 * n = n + n`; the tactic `ring` proves any identity that holds in every commutative ring.

## Tactics for real-number arithmetic

Epidemic models are mostly inequalities between real numbers, and five tactics do most of the work in this book.

{{lean Basics.lean region §1.4}}

* `norm_num` decides closed numerical statements, with decimals treated exactly: `0.6559 < 1`.
* `linarith` proves a linear inequality that follows from hypotheses in the context by adding them up with non-negative coefficients. Here it chains `x < y` and `y ≤ 3`.
* `positivity` proves goals of the form `0 < e` or `0 ≤ e` by looking at the *shape* of `e`: products and quotients of positive things are positive, squares are non-negative, and so on. It uses hypotheses such as `ha : 0 < a` that are in context.
* `field_simp` clears denominators, given proofs that they are non-zero, and then usually closes the goal or leaves one for `ring`.
* `nlinarith` (not shown here, used often later) is `linarith` that is allowed to multiply hypotheses together first; it handles many simple non-linear inequalities.

Hypotheses are named arguments in parentheses, e.g. `(ha : 0 < a)`. Arguments in curly braces `{a y₁ y₂ : ℝ}` are *implicit*: Lean works them out from the other arguments. The next theorem uses a library lemma directly:

{{lean Basics.lean region §1.4b}}

`mul_le_mul_of_nonneg_left` is Mathlib's name for "if $b \le c$ and $0 \le a$ then $ab \le ac$". Mathlib names lemmas systematically after their statement, which makes them guessable after a while; in the editor, `exact?` will search for one.

## Implication, for-all, there-exists, if-and-only-if

Logical connectives are types too. A proof of `P → Q` is a function turning proofs of `P` into proofs of `Q`; a proof of `∀ x, P x` is a function from `x` to a proof of `P x`. A proof of `∃ y, P y` is a pair: a witness and a proof about it. A proof of `P ↔ Q` is a pair of implications, and `constructor` splits the goal into the two directions:

{{lean Basics.lean region §1.5}}

The anonymous-constructor brackets `⟨x + 1, by linarith⟩` package the witness `x + 1` with a proof that `x < x + 1`. In the `↔` proof, `intro h` names the hypothesis of each direction, and `·` focuses on one goal at a time.

## Bundling the parameters of a model

Models come with parameters and side conditions. A `structure` packages them, so that a theorem can take "a set of rates" as one argument:

{{lean Basics.lean region §1.6}}

Given `p : Rates`, the fields are `p.β`, `p.γ`, and the proofs `p.hβ`, `p.hγ`. `div_pos` is the lemma "positive divided by positive is positive". We will use the same pattern for the Ross–Macdonald parameters in Chapter 5.

> *Ross:* I came to mathematics largely by my own reading, so I sympathise with any reader who finds a new notation an obstacle. Persist. The notation is only a way of being unable to cheat.

## Exercises

Exercise 1.1 in `Exercises/Exercises.lean` asks you to finish a `norm_num` proof. Replace the `sorry` and run `lake env lean Exercises/Exercises.lean`; when the warning "declaration uses `sorry`" disappears for that line, you have proved it.
