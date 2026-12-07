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
