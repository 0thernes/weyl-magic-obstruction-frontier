<!-- SPDX-License-Identifier: CC-BY-4.0 -->
# Statement-Fidelity Audit (`docs/statement-fidelity.md`)

A machine-checked Lean 4 proof guarantees logical derivation of the **formalized** proposition from Lean's axioms — it does **not** automatically guarantee that the formalized proposition faithfully matches the mathematical claim in the manuscript. Following the Defensible Independent AI Research Playbook (v1.3), this document maps **every** audited Lean 4.35.0 declaration in `lean/` line-by-line to its mathematical statement, explicitly separates the **12 Palomar Comparator targets** (`lean/comparator.json`) from the **12 supporting library theorems outside Comparator** (`WeylMagic.Solution`), credits all classical/prior mathematical origins (Rothaus 1976, Alltop 1980, Damski et al. 2026), and links every non-vacuity and adversarial boundary check.

## 1A. Palomar Comparator Selection (`lean/comparator.json` — 12 Self-Contained Targets)

These **12 theorems** (`lean/PalomarChallenge.lean` ↔ `lean/PalomarSolution.lean`) are the exact targets checked by `lake comparator --config comparator.json --paranoid` across six independent kernels. They cover the **bent-function & symplectic obstruction chain (`T2a`–`T2f`)** and the **exact Weyl–Heisenberg cyclotomic & Super-MUB certificates (`T3a`–`T3d`, `T5b`, `T5c`)**.

| Target ID | Palomar Comparator Symbol | Exact Formalized Proposition in Lean 4.35.0 | Paper Claim & Prior-Art Attribution | Formalization Scope / Bridges (Explicitly Disclosed) |
|---|---|---|---|---|
| **`T2a`** | `WeylMagic.Palomar.prove_t2a` (`symplectic_lagrangian_rigidity`) | For any `PauliSubgroup n H` and Bloch spectrum `c` supported off `H` obeying `(∑_{h∈H} (-1)^{ω(h,r)}) c_r = 0` for `r ≠ 0`, `∀ r ∈ H^⊥, r ∈ H` | Section 3.1 (original symplectic character-sum lemma) | Self-contained finite symplectic character-sum theorem on `𝔽₂^(2n)`; paper eq. (6) derives the character-sum identity from `∑_{h∈H} P_h ρ P_h^† = I`. |
| **`T2b`** | `WeylMagic.Palomar.prove_t2b` (`fermat_gaussian_pow2_locking`) | `∀ m R I : Int, R^2 + I^2 = (2^m)^2 → (R = ±2^m ∧ I = 0) ∨ (R = 0 ∧ I = ±2^m)` | Theorem 3.1 (Diophantine axis-locking lemma) | Self-contained universal Diophantine theorem for all `m`; paper eq. (7) applies Walsh inversion to equimodular states to place `2^m \overline{u_x} u_{x⊕a} ∈ ℤ[i]`. |
| **`T2c`** | `WeylMagic.Palomar.prove_t2c` (`rothaus_degree_bound_all_m`) | `∀ m ≥ 2, ∀ f, IsBent m f → ∀ M, m < popcount (2*m) M → anfSum (2*m) f M % 2 = 0` | Theorem 3.2 (**independently proves** Oscar S. Rothaus 1976, `DOI:10.1016/0097-3165(76)90024-8`) | **None** — exact universal zero-Mathlib proof of Poisson summation and Rothaus's ANF degree bound for all `m ≥ 2` directly from `IsBent`. |
| **`T2d`** | `WeylMagic.Palomar.prove_t2d` (`n4_quad_bent_count_and_triple`) | Exactly `28` of `64` homogeneous quadratic forms on `𝔽₂⁴` are bent (`28×32 = 896`), and every bent quadratic form admits a zero-sum 3-hyperplane triple | Theorem 3.3 (classification + triple) | **None** — exact kernel-decided classification over all `64` forms. |
| **`T2e`** | `WeylMagic.Palomar.prove_t2e` (`n4_z4_bent_hyperplane_rupture`) | For every bent quadratic `qMask < 64`, every affine shift `(lin, c0)`, and every lift `h`, no `ℤ₄` state satisfies `|z4RealExpect4 (deg2Eval4 qMask lin c0) h d| = 4` for all `0 < d < 16` | Theorem 3.3 (quadratic rupture) | **None** for degree-≤2 `ℤ₄` states; closed for arbitrary bent `f` by `prove_t2f`. |
| **`T2f`** | `WeylMagic.Palomar.prove_t2f` (`n4_z4_bent_hyperplane_rupture_arbitrary_bent`) | For EVERY arbitrary Boolean function `f : Nat → Bool` satisfying `IsBent 2 f` and EVERY lift `h : Nat → Bool`, `(∀ d, 0 < d → d < 16 → z4RealExpect4 f h d = 4 ∨ z4RealExpect4 f h d = -4) → False` | Theorem 3.3 (arbitrary-bent rupture closure) | **100% kernel-closed inside Comparator** from arbitrary `IsBent 2 f` via `T2c → Möbius ANF extraction → T2d → T2e`! Paper Sec. 3 links equimodular `W(2)^⊗4` fiducials to `ℤ₄` states (`T2b`) and bent `f` (Parseval + Wiener–Khinchin). |
| **`T3a`–`T3b`** | `WeylMagic.Palomar.prove_t3a`, `prove_t3b` | Exact `ℤ[ζ₈]` norm & squared displacement counts for `psi42Z8` (`(1,7,56,0)`) in `W(4)⊗W(2)` and `psi44Z8` (`(1,15,240,0)`) in `W(4)⊗W(4)` | Theorem 4.1(1)–(2) (original exact non-flat 2-torsion WH-MUB certificates) | **None** — exact cyclotomic ring arithmetic over `ℤ[z]/(z^4 + 1)` and explicit Weyl–Heisenberg evaluators `w42ExpectZ8`/`w44ExpectZ8` inside `PalomarChallenge.lean`. |
| **`T3c`–`T3d`** | `WeylMagic.Palomar.prove_t3c`, `prove_t3d` | Exact `ℤ[i]` norm and cleared-denominator `Φ_4, Φ_6, Φ_8` inequalities proving `v42` and `v44` strictly beat WH-MUB at `α = 2, 3` and reverse at `α = 4` (0 axioms) | Theorem 4.1(3)–(4) (original Super-MUB counterexamples & `α`-crossover) | **None** — pure exact Gaussian-integer Weyl–Heisenberg evaluation with zero axioms. |
| **`T5b`** | `WeylMagic.Palomar.prove_t5b` (`universal_gauss_sum_flat_modulus`) | Universal `ℤ[ζ₉]` bilinear Gauss-sum flat-modulus theorem: translation reindexing + zero off-diagonal shifts + `D` on diagonal implies `|∑ χ(x)|^2 = D` | Theorem 6.1(2) (general cyclotomic Gauss-sum lemma) | **None** — exact algebraic proof in `ℤ[ζ₉]`. |
| **`T5c`** | `WeylMagic.Palomar.prove_t5c` | Exact radix-3 FFT `ℤ[ζ₉]` WH-MUB certificates for `W(3)^⊗{1,2,3}` (`D=3,9,27`) AND exact `ℤ[ζ₅]` WH-MUB certificates for `W(5)^⊗{1,2}` (`D=5,25`) | Theorem 6.1(2). **Prior-art attribution:** char-3 MUB existence via `GR(9,n)` is due to Damski et al. (`arXiv:2603.15550`); char-5 phase sequences are **Alltop's classical 1980 cubic construction** (W. O. Alltop, *IEEE Trans. Inform. Theory* 26(3):350–354, 1980, `DOI:10.1109/TIT.1980.1056185`): `alltop5_n1` = standard Alltop cubic `x³ mod 5` over `𝔽₅`, `alltop5_n2` = cubic trace `Tr_{𝔽₂₅/𝔽₅}((x₀+x₁a)³) = 2x₀³ + 2x₀x₁² (mod 5)` over `𝔽₂₅ = 𝔽₅[a]/(a²-2)` in basis `{1,a}`. | **None** for `D ≤ 27` (`[LEAN-6K]`); here we specify and machine-check these concrete cyclotomic certificates in zero-Mathlib Lean 4 (distinct from originating Alltop's construction or first proving char-3 existence). `W(3)^⊗4` (`D=81`) is verified outside Lean in Rust/C11 (`[EXACT-COMP]`). |

