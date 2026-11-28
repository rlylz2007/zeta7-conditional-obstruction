/-
ζ(7)-R2 / WP-F — Lean 4 + Mathlib machine verification of the T18 "DEFICIT" identity
and of the local p-adic valuation lemma for 7-good leading digits.

References (read-only inputs):
  * `notes/T18_lemmaB.md` §1 (the DEFICIT identity and the "bad j" structure),
  * `notes/R9b_theorem.md` (condition-theorem framing; DEFICIT feeds Lemma B),
  * `notes/R9b_padic.md` (background: the same `v_p` bookkeeping for content `L, g`),
  * `zeta7-r2/CONTEXT.md` §3 (T18 as the current key structure).

Mathematical statement.  Fix a prime `p`, a layer index `E ≥ 0` and `p`-integral
rationals `U_e` (`v_p(U_e) ≥ 0`).  Put

    H_s(E) = Σ_{e=0}^{E} p^{-s e} U_e ,      B_s(E) = Σ_{e=0}^{E} p^{s e} U_{E-e} .

Then `B_s = p^{s E} · H_s` (so `H_s = p^{-s E} B_s`), and writing
`m_s := v_p(B_s) ≥ 0` one has

    v_p(H_s) = m_s - s E ,                                       (thm padicValRat_H_eq)
    DEFICIT := 2E - (v_p(H_5) - v_p(H_7)) = m_7 - m_5 .          (thm deficit_identity)

The local (T18 §1, marked [严格] there) consequences machine-checked below are:

    (good digit)  v_p(U_E) = 0  ⇒  m_7 = 0  ⇒  DEFICIT ≤ 0 ,
    (bad  digit)  v_p(U_E) = t < 7  ⇒  m_7 = t  ⇒  DEFICIT ≤ t - m_5 ≤ t .

Everything is proved unconditionally from the stated hypotheses; nothing is
`axiom`-declared and there is no `sorry`.  Audit with the `#print axioms` lines
at the end of the file.

Toolchain: Lean 4.34.0-rc2 + prebuilt Mathlib oleans, inside the cached project
`D:\lean\work\odd-zeta-seven-lean-main`.  See `notes/lean-cert.md` for the exact
reproduction command.
-/

import Mathlib.NumberTheory.Padics.PadicVal.Basic
import Mathlib.Tactic

open scoped BigOperators
open Finset

namespace Zeta7Deficit

/-! ## The two sums of T18 §1 -/

/-- `H p s E U = Σ_{e=0}^{E} p^{-s e} U e` — the `p`-adically *unnormalised* sum
`H_j^(s)` of T18, with `p^{-s e}` written as `((p:ℚ)^(s*e))⁻¹`. -/
def H (p : ℕ) (s E : ℕ) (U : ℕ → ℚ) : ℚ :=
  ∑ e ∈ range (E + 1), ((p : ℚ) ^ (s * e))⁻¹ * U e

/-- `B p s E U = Σ_{e=0}^{E} p^{s e} U (E - e)` — the `p`-integral "digit sum"
`B_s` of T18; it satisfies `B_s = p^{sE} · H_s`. -/
def B (p : ℕ) (s E : ℕ) (U : ℕ → ℚ) : ℚ :=
  ∑ e ∈ range (E + 1), (p : ℚ) ^ (s * e) * U (E - e)

section Prime

variable {p : ℕ} [hp : Fact p.Prime]

lemma p_cast_ne_zero : (p : ℚ) ≠ 0 := by
  have hp0 : p ≠ 0 := hp.out.pos.ne'
  exact_mod_cast hp0

/-! ## The bridge `B_s = p^{sE} · H_s` -/

omit hp in
/-- Reindex `B` by the reflection `e ↦ E - e`. -/
lemma B_eq_sum_reflect (s E : ℕ) (U : ℕ → ℚ) :
    B p s E U = ∑ e ∈ range (E + 1), (p : ℚ) ^ (s * (E - e)) * U e := by
  rw [B]
  have h := Finset.sum_range_reflect (fun i : ℕ => (p : ℚ) ^ (s * i) * U (E - i)) (E + 1)
  simp only [Nat.add_sub_cancel] at h
  rw [← h]
  refine Finset.sum_congr rfl (fun e he => ?_)
  rw [Nat.sub_sub_self (Nat.lt_succ_iff.mp (Finset.mem_range.mp he))]

