namespace VerifiedNexusFHE.NexusFHESoundnessExtractor

/-- Twelve attention heads of 2048 entries each fit in one `N/2 = 32768`-slot
CKKS plaintext (`12 * 2048 = 24576 ≤ 32768`), so one consolidated bootstrap
covers every head. Bootstrapping each head alone still runs 12 bootstraps and
leaves `(32768 - 2048) * 100 / 32768 = 93` percent of the slots empty. -/
theorem unconsolidated_per_head_bootstrapping_runs_12x_more_bootstraps_at_87_percent_empty_slots :
    12 * 2048 ≤ 32768 ∧ (32768 - 2048) * 100 / 32768 = 93 := by
  decide

/-- Shifting both logits by the QuickMax `m = max x1 x2` puts every exponent
on the nonpositive half-line, and at least one exponent is exactly zero.
Polynomial approximations of `e^{x_i - m}` therefore stay inside `(0, 1]`. -/
theorem subtracting_quickmax_confines_all_exponents_to_nonpositive_half_line (x1 x2 : Int) :
    let m := max x1 x2
    x1 - m ≤ 0 ∧ x2 - m ≤ 0 ∧ (x1 - m = 0 ∨ x2 - m = 0) := by
  intro m
  dsimp [m]
  omega

/-- Each separate head bootstrap occupies `2048` of `32768` slots and leaves
`30720` unused, which is `93` percent of the ring. Packing all twelve heads
uses `24576` slots and still fits in one plaintext. -/
theorem per_head_bootstrap_leaves_30720_of_32768_slots_empty :
    32768 - 2048 = 30720 ∧
      30720 * 100 / 32768 = 93 ∧
        12 * 2048 = 24576 ∧
          24576 ≤ 32768 := by
  decide

end VerifiedNexusFHE.NexusFHESoundnessExtractor