## 1B. Supporting Library Theorems Outside Palomar Comparator (`lean/Solution.lean` — 12 Declarations)

These **12 declarations** remain formally proved in `lean/WeylMagic/*.lean` and `lean/Solution.lean` (and audited in `lean/VerifyAxioms.lean`), but are **intentionally excluded from `lean/comparator.json`** because their research significance for physical quantum states depends on derivations presented in `paper/main.tex` outside the Lean Comparator contract:

| Target ID | `Solution.lean` Symbol | Exact Formalized Proposition in Lean 4.35.0 | Paper Claim Mapped | Why Excluded from Palomar Comparator (Explicit Paper Bridge) |
|---|---|---|---|---|
| **`T1a`–`T1c`** | `WeylMagic.Solution.prove_t1a`–`prove_t1c` | Odd `n ≥ 3` implies `2^n(2^n-2)^2 ≠ K^2` (`T1a`), `IsScaledPauliMUBSpectrum n s → ∃ K, 2^n(2^n-2)^2 = K^2` (`T1b`), hence `¬ IsScaledPauliMUBSpectrum n s` (`T1c`) | Theorem 2.1(1)–(2) | Paper eq. (4) derives `IsScaledPauliMUBSpectrum` from pure-state Pauli idempotence `ρ² = ρ` on `ℂ^{2^n}`; the Lean predicate starts from that reduced integer-array equation. |
| **`T1d`** | `WeylMagic.Solution.prove_t1d` | `IsScaledPauliMUBSpectrum 1 n1MubSign` AND exact `n = 2` `ℤ[i]^4` fiducial `(1,1,1,i)` (`norm2=4`, 3 zeros, 12 entries `4`, `Φ_4 = 7/4`) | Theorem 2.1(3) | Boundary sharpness examples accompanying `T1a`–`T1c`. |
| **`T3e`** | `WeylMagic.Solution.prove_t3e` | Exact strict integer chain `32/17 < Φ_4(v44) < 31/16 < 21505201/10^7` (0 axioms) | Theorem 4.1(4) hierarchy | Standalone arithmetic comparison of hardcoded constants (already subsumed for `v44 < 31/16` by Comparator target `prove_t3d`). |
| **`T4a`–`T4c`** | `WeylMagic.Solution.prove_t4a`–`prove_t4c` | Algebraic Parseval & `n=1,2,3` identities (`T4a`), `n=4` cubic bracket & convexity (`T4b`), `n=5` SOS floor `≥ 3` on `twoStabPhi4Num 16` + `ℤ[i]^{32}` witness `n5RuptureVec` (`T4c`) | Theorem 5.1(1)–(3) | Linking the stipulated integer polynomials `twoStabParsevalNum` / `twoStabPhi4Num` / `n4Phi4Scaled2` to the Pauli moments of physical two-stabilizer states `|Ψ_n(θ)⟩` is a separate paper derivation. |
| **`T4d`** | `WeylMagic.Solution.prove_t4d` | General finite-sum discrete Cauchy–Schwarz inequality `(S * D_minus_1)^2 ≤ N * ∑ w_i^2` plus arithmetic inequalities for `(9, 3)`, `(918, 31)`, `(3402, 63)` | Theorem 5.2 | Lean does not define `k`-uniform/AME states or count vanishing low-weight Pauli strata inside `stmt_t4d`; that count is a separate paper argument. |
| **`T5a`** | `WeylMagic.Solution.prove_t5a` | Single-coordinate `𝔽₃` carry congruence mod 9 (`x < 3, a < 3`) plus cubic/trilinear integer polynomial expansion identities | Theorem 6.1(1) | Lifting these single-coordinate and expansion identities to general divided-power char-3 extensions over `𝔽_{3^n}` is a separate paper argument. |
| **`T5d`** | `WeylMagic.Solution.prove_t5d` | Cleared-denominator integer polynomial identity `D * (N * q^2 - (s^2 * σ^2 + (q^2 + s*c)^2)) = (D - 1) * q^4` under `D * s^2 = q^2`, `c^2 + σ^2 = q^2` | Theorem 6.1(3) | Lean does not define `|Ψ_n(θ)⟩` or differentiate the Fubini–Study metric tensor inside `stmt_t5d`; that identification is a separate paper derivation. |
| **`ALL`** | `WeylMagic.Solution.prove_all_weyl_magic_theorems` | Conjunction of `stmt_t1a` through `stmt_t5d` | Full-library convenience conjunction | References the excluded supporting lemmas above, so kept in `WeylMagic.Solution` outside Comparator. |