/-- `p^{sE} · (p^{se})⁻¹ = p^{s(E-e)}` for `e ≤ E` (the power-combining step). -/
lemma pow_mul_inv_pow (s E e : ℕ) (he : e ≤ E) :
    (p : ℚ) ^ (s * E) * ((p : ℚ) ^ (s * e))⁻¹ = (p : ℚ) ^ (s * (E - e)) := by
  rw [← pow_sub₀ (p : ℚ) p_cast_ne_zero (Nat.mul_le_mul_left s he)]
  congr 1
  rw [Nat.mul_sub_left_distrib]

/-- **Bridge identity**: `B_s = p^{sE} · H_s`. -/
lemma B_eq_pow_mul_H (s E : ℕ) (U : ℕ → ℚ) :
    B p s E U = (p : ℚ) ^ (s * E) * H p s E U := by
  rw [B_eq_sum_reflect, H, Finset.mul_sum]
  refine Finset.sum_congr rfl (fun e he => ?_)
  rw [← mul_assoc,
    pow_mul_inv_pow s E e (Nat.lt_succ_iff.mp (Finset.mem_range.mp he))]

/-- `v_p(p^k) = k`. -/
lemma padicValRat_pow_self (k : ℕ) : padicValRat p ((p : ℚ) ^ k) = (k : ℤ) := by
  rw [padicValRat.pow, padicValRat.self hp.out.one_lt, mul_one]

/-- **Valuation of the unnormalised sum**: `v_p(H_s) = v_p(B_s) - s·E`. -/
theorem padicValRat_H_eq (s E : ℕ) (U : ℕ → ℚ) (hB : B p s E U ≠ 0) :
    padicValRat p (H p s E U) = padicValRat p (B p s E U) - ((s * E : ℕ) : ℤ) := by
  have hH : H p s E U ≠ 0 := by
    intro h
    exact hB (by rw [B_eq_pow_mul_H, h, mul_zero])
  have hmul : padicValRat p (B p s E U)
      = padicValRat p ((p : ℚ) ^ (s * E)) + padicValRat p (H p s E U) := by
    rw [B_eq_pow_mul_H]
    exact padicValRat.mul (q := (p : ℚ) ^ (s * E)) (r := H p s E U)
      (pow_ne_zero (s * E) p_cast_ne_zero) hH
  rw [padicValRat_pow_self] at hmul
  omega

/-! ## The DEFICIT identity -/

/-- Pure arithmetic core of the T18 computation:
if `v_p(H_s) = m_s - s·E` for `s = 5` and `s = 7`, then
`2E - (v_p(H_5) - v_p(H_7)) = m_7 - m_5`. -/
theorem deficit_identity_arith (E : ℕ) (vH5 vH7 m5 m7 : ℤ)
    (h5 : vH5 = m5 - 5 * (E : ℤ)) (h7 : vH7 = m7 - 7 * (E : ℤ)) :
    2 * (E : ℤ) - (vH5 - vH7) = m7 - m5 := by
  omega

/-- **The T18 DEFICIT identity** (machine-checked): for a prime `p`, a layer index
`E` and any `U : ℕ → ℚ` with `B_5(E) ≠ 0` and `B_7(E) ≠ 0`,

  `DEFICIT := 2E - (v_p(H_5(E)) - v_p(H_7(E))) = v_p(B_7(E)) - v_p(B_5(E))`.

No p-integrality of `U` is needed for this identity; it is used only in the
good-leading-digit lemma below. -/
theorem deficit_identity (E : ℕ) (U : ℕ → ℚ)
    (hB5 : B p 5 E U ≠ 0) (hB7 : B p 7 E U ≠ 0) :
    2 * (E : ℤ) - (padicValRat p (H p 5 E U) - padicValRat p (H p 7 E U))
      = padicValRat p (B p 7 E U) - padicValRat p (B p 5 E U) := by
  have h5 := padicValRat_H_eq (p := p) 5 E U hB5
  have h7 := padicValRat_H_eq (p := p) 7 E U hB7
  have c5 : ((5 * E : ℕ) : ℤ) = 5 * (E : ℤ) := by push_cast; ring
  have c7 : ((7 * E : ℕ) : ℤ) = 7 * (E : ℤ) := by push_cast; ring
  rw [c5] at h5
  rw [c7] at h7
  omega

