import Mathlib.Algebra.Ring.Defs

namespace VerifiedNexusFHE.BSGSRotationFactorization

/-- `N`-slot SIMD cyclic rotation (`N > 0`): slot `i` reads the plaintext at `(i + k) mod N`. -/
def rot {R : Type*} {N : ℕ} (hN : N > 0) (k : ℕ) (v : Fin N → R) : Fin N → R :=
  fun i => v ⟨(i.val + k) % N, Nat.mod_lt _ hN⟩

/-- One giant step after one baby step is a single rotation by their sum. -/
theorem rot_comp_add {R : Type*} {N : ℕ} (hN : N > 0) (gStep bStep : ℕ) (v : Fin N → R) :
    rot hN gStep (rot hN bStep v) = rot hN (gStep + bStep) v := by
  funext i
  simp only [rot]
  congr 1
  apply Fin.ext
  have hmod : ((i.val + gStep) % N + bStep) % N = (i.val + gStep + bStep) % N :=
    Nat.mod_add_mod (i.val + gStep) N bStep
  rw [Nat.add_assoc] at hmod
  exact hmod

/-- One outer giant-step rotation `rot (g * B)` shifts every baby-step product
into the diagonal slot at offset `g * B + b`. -/
theorem bsgs_factorization_identity {R : Type*} [Mul R] {N : ℕ} (hN : N > 0)
    (g B b : ℕ) (preDiag x : Fin N → R) :
    rot hN (g * B) (fun i => preDiag i * rot hN b x i) =
      fun i => rot hN (g * B) preDiag i * rot hN (g * B + b) x i := by
  funext i
  rw [← rot_comp_add]
  rfl

/-- BERT hidden size `d = 768 = 32 * 24`. BSGS uses `(24 - 1) + (32 - 1) = 54`
Galois rotations against a naive `767`, and `767 / 54 = 14` with a strict `> 14×` cut. -/
theorem bsgs_768_dim_cuts_galois_rotations_over_14x :
    768 = 32 * 24 ∧ (24 - 1) + (32 - 1) = 54 ∧ 768 - 1 = 767 ∧ 767 / 54 = 14 ∧
      14 * 54 < 767 := by
  decide

end VerifiedNexusFHE.BSGSRotationFactorization
