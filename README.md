# Verified Nexus Non-Interactive FHE Transformer Inference Packing & QuickMax in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-nexusfhe/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-nexusfhe/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *Nexus: Sicurezza and Non-Interactive Secure Transformer Inference via Consolidated FHE Packing* (`Nexus: Non-Interactive Secure Transformer Inference` / FHE Transformer Engine) by Jiawen Zhang, Xinpeng Yang, Lipeng He, Kejia Chen, Wen-jie Lu, Yinghao Wang, Xiaoyang Hou, Jian Liu, Kui Ren, and Xiaohu Yang (Network and Distributed System Security Symposium — NDSS 2025 / *IACR Cryptology ePrint Archive* 2024/1361), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **Nexus** (13 machine-checked declarations across 4 modules, kernel trust level 0):

- **Exact Baby-Step / Giant-Step (`BSGS`) Automorphism Factorization (`BSGSRotationFactorization.lean`)**: Proves cyclic shift distributive homomorphism `rot (g * B + b) (u * v) = rot (g * B) (rot b u * rot b v)` and `54` vs `767` (`14.2×` fewer!) rotations at `d = 768`.
- **`k×` Consolidated Slot-Folding Bootstrapping Theorem (`ConsolidatedSlotBootstrapping.lean`)**: Proves packing `k` disjointly-supported sparse slot vectors into `1` vector, applying an arbitrary slot-wise operator `boot`, and masking back recovers every individual `boot(v_i)` identically at `1` `Bootstrap` call instead of `k`!
- **Zero-Interaction Bandwidth Collapse vs Hybrid MPC+HE (`ZeroRoundNonInteractivePipeline.lean`)**: Verifies `1` upload + `1` download (`2` messages, `0` intermediate rounds) vs `12` layers × `4` non-linear sync rounds = `48+` interactive rounds (`gigabytes of OT`).
- **`12×` Unconsolidated Sparse-Head Bootstrapping Waste & Unshifted Softmax Domain Escape Counterexamples (`NexusFHESoundnessExtractor.lean`)**: Machine-checks `12` vs `1` bootstrap calls (`12 * 2048 ≤ 32768` slots!) and `x - max_j x_j ≤ 0` non-positive domain confinement.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| Nexus's core linear-algebraic FHE speedup (`evaluating `d`-diagonal matrix-vector / ciphertext-ciphertext Transformer projections in **`O(√d)` Galois key-switching rotations instead of `O(d)`**!`!): factoring every rotation index `r = g · B + b` (`0 ≤ g < G, 0 ≤ b < B`, `G · B = d`) so **`rot_{g B + b}(diag ⊙ x) = rot_{g B}(rot_{-g B}(diag) ⊙ rot_b(x))`** — computing only `B - 1` inner baby-step rotations of `x` and `G - 1` outer giant-step rotations (`e.g. for `d = 768 = 32 × 24`, `31 + 23 = 54` rotations instead of `767` — **`14.2×` fewer RNS key-switches**!`)! | `rot_comp_add`, `bsgs_factorization_identity`, `bsgs_768_dim_cuts_galois_rotations_over_14x` | [`BSGSRotationFactorization.lean`](VerifiedNexusFHE/BSGSRotationFactorization.lean) |
| Nexus's FHE bootstrapping breakthrough (`solving why `CKKS` bootstrapping dominated `> 70%` of FHE Transformer runtime!): when intermediate attention/activation ciphertexts occupy only `N / k` active slots each (`e.g. `16` ciphertexts each `1/16`-full`), **masking, shifting, and adding `k` sparse ciphertexts into `1` single densely-packed `N`-slot ciphertext BEFORE calling `Bootstrap`, then unpacking afterward** cuts the number of ultra-expensive CKKS `Bootstrap` executions by **`k×` (`16` bootstraps → `1` bootstrap!)**! | `unpack_packHeads_recovers_head`, `consolidated_single_bootstrap_recovers_all_k_heads_identically`, `additive_disjoint_mask_folding_has_zero_cross_head_interference` | [`ConsolidatedSlotBootstrapping.lean`](VerifiedNexusFHE/ConsolidatedSlotBootstrapping.lean) |
| Quantifying Nexus's `0`-round non-interactive client bandwidth advantage over MPC+HE hybrid Transformers (`Iron`, `BOLT`, `BumbleBee`, where the client must stay online with gigabytes of OT traffic to evaluate `Softmax`, `GELU`, and `LayerNorm`!): client uploads encrypted prompt tokens once (`~MBs`), disconnects completely (`0` online client CPU, `0` intermediate rounds!), and receives encrypted output logits! | `nexus_eliminates_all_48_interactive_mpc_rounds_across_12_layer_bert`, `nexus_uses_zero_intermediate_rounds_and_two_one_way_messages`, `quickmax_shift_preserves_comparison`, `quickmax_shift_preserves_difference` | [`ZeroRoundNonInteractivePipeline.lean`](VerifiedNexusFHE/ZeroRoundNonInteractivePipeline.lean) |
| TWO ePrint 2024/1361 / NDSS'25 counterexamples: (1) **Unconsolidated Per-Head Sparse CKKS Bootstrapping Waste (`Calling `Bootstrap` Separately on `12` BERT Attention Heads Each Using `2048` of `32768` Slots Wastes `14/16 = 87.5%+` of Bootstrapping Throughput and Executes `12` Bootstraps Instead of `1` Consolidated Bootstrap — `12×` Slower!`)**, and (2) **Naive `e^x` Unshifted Polynomial Softmax Overflow (`Without Subtracting Row Maximum `x_i - max_j x_j ≤ 0`, `e^{20} > 4.8 × 10^8` Escapes Low-Degree Polynomial Approximation Interval `[-R, 0]` and Explodes CKKS Scale!`)**. | `unconsolidated_per_head_bootstrapping_runs_12x_more_bootstraps_at_87_percent_empty_slots`, `subtracting_quickmax_confines_all_exponents_to_nonpositive_half_line`, `per_head_bootstrap_leaves_30720_of_32768_slots_empty` | [`NexusFHESoundnessExtractor.lean`](VerifiedNexusFHE/NexusFHESoundnessExtractor.lean) |