/-! ## The digit recursion `B_s(E+1) = U_{E+1} + p^s · B_s(E)` -/

omit hp in
/-- **Digit recursion**: `B_s(E+1) = U_{E+1} + p^s · B_s(E)`.  This is the exact
sense in which `m_7` is decided by the leading digit `U_E` when `v_p(U_E) < 7`. -/
lemma B_succ (s E : ℕ) (U : ℕ → ℚ) :
    B p s (E + 1) U = U (E + 1) + (p : ℚ) ^ s * B p s E U := by
  unfold B
  rw [Finset.sum_range_succ']
  simp only [Nat.mul_zero, pow_zero, one_mul, Nat.sub_zero]
  rw [Finset.mul_sum, add_comm]
  congr 1
  refine Finset.sum_congr rfl (fun k _ => ?_)
  have hsub : E + 1 - (k + 1) = E - k := by omega
  rw [hsub, Nat.mul_succ, pow_add]
  ring

/-! ## p-integrality of `B_s` -/

/-- If all `U_e` (`e ≤ E`) are `p`-integral (`v_p ≥ 0`), then so is `B_s(E)`:
`0 ≤ m_s`. -/
lemma B_nonneg (s E : ℕ) (U : ℕ → ℚ) (hU : ∀ e ≤ E, 0 ≤ padicValRat p (U e)) :
    0 ≤ padicValRat p (B p s E U) := by
  induction E with
  | zero =>
      have h : B p s 0 U = U 0 := by simp [B]
      rw [h]
      exact hU 0 (Nat.le_refl 0)
  | succ E ih =>
      have hU' : ∀ e ≤ E, 0 ≤ padicValRat p (U e) :=
        fun e he => hU e (le_trans he (Nat.le_succ E))
      have ih' := ih hU'
      rcases eq_or_ne (B p s (E + 1) U) 0 with hzero | hne
      · simp [hzero]
      · rw [B_succ] at hne ⊢
        have h1 : 0 ≤ padicValRat p (U (E + 1)) := hU (E + 1) (Nat.le_refl _)
        have h2 : 0 ≤ padicValRat p ((p : ℚ) ^ s * B p s E U) := by
          rcases eq_or_ne (B p s E U) 0 with hB0 | hBne
          · rw [hB0, mul_zero]
            simp
          · rw [padicValRat.mul (q := (p : ℚ) ^ s) (r := B p s E U)
              (pow_ne_zero s p_cast_ne_zero) hBne, padicValRat_pow_self]
            omega
        exact le_trans (le_min h1 h2)
          (padicValRat.min_le_padicValRat_add (q := U (E + 1))
            (r := (p : ℚ) ^ s * B p s E U) hne)

/-! ## Good / bad leading digit lemmas -/

/-- **Good leading digit** (T18 §1, the [严格] step): if the leading digit is
`7`-good at level `s` (`v_p(U_{E+1}) = 0 < s ≤ v_p(p^s · B_s(E))`), then the
whole digit sum has the same valuation: `m_s = 0`. -/
theorem B_valuation_eq_zero_of_good_leading (s E : ℕ) (hs : 1 ≤ s) (U : ℕ → ℚ)
    (hU : ∀ e ≤ E + 1, 0 ≤ padicValRat p (U e))
    (hhead : padicValRat p (U (E + 1)) = 0) (hheadne : U (E + 1) ≠ 0) :
    padicValRat p (B p s (E + 1) U) = 0 := by
  have hBnonneg : 0 ≤ padicValRat p (B p s E U) :=
    B_nonneg s E U (fun e he => hU e (le_trans he (Nat.le_succ E)))
  rcases eq_or_ne (B p s E U) 0 with hB0 | hBne
  · rw [B_succ, hB0, mul_zero, add_zero]
    exact hhead
  · rw [B_succ]
    have hsZ : (0 : ℤ) < (s : ℤ) := by exact_mod_cast hs
    have hpowne : (p : ℚ) ^ s * B p s E U ≠ 0 :=
      mul_ne_zero (pow_ne_zero s p_cast_ne_zero) hBne
    have hval : padicValRat p ((p : ℚ) ^ s * B p s E U)
        = (s : ℤ) + padicValRat p (B p s E U) := by
      rw [padicValRat.mul (q := (p : ℚ) ^ s) (r := B p s E U)
        (pow_ne_zero s p_cast_ne_zero) hBne, padicValRat_pow_self]
    have hlt : padicValRat p (U (E + 1)) < padicValRat p ((p : ℚ) ^ s * B p s E U) := by
      rw [hval, hhead]
      omega
    have hqr : U (E + 1) + (p : ℚ) ^ s * B p s E U ≠ 0 := by
      intro h
      have hr : (p : ℚ) ^ s * B p s E U = -U (E + 1) := by linear_combination h
      rw [hr] at hlt
      simp only [padicValRat.neg] at hlt
      exact absurd hlt (lt_irrefl _)
    rw [padicValRat.add_eq_of_lt (q := U (E + 1))
      (r := (p : ℚ) ^ s * B p s E U) hqr hheadne hpowne hlt]
    exact hhead

/-- **Bad leading digit with `t < s`** (T18 §1, [严格] under `t < 7`): if
`v_p(U_{E+1}) = t < s`, then the leading term dominates the tail
(`v_p(p^s B_s(E)) ≥ s > t`) and therefore `m_s = t`. -/
theorem B_valuation_eq_of_bad_leading (s E t : ℕ) (U : ℕ → ℚ) (ht : t < s)
    (hU : ∀ e ≤ E + 1, 0 ≤ padicValRat p (U e))
    (hhead : padicValRat p (U (E + 1)) = (t : ℤ)) (hheadne : U (E + 1) ≠ 0) :
    padicValRat p (B p s (E + 1) U) = (t : ℤ) := by
  rcases eq_or_ne (B p s E U) 0 with hB0 | hBne
  · rw [B_succ, hB0, mul_zero, add_zero]
    exact hhead
  · rw [B_succ]
    have htZ : (t : ℤ) < (s : ℤ) := by exact_mod_cast ht
    have hBnonneg : 0 ≤ padicValRat p (B p s E U) :=
      B_nonneg s E U (fun e he => hU e (le_trans he (Nat.le_succ E)))
    have hpowne : (p : ℚ) ^ s * B p s E U ≠ 0 :=
      mul_ne_zero (pow_ne_zero s p_cast_ne_zero) hBne
    have hval : padicValRat p ((p : ℚ) ^ s * B p s E U)
        = (s : ℤ) + padicValRat p (B p s E U) := by
      rw [padicValRat.mul (q := (p : ℚ) ^ s) (r := B p s E U)
        (pow_ne_zero s p_cast_ne_zero) hBne, padicValRat_pow_self]
    have hlt : padicValRat p (U (E + 1)) < padicValRat p ((p : ℚ) ^ s * B p s E U) := by
      rw [hval, hhead]
      omega
    have hqr : U (E + 1) + (p : ℚ) ^ s * B p s E U ≠ 0 := by
      intro h
      have hr : (p : ℚ) ^ s * B p s E U = -U (E + 1) := by linear_combination h
      rw [hr] at hlt
      simp only [padicValRat.neg] at hlt
      exact absurd hlt (lt_irrefl _)
    rw [padicValRat.add_eq_of_lt (q := U (E + 1))
      (r := (p : ℚ) ^ s * B p s E U) hqr hheadne hpowne hlt]
    exact hhead

/-! ## The DEFICIT consequences: loss is confined to 7-bad leading digits -/

/-- **Good leading digit ⇒ no loss**: if the leading digit is `7`-good, then
`DEFICIT ≤ 0` (for any `m_5 ≥ 0`).  This is the machine-checked form of
"损失只能发生在首位数 7-坏处" (T18 §1, [严格]). -/
theorem deficit_nonpos_of_good_leading (E : ℕ) (U : ℕ → ℚ)
    (hU : ∀ e ≤ E + 1, 0 ≤ padicValRat p (U e))
    (hhead : padicValRat p (U (E + 1)) = 0) (hheadne : U (E + 1) ≠ 0)
    (hB5 : B p 5 (E + 1) U ≠ 0) (hB7 : B p 7 (E + 1) U ≠ 0) :
    2 * ((E + 1 : ℕ) : ℤ)
      - (padicValRat p (H p 5 (E + 1) U) - padicValRat p (H p 7 (E + 1) U)) ≤ 0 := by
  rw [deficit_identity (E := E + 1) U hB5 hB7]
  have h7 : padicValRat p (B p 7 (E + 1) U) = 0 :=
    B_valuation_eq_zero_of_good_leading 7 E (by norm_num) U hU hhead hheadne
  have h5 : 0 ≤ padicValRat p (B p 5 (E + 1) U) := B_nonneg 5 (E + 1) U hU
  rw [h7]
  omega

/-- **Bad leading digit ⇒ loss ≤ t**: if the leading digit has
`t = v_p(U_E) < 7`, then `DEFICIT ≤ t - m_5 ≤ t`.  This is the machine-checked
form of "坏位损失上界 (条件于 t<7)" (T18 §1, [严格] under `t < 7`). -/
theorem deficit_le_of_bad_leading (E t : ℕ) (U : ℕ → ℚ) (ht : t < 7)
    (hU : ∀ e ≤ E + 1, 0 ≤ padicValRat p (U e))
    (hhead : padicValRat p (U (E + 1)) = (t : ℤ)) (hheadne : U (E + 1) ≠ 0)
    (hB5 : B p 5 (E + 1) U ≠ 0) (hB7 : B p 7 (E + 1) U ≠ 0) :
    2 * ((E + 1 : ℕ) : ℤ)
      - (padicValRat p (H p 5 (E + 1) U) - padicValRat p (H p 7 (E + 1) U)) ≤ (t : ℤ) := by
  rw [deficit_identity (E := E + 1) U hB5 hB7]
  have h7 : padicValRat p (B p 7 (E + 1) U) = (t : ℤ) :=
    B_valuation_eq_of_bad_leading 7 E t U ht hU hhead hheadne
  have h5 : 0 ≤ padicValRat p (B p 5 (E + 1) U) := B_nonneg 5 (E + 1) U hU
  rw [h7]
  omega

end Prime

/-! ## Concrete sanity checks of the definitions -/

/-- `p = 5`, `s = 7`, `E = 1`, `(U_0, U_1) = (1, 2)`: `B_7 = 5^7·1 + 2 = 78127`. -/
example : B 5 7 1 (fun e => if e = 0 then (1 : ℚ) else 2) = 78127 := by
  norm_num [B, Finset.sum_range_succ]

/-- Same data: `H_7 = 1 + 5^{-7}·2 = 78127/78125 = B_7 / 5^7`. -/
example : H 5 7 1 (fun e => if e = 0 then (1 : ℚ) else 2) = 78127 / 78125 := by
  norm_num [H, Finset.sum_range_succ]

end Zeta7Deficit

/-! ## Axiom audit -/

#print axioms Zeta7Deficit.p_cast_ne_zero
#print axioms Zeta7Deficit.B_eq_sum_reflect
#print axioms Zeta7Deficit.pow_mul_inv_pow
#print axioms Zeta7Deficit.B_eq_pow_mul_H
#print axioms Zeta7Deficit.padicValRat_pow_self
#print axioms Zeta7Deficit.padicValRat_H_eq
#print axioms Zeta7Deficit.deficit_identity_arith
#print axioms Zeta7Deficit.deficit_identity
#print axioms Zeta7Deficit.B_succ
#print axioms Zeta7Deficit.B_nonneg
#print axioms Zeta7Deficit.B_valuation_eq_zero_of_good_leading
#print axioms Zeta7Deficit.B_valuation_eq_of_bad_leading
#print axioms Zeta7Deficit.deficit_nonpos_of_good_leading
#print axioms Zeta7Deficit.deficit_le_of_bad_leading
