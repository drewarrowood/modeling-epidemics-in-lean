# Ross–Macdonald and $R_0$: a later framing

This chapter is entirely on the second shelf. George Macdonald (1903–1967), in papers of the early 1950s and in his book *The Epidemiology and Control of Malaria* (1957), recast Ross's threshold as a *reproduction rate*: the number of new infections that arise, in a population with no immunity, from one infection, after the full cycle through the mosquito. It is from this line of work, joined later by the general theory of the reproduction number for structured populations, that the symbol $R_0$ and its control arguments come. Neither Macdonald's 1952 paper nor his 1957 book is on the house shelf (the paper has no free text, and the book is still in copyright). What we say about Macdonald is therefore taken from the open-access history by Smith et al. (2012), which is on the shelf, and the model below is a modern textbook model in the Ross–Macdonald family, not a transcription of Macdonald's pages. In particular we leave out the factor $e^{-\mu n}$ (the probability that a mosquito survives the parasite's incubation period of $n$ days), which Macdonald included and which makes mosquito survival matter even more than it does here.

The Lean file is `EpiLean/RossMacdonald.lean`, the Fortran `fortran/rossmac.f90`, the C++ `cpp/rossmac.cpp`, the workbook *Sheet MosquitoMan* and *Sheet R0_Macdonald*.

## The model

Let $x$ be the proportion of people infected and $y$ the proportion of female mosquitoes infected. Write $m$ for mosquitoes per person, $a$ for bites on people per mosquito per day, $b$ and $c$ for the probabilities that a bite infects the person (from an infected mosquito) or the mosquito (from an infected person), $r$ for the human recovery rate and $\mu$ for the mosquito death rate. Then
$$
x' = m a b\, y (1 - x) - r x, \qquad y' = a c\, x (1 - y) - \mu y.
$$
The assumptions, again: homogeneous mixing (every mosquito equally likely to bite every person), constant rates, constant mosquito density, no human immunity, no incubation delay. A Lean structure collects the parameters and their positivity:

{{lean RossMacdonald.lean structure Params}}

## Two legs and their product

Count one complete cycle of transmission. One infected person, infectious for $1/r$ days on average, is bitten by $m a$ mosquitoes per day, and each bite infects with probability $c$: that is $m a c / r$ mosquitoes infected. Each infected mosquito lives $1/\mu$ days, bites $a$ times a day, and each bite infects with probability $b$: $a b/\mu$ people infected. The product is the number of people infected, via mosquitoes, by one person:

{{lean RossMacdonald.lean def legVH}}

{{lean RossMacdonald.lean def legHV}}

{{lean RossMacdonald.lean def R0}}

{{lean RossMacdonald.lean theorem R0_eq_legs}}

{{lean RossMacdonald.lean theorem R0_pos}}

The structure field accessors `p.m`, `p.a`, … read naturally, and the pattern `have := p.hr.ne'` puts `p.r ≠ 0` into the context for `field_simp` to use. (`h.ne'` turns `0 < x` into `x ≠ 0`.)

As in Ross's equation, the biting rate $a$ appears squared, once in each leg:

{{lean RossMacdonald.lean theorem R0_bite_scale}}

The notation `{ p with a := p.a / k, ha := … }` is Lean's *structure update*: a copy of `p` with the field `a` changed, and the proof that the new `a` is positive supplied alongside.

## The endemic equilibrium

The equilibrium equations set both derivatives to zero:

{{lean RossMacdonald.lean def IsEquilibrium}}

The disease-free state $(0,0)$ is always one:

{{lean RossMacdonald.lean theorem zero_isEquilibrium}}

To find the other, solve the second equation for $y = acx/(\mu + acx)$, substitute into the first, and divide by $x \ne 0$:
$$
r(\mu + acx) = m a^2 b c\,(1 - x)
\quad\Longrightarrow\quad
x^* = \frac{m a^2 b c - r\mu}{a c\,(r + m a b)}.
$$

{{lean RossMacdonald.lean def xStar}}

{{lean RossMacdonald.lean def yStar}}

That this really is an equilibrium, whenever $R_0 > 1$, is a mechanical but error-prone calculation, which is exactly the kind of thing to give to Lean:

{{lean RossMacdonald.lean theorem star_isEquilibrium}}

and it is a positive prevalence exactly when $R_0 > 1$:

{{lean RossMacdonald.lean theorem xStar_pos_iff}}

## Ross's shape, recovered

