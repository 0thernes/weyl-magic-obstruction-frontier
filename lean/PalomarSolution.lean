module
-- SPDX-License-Identifier: Apache-2.0
-- Copyright (c) 2026 Alexander Stephen Donahue

public import Challenge
public import Solution

/-!
# Palomar Verified Solution (`PalomarSolution.lean`)

Discharges all 12 Palomar Comparator theorem obligations declared in `PalomarChallenge.lean`
(the bent-function & symplectic obstruction chain `prove_t2a`–`prove_t2f` and the exact
Weyl–Heisenberg cyclotomic & Super-MUB certificates `prove_t3a`–`prove_t3d`, `prove_t5b`,
`prove_t5c`) with identical namespace, theorem names, and definitional types for 6-kernel
comparator verification.

Supporting arithmetic/algebraic library lemmas (`prove_t1a`–`prove_t1d`, `prove_t3e`,
`prove_t4a`–`prove_t4d`, `prove_t5a`, `prove_t5d`, and `prove_all_weyl_magic_theorems`)
remain proved in `WeylMagic.Solution` outside the Palomar Comparator selection.
-/

namespace WeylMagic.Palomar

@[expose] public section

theorem prove_t2a : WeylMagic.Spec.stmt_t2a := WeylMagic.Solution.prove_t2a
theorem prove_t2b : WeylMagic.Spec.stmt_t2b := WeylMagic.Solution.prove_t2b
theorem prove_t2c : WeylMagic.Spec.stmt_t2c := WeylMagic.Solution.prove_t2c
theorem prove_t2d : WeylMagic.Spec.stmt_t2d := WeylMagic.Solution.prove_t2d
theorem prove_t2e : WeylMagic.Spec.stmt_t2e := WeylMagic.Solution.prove_t2e
theorem prove_t2f : WeylMagic.Spec.stmt_t2f := WeylMagic.Solution.prove_t2f
theorem prove_t3a : WeylMagic.Spec.stmt_t3a := WeylMagic.Solution.prove_t3a
theorem prove_t3b : WeylMagic.Spec.stmt_t3b := WeylMagic.Solution.prove_t3b
theorem prove_t3c : WeylMagic.Spec.stmt_t3c := WeylMagic.Solution.prove_t3c
theorem prove_t3d : WeylMagic.Spec.stmt_t3d := WeylMagic.Solution.prove_t3d
theorem prove_t5b : WeylMagic.Spec.stmt_t5b := WeylMagic.Solution.prove_t5b
theorem prove_t5c : WeylMagic.Spec.stmt_t5c := WeylMagic.Solution.prove_t5c

end

end WeylMagic.Palomar