## 2. Structural Assurance Audit (15 Extra Declarations — 39 Audited Declarations Total)

In addition to the 12 Palomar Comparator targets and 12 supporting `WeylMagic.Solution` theorems, `lean/VerifyAxioms.lean` audits **15 structural assurance declarations** (**39 audited declarations total**, all strictly within `[propext, Classical.choice, Quot.sound]`):

1. **Underlying arbitrary-bent Pillar 2 theorem (`BentHyperplaneRupture.lean`, also exposed as Comparator target `WeylMagic.Palomar.prove_t2f`):**
   - `WeylMagic.n4_z4_bent_hyperplane_rupture_arbitrary_bent`
2. **Six constructive non-vacuity witnesses (`NonVacuity.lean`):**
   - `nonvacuity_pillar1_odd_obstruction` (`n = 1` + odd `n = 3, 5` hypotheses inhabited)
   - `nonvacuity_pillar1_n2_mub_spectrum` (nontrivial `n = 2` proof of `IsScaledPauliMUBSpectrum 2 n2MubSign` from `(1,1,1,i)` with `pauliIdempRHS = 4 ≠ 0`)
   - `nonvacuity_pillar2_symplectic_and_bent` (`zSubgroup2`, `(4,0)`, `quad4Eval 33` bent + weight-3 mask)
   - `nonvacuity_pillar3_dual_witnesses` (simultaneous WH-MUB & Super-MUB in `W(4)⊗W(2)` and `W(4)⊗W(4)`)
   - `nonvacuity_pillar4_tower_and_ame` (Parseval uniform weight vector + `n = 4` interval point + `n = 5` witness)
   - `nonvacuity_pillar5_gauss_and_qgt` (`D = 3` quadratic Gauss sum + `(4,5,6,8,10)` QGT witness)
3. **Eight adversarial boundary refutations (`AdversarialTests.lean`):**
   - `refute_two_adic_obstruction_at_n1_and_n2`
   - `refute_rothaus_at_m1`
   - `refute_fermat_axis_locking_for_odd_pow2`
   - `refute_w42_super_mub_at_alpha4`
   - `refute_w44_super_mub_at_alpha4`
   - `refute_two_stab_optimal_at_n5`
   - `refute_n4_tower_reaches_mub`
   - `refute_reducible_char3_poly`