Now divide numerator and denominator of $x^*$ by $a^2 b c$:
$$
x^* = \frac{m - \dfrac{r\mu}{a^2 b c}}{m + \dfrac{r}{ab}}.
$$
This has exactly the form of Ross's equation (ag), $(A - BC)/(A + C)$, with $A = m$, $C = r/(ab)$ and $B = \mu/(ac)$, so $BC = r\mu/(a^2bc)$.

{{lean RossMacdonald.lean theorem xStar_ross_form}}

{{lean RossMacdonald.lean theorem R0_gt_one_iff_m}}

The second theorem says that the modern condition $R_0 > 1$ and the 1911 condition "more mosquitoes per person than the critical value" are the same inequality in this model. It is tempting to say Ross "had $R_0$". He did not. He had a critical density of mosquitoes, from a static equation, and the two formulations agree here because both are built on the same assumptions. The reproduction-number reading, which says what one case does, and which makes control a matter of pushing a product below one, is Macdonald's contribution and that of the later theory. And the identification of Ross's $B$ and $C$ with $\mu/(ac)$ and $r/(ab)$ is ours: it matches the *shape* of his $B = N'/(b'f)$, $C = r/(b'f')$ (one biting factor in each, with $b'$ playing the part of $a$), but we have not read his derivation closely enough to claim his constants mean exactly these rates.

> *Ross:* I will accept the compliment of the resemblance and decline the rest. Macdonald put the mosquito's longevity at the centre of the matter, where I had put her numbers. He was right to, and it was his doing.

## The square-root convention

There is a small trap in the word "reproduction number" for vector-borne diseases. In the general theory of Diekmann, Heesterbeek and Metz (1990), later made routine by van den Driessche and Watmough (2002), $R_0$ is defined as the spectral radius (largest eigenvalue) of a *next-generation matrix* that records how many infections of each type one infection of each type produces. For our model the matrix has only off-diagonal entries,
$$
K = \begin{pmatrix} 0 & \text{(vector→human)} \\ \text{(human→vector)} & 0 \end{pmatrix},
$$
because humans infect only mosquitoes and mosquitoes only humans. Its eigenvalues are $\pm\sqrt{\text{product}}$. So by that definition $R_0$ is the *square root* of the Macdonald product: one "generation" is half a cycle. Both conventions are in use, and a paper's $R_0 = 4$ may mean the other's $16$. The threshold, fortunately, is the same:

{{lean RossMacdonald.lean theorem sqrt_threshold}}

and the eigenvector claim is a two-line computation:

{{lean RossMacdonald.lean theorem ngm_eigen}}

Read `ngm_eigen` as: the vector $(\sqrt u, \sqrt v)$ is multiplied by $\sqrt{uv}$ when the matrix $\begin{pmatrix}0&u\\v&0\end{pmatrix}$ is applied to it. (We have not formalised "spectral radius", only exhibited the eigenvalue.) In this book, $R_0$ means the Macdonald-style product unless said otherwise; *Sheet R0_Macdonald* shows both.

## Watching it converge

`rossmac.f90` takes daily Euler steps of the two equations for 600 days, for two mosquito densities, with $a = 0.3$, $b = c = 0.5$, $r = 0.05$ and $\mu = 0.1$ per day. These are illustrative values, not measurements:

{{fortran rossmac.f90 lines 17-24}}

The C++ program keeps the same rates in a `Params` struct, which also knows $R_0$ and the endemic formula `xStar` from Chapter 5's Lean file, and takes the same Euler step:

{{cpp rossmac.cpp lines 10-23}}

{{cpp rossmac.cpp lines 39-46}}

The two programs print in the same format, and their output is identical:

{{output rossmac}}

The critical density for these parameters is $0.222$ mosquitoes per person. At $m = 0.15$ we are below it ($R_0 = 0.675$) and the infection dies out (to $6\times10^{-6}$ after 600 days, and still falling). At $m = 1$ ($R_0 = 4.5$) the human prevalence settles at $0.583333$, the value of the Lean formula `xStar` to all six printed decimals. And halving or quartering the biting rate divides $R_0$ by four or sixteen (`R0_bite_scale`), taking it from 4.5 to 1.125 and then below one. *Sheet MosquitoMan* reproduces the same 600-day iteration with formulas; it agrees with the Fortran values to within $5 \times 10^{-8}$, the rounding of the Fortran output file.

![The Ross–Macdonald-type model below ($m = 0.15$) and above ($m = 1$) the critical density, with the equilibrium $x^*$ proved in Lean. Computed by `rossmac.f90`.](../figures/rossmac.pdf){width=85%}

## Exercise

Exercise 5.1: doubling the mosquito density doubles the product. What does it do to the square-root convention's $R_0$?
