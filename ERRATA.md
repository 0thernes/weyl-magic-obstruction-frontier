<!-- SPDX-License-Identifier: CC-BY-4.0 -->
# ERRATA.md

This file tracks all post-release corrections, errata, and mathematical or numerical clarifications for `weyl-magic-obstruction-frontier` (`0TH-2026-022`).

## Active Errata (`v1.1.2`)

None as of release `v1.1.2` (Palomar editorial & attribution revision 2026-12-07).

## Resolved Editorial & Attribution Corrections (`v1.1.2`, 2026-12-07)

Following Palomar editorial review (`bjdoz3ybjz6y`, zero Lean or mathematical errors), five documentation, scope, and citation clarifications were applied across `formalization.yaml`, `lean/formalization.yaml`, `README.md`, `paper/main.tex`, `CLAIMS.md`, `LIMITATIONS.md`, `docs/statement-fidelity.md`, `docs/faq.md`, and `.zenodo.json`:
1. Credited `T2b` (classical modulo-4 descent sum-of-two-squares fact for powers of two) and `T5b` (conditional zero-frequency autocorrelation identity in $\mathbb{Z}[\zeta_9]$) as supporting facts rather than original mathematical discoveries, identifying their use in the Pillar 2 phase-locking obstruction and Pillar 5 flatness arguments.
2. Credited Alltop (1980, `DOI:10.1109/TIT.1980.1056185`) for the prime-field cubic over $\mathbb{F}_5$ and cited Klappenecker & Rötteler (2004, *Constructions of Mutually Unbiased Bases*, `arXiv:quant-ph/0309120`) for the prime-power trace extension over $\mathbb{F}_{25}$, explicitly distinguishing this formalization's contribution as specifying and machine-checking the explicit $\mathbb{Z}[\zeta_5]$ cyclotomic spectrum certificates.
3. Explicitly stated `T2a`'s coefficient-function and subgroup character-sum hypotheses in the registry abstract, scope description, README, and paper (noting the trivial subgroup fails coisotropy for $n \ge 1$ without them).
4. Described `T5b` as a conditional flatness criterion taking reindexing, zero-shift sum $D$, and nonzero-shift cancellation as hypotheses, explicitly identifying where those hypotheses are established (`NonVacuity.lean` at $D=3$; paper Sec. 6 for general char-3 divided-power shift families; direct radix-3 FFT without `T5b` in `T5c`).
5. Scoped the README and manuscript $\alpha = 4$ L-BFGS re-optimization remarks strictly to the reported discrete candidate comparisons against the WH-MUB benchmark (not claiming continuity of global maximizers across an interval in $\alpha$).

## Resolved Documentation & Tooling Corrections (`v1.0.2` → `v1.1.0`)

A hostile 3-cycle red-team hardening audit conducted on 2026-11-27 (`docs/reviews/2026-11-27-hostile-red-team-v1.1.0-audit.md`) caught and fixed non-mathematical documentation/tooling defects in `v1.0.2` (zero mathematical proofs in `lean/` were erroneous):
1. Fixed $\Phi_{2\alpha}$ / $\ln$ formula typo in `docs/glossary.md` (`D^{-1}` and `\log_2` replaced with exact paper Eq. (1)).
2. Fixed mis-indexed Lean target labels (`T1b`/`T1c`/`T1d`, `T3e`, `T5b`/`T5c`) in `CLAIMS.md`, `LIMITATIONS.md`, `docs/faq.md`, and `ROADMAP.md` to match `lean/Challenge.lean` 1-to-1.
3. Fixed wrong `SplitMix64/Xoshiro256++` attribution across docs to the true verbatim `tsotchke/quantum_rng` (`splitmix64` + `hadamard_mix`, MIT) attribution, and removed stale `ks31` copy-paste text from `third_party/{qgtl,moonlab}/PROVENANCE.md`.
4. Clarified `eshkol/magic_qgt_ad.esk` as an unexecuted source-level companion AD specification (not compiled in CI), removed unarchived `"2,000+"` / `"278"` numerical restart counts, upgraded `scripts/mutation_check.py` to true 9-mutant source mutation testing, upgraded `scripts/check_citations.py` to live title+author+retraction checking, brought `repo.yaml` into strict Draft 2020-12 schema compliance (honestly setting `B44: partial`), and added two new Lean 4.35.0 kernel-checked theorems (`n4_z4_bent_hyperplane_rupture_arbitrary_bent` and nontrivial $n=2$ `nonvacuity_pillar1_n2_mub_spectrum`).

## Pre-Release Defects Caught & Resolved Before `v1.0.0`

All defects discovered during formalization and the three-cycle forensic hardening audit are permanently documented with finding classes (`bug`, `error`, `issue`, `problem`, `concern`, `dilemma`, `conflict`, `gap`, `hole`, `blindspot`) in [HARDENING_LOG.md](HARDENING_LOG.md) and [docs/reviews/2026-11-26-three-cycle-forensic-audit.md](docs/reviews/2026-11-26-three-cycle-forensic-audit.md). Notable pre-release catches include:

1. **8th-digit truncation in $t^*$ (`0.37745687` vs. exact `0.3774568011835382`):** Caught by 50-digit `Decimal` Newton–Raphson; corrected in `eshkol/magic_qgt_ad.esk` and `node/moonlab_crosscheck.cjs` prior to `v1.0.0` freeze.
2. **Factor-of-2 & constant-term algebra errors in early drafts of `TwoStabilizerTower.lean`:** Caught immediately by the Lean 4.35.0 kernel; corrected and proved identically.
3. **Reducible cubic $t^3 - 2t - 1$ over $\mathbb{F}_3$:** Caught on $W(3)^{\otimes 3}$; replaced by irreducible $t^3 + 2t + 1 = 0$ and preserved permanently as Adversarial Refutation #8 (`refute_reducible_char3_poly`).

## Reporting an Erratum

If you find a mathematical, formalization, citation, or code error, please open a GitHub issue using the repository issue forms or email `0_0@0thernes.art`.