Total machine-checked declarations audited: **13** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **How Consolidated Slot Folding Cuts CKKS Bootstrapping Cost by `12×` With *Zero* Mathematical Approximation! ([`ConsolidatedSlotBootstrapping.lean`](VerifiedNexusFHE/ConsolidatedSlotBootstrapping.lean))**:
   - **Open Problem During Verification**: In CKKS, `Bootstrap(ct)` takes **the exact same ~1–5 seconds** whether `ct` has `1` active number or `16,384` active numbers in its SIMD slots! Why were prior FHE Transformers bootstrapping sparse ciphertexts?
   - **Our Solution**: Matrix compression and multi-head attention naturally leave partial results occupying `1/12` or `1/16` of the `N/2` slots! Because CKKS `Bootstrap` acts **slot-by-slot independently** (`boot(x)_s ≈ x_s`), folding `12` disjoint `2048`-slot heads into `1` `24,576`-slot (`≤ 32,768`) ciphertext via cheap `rot` + `add` lets **`1` single `Bootstrap` refresh all `12` attention heads simultaneously**!
2. **Why `QuickMax` Subtracting `max_j x_j` Is Mandatory Before Polynomial Softmax in FHE ([`NexusFHESoundnessExtractor.lean`](VerifiedNexusFHE/NexusFHESoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Why can't FHE evaluate a Taylor/Chebyshev polynomial `P(x) ≈ e^x` directly on attention logits `x_j ∈ [-20, +20]`?
   - **Our Solution**: On `[0, +20]`, `e^x` grows to `4.85 × 10^8` (requiring huge degree + overflowing CKKS fixed-point range), whereas subtracting `m = max_j x_j` maps **every logit into `(-∞, 0]` where `e^{x_j - m} ∈ (0, 1]` is bounded by `1`** (`and leaves `Softmax` invariant because `e^{-m}` cancels in numerator and denominator!`)!

## Scope

This repository mechanizes Nexus's `O(√d)` BSGS Galois rotation factorization, `k → 1` consolidated slot-folding CKKS bootstrapping equivalence, non-interactive `0`-intermediate-round pipeline bound, and unconsolidated sparse bootstrapping / unshifted Softmax overflow counterexamples.

## Axiom Audit

[`VerifiedNexusFHE/Audit/Axioms.lean`](VerifiedNexusFHE/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedNexusFHE/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_nexusfhe,
  author       = {Xu, Hao},
  title        = {{Verified Nexus}: A {Lean~4} Formalization of SIMD Ciphertext-Ciphertext Matrix-Multiplication (`Compressing RNS Key-Switching Automorphisms From `O(m · n)` Naive Inner Products Down to Sublinear Compressed Baby-Step/Giant-Step Rotations Without Client Interaction!`), Non-Interactive `QuickMax` / Polynomial Softmax & LayerNorm Inversion Avoiding MPC Round-Trips (`0` Client-Server Communication Rounds Across Entire Transformer Block vs `O(L · s)` MB in Iron/BumbleBee MPC-HE Hybrids!), Consolidated Slot Folding Before CKKS Bootstrapping (`Packing Multiple Sparse Attention Heads Into `1` Full Ciphertext to Cut Bootstrapping Calls by `8×–16×`!`), and Unfolded Sparse-Slot Per-Head Bootstrapping Waste Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-nexusfhe}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *Nexus: Sicurezza and Non-Interactive Secure Transformer Inference via Consolidated FHE Packing* (`Nexus: Non-Interactive Secure Transformer Inference` / FHE Transformer Engine) by Jiawen Zhang, Xinpeng Yang, Lipeng He, Kejia Chen, Wen-jie Lu, Yinghao Wang, Xiaoyang Hou, Jian Liu, Kui Ren, and Xiaohu Yang (Network and Distributed System Security Symposium — NDSS 2025 / *IACR Cryptology ePrint Archive* 2024/1361). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
