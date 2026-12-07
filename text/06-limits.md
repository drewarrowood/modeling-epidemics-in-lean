# What the proofs prove, and what they do not

Every theorem in this book is a conditional: *if* the quantities obey these equations with these signs, *then* the threshold behaves so. Lean has checked the "then" with a thoroughness no referee can match. It has not checked, and cannot check, the "if". This last chapter is about the gap between the two. The Lean file is `EpiLean/Limits.lean`; the Fortran `fortran/limits.f90`; the C++ `cpp/limits.cpp`.

## What Lean has verified

Concretely, `lake build` has checked that:

* each theorem follows from its stated hypotheses, the definitions in `EpiLean/`, and Mathlib, with no `sorry`;
* the logical foundation used is only Lean's standard axioms. The command `#print axioms` lists them for any theorem:

{{lean Limits.lean region §6.axioms}}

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

{{lean Limits.lean def mean}}

{{lean Limits.lean def meanSq}}

{{lean Limits.lean theorem mean_sq_le}}

{{lean Limits.lean theorem factor_ge_one}}

The practical consequence is that the homogeneous formula can only *under*state the reproduction number. A worked case, checked exactly:

{{lean Limits.lean theorem hidden_epidemic}}

A district whose homogeneous $R_0$ is computed as $0.8$, and is reported as below threshold, can sustain transmission if a fifth of its people take bites at three times the average rate. `limits.f90` and `cpp/limits.cpp` tabulate a few such cases, all with mean weight one:

{{fortran limits.f90 lines 13-19}}

{{cpp limits.cpp lines 16-26}}

The two programs print in the same format, and their output is identical:

{{output limits}}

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

{{include ../cpp/check_vs_fortran.txt}}

The two compiled programs agree exactly, down to the last printed digit and every row of the data files. The workbook agrees with both of them to the seven decimals those files print; the remaining difference, $5 \times 10^{-8}$, is that rounding. Three independent implementations, in two compiled languages and a spreadsheet, agree, and all three agree with the closed forms that Lean proved.

## Exercise

Exercise 6.1: equal weights give a factor of exactly one, so heterogeneity is the *only* way the factor rises above one.
