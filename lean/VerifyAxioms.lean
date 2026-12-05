module
-- SPDX-License-Identifier: Apache-2.0
-- Copyright (c) 2026 Alexander Stephen Donahue

import PalomarSolution
import WeylMagic.NonVacuity
import WeylMagic.AdversarialTests

/-!
# Strict Kernel Axiom Audit (`VerifyAxioms.lean`)

Prints exact transitive axiom footprints for:
- All **12 Palomar Comparator targets** (`WeylMagic.Palomar.prove_t2a`–`prove_t2f`,
  `prove_t3a`–`prove_t3d`, `prove_t5b`, `prove_t5c`),
- All **12 supporting library theorems outside Comparator** (`WeylMagic.Solution.prove_t1a`–`prove_t1d`,
  `prove_t3e`, `prove_t4a`–`prove_t4d`, `prove_t5a`, `prove_t5d`, `prove_all_weyl_magic_theorems`),
- The direct arbitrary-bent `n = 4` rupture bridge (`WeylMagic.n4_z4_bent_hyperplane_rupture_arbitrary_bent`),
- All **6 pillar non-vacuity witnesses** (`WeylMagic.NonVacuity`), and
- All **8 adversarial boundary refutations** (`WeylMagic.AdversarialTests`),

for **39 audited declarations total**. Every declaration must depend ONLY on a subset of
`{propext, Classical.choice, Quot.sound}` (zero `sorryAx`, zero `Lean.ofReduceBool`, zero custom axioms).
-/

-- 12 Palomar Comparator targets (bent-function theorems & exact Weyl–Heisenberg certificates)
#print axioms WeylMagic.Palomar.prove_t2a
#print axioms WeylMagic.Palomar.prove_t2b
#print axioms WeylMagic.Palomar.prove_t2c
#print axioms WeylMagic.Palomar.prove_t2d
#print axioms WeylMagic.Palomar.prove_t2e
#print axioms WeylMagic.Palomar.prove_t2f
#print axioms WeylMagic.Palomar.prove_t3a
#print axioms WeylMagic.Palomar.prove_t3b
#print axioms WeylMagic.Palomar.prove_t3c
#print axioms WeylMagic.Palomar.prove_t3d
#print axioms WeylMagic.Palomar.prove_t5b
#print axioms WeylMagic.Palomar.prove_t5c

-- 12 supporting library theorems outside Palomar Comparator scope
#print axioms WeylMagic.Solution.prove_t1a
#print axioms WeylMagic.Solution.prove_t1b
#print axioms WeylMagic.Solution.prove_t1c
#print axioms WeylMagic.Solution.prove_t1d
#print axioms WeylMagic.Solution.prove_t3e
#print axioms WeylMagic.Solution.prove_t4a
#print axioms WeylMagic.Solution.prove_t4b
#print axioms WeylMagic.Solution.prove_t4c
#print axioms WeylMagic.Solution.prove_t4d
#print axioms WeylMagic.Solution.prove_t5a
#print axioms WeylMagic.Solution.prove_t5d
#print axioms WeylMagic.Solution.prove_all_weyl_magic_theorems

-- Underlying arbitrary-bent bridge, 6 non-vacuity witnesses, and 8 adversarial refutations
#print axioms WeylMagic.n4_z4_bent_hyperplane_rupture_arbitrary_bent
#print axioms WeylMagic.nonvacuity_pillar1_odd_obstruction
#print axioms WeylMagic.nonvacuity_pillar1_n2_mub_spectrum
#print axioms WeylMagic.nonvacuity_pillar2_symplectic_and_bent
#print axioms WeylMagic.nonvacuity_pillar3_dual_witnesses
#print axioms WeylMagic.nonvacuity_pillar4_tower_and_ame
#print axioms WeylMagic.nonvacuity_pillar5_gauss_and_qgt
#print axioms WeylMagic.refute_two_adic_obstruction_at_n1_and_n2
#print axioms WeylMagic.refute_rothaus_at_m1
#print axioms WeylMagic.refute_fermat_axis_locking_for_odd_pow2
#print axioms WeylMagic.refute_w42_super_mub_at_alpha4
#print axioms WeylMagic.refute_w44_super_mub_at_alpha4
#print axioms WeylMagic.refute_two_stab_optimal_at_n5
#print axioms WeylMagic.refute_n4_tower_reaches_mub
#print axioms WeylMagic.refute_reducible_char3_poly
