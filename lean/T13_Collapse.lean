/-
ζ(7)-R2 / WP-F — Lean 4 + Mathlib machine verification of the **T13 Δ₀-collapse algebraic core**
(the "Vandermonde factor exact cancellation").

References (read-only inputs):
  * `notes/T13_H2_round2.md` §4, Theorem 13.1 and Corollary 13.2 (the collapse
    `Δ₀ = ± A_s^h (K!/N!)^{s-1} det(M₀ - diag H_j^(s))`),
  * `work/R9/lean/R9_Hankel.lean` — companion prior-round certificate for the
    Hankel–Vandermonde identity `det(Vᵀ diag(a) V) = det(V)² ∏ a` (not re-imported
    here; the present file only needs Mathlib's `Matrix.det_vandermonde`),
  * `zeta7-r2/CONTEXT.md` §3.

Mathematical statement.  For nodes `x : Fin n → R` in a commutative ring `R` put

    B'_j := ∏_{i ≠ j} (x_i - x_j)     (the derivative of ∏_i (T - x_i) at `T = x_j`),

and let `P := Matrix.vandermonde x` (so `P_{m,j} = x_j^m`) be the Vandermonde matrix.
The machine-checked content of the key step of T13 Thm 13.1 is

    ∏_j B'_j = (-1)^{n(n-1)/2} · (det P)²                      (thm prod_Bp_eq)

and, over `ℚ` with pairwise distinct nodes and weights `γ_j = A / B'_j`,

    (det P)² · ∏_j γ_j = (-1)^{n(n-1)/2} · A^n                 (thm collapse_factor)

i.e. the factors `det(P)²` and `∏_j γ_j` cancel exactly, leaving the integer
`±A^n` (in T13: `±A_s^h (K!/N!)^{s-1}` times the single determinant).  We also
machine-check the additive p-adic bookkeeping of T13 Cor. 13.2
(`thm padicValRat_three_factor`).

Everything is fully proved (no `sorry`, no new axioms).  The *analytic* objects
(the moments `U_m`, the matrix `M₀`, the explicit `A_s = (s-1)!/24` and
`∏_j j^{s-1} = K!/N!`) are **not** formalised here; see `notes/lean-cert.md` §4
for that boundary.  Audit with the `#print axioms` lines at the end.

Toolchain: Lean 4.34.0-rc2 + prebuilt Mathlib oleans, cached project
`D:\lean\work\odd-zeta-seven-lean-main`.
-/

import Mathlib.LinearAlgebra.Vandermonde
import Mathlib.Order.Interval.Finset.Fin
import Mathlib.NumberTheory.Padics.PadicVal.Basic
import Mathlib.Tactic

open scoped BigOperators
open Finset

namespace Zeta7Collapse

/-! ## The derivative-of-Vandermonde product `B'_j` -/

/-- `Bp x j = ∏_{i ≠ j} (x i - x j)`: the derivative at `x j` of `∏ i, (T - x i)`,
i.e. `B'(-j²)` of T13 with `x i = i²`. -/
def Bp {R : Type*} [CommRing R] {n : ℕ} (x : Fin n → R) (j : Fin n) : R :=
  ∏ i ∈ Finset.univ.erase j, (x i - x j)

/-- The `erase` set splits into the two order intervals: `univ.erase j = Iio j ∪ Ioi j`. -/
lemma univ_erase_eq_Iio_union_Ioi {n : ℕ} (j : Fin n) :
    (Finset.univ.erase j : Finset (Fin n)) = Finset.Iio j ∪ Finset.Ioi j := by
  ext i
  simp only [Finset.mem_erase, Finset.mem_union, Finset.mem_Iio, Finset.mem_Ioi,
    Finset.mem_univ, and_true]
  constructor
  · intro h
    rcases lt_or_gt_of_ne h with h' | h'
    · exact Or.inl h'
    · exact Or.inr h'
  · rintro (h | h)
    · exact ne_of_lt h
    · exact ne_of_gt h

/-- `Iio j` and `Ioi j` are disjoint. -/
lemma disjoint_Iio_Ioi {n : ℕ} (j : Fin n) :
    Disjoint (Finset.Iio j) (Finset.Ioi j) := by
  rw [Finset.disjoint_left]
  intro i hi hi'
  exact (lt_asymm (Finset.mem_Iio.mp hi)) (Finset.mem_Ioi.mp hi')

/-- Split `B'_j` at `j`: `B'_j = (∏_{i<j}(x_i-x_j)) · (∏_{i>j}(x_i-x_j))`. -/
lemma Bp_eq_mul {R : Type*} [CommRing R] {n : ℕ} (x : Fin n → R) (j : Fin n) :
    Bp x j = (∏ i ∈ Finset.Iio j, (x i - x j)) * (∏ i ∈ Finset.Ioi j, (x i - x j)) := by
  rw [Bp, univ_erase_eq_Iio_union_Ioi j, Finset.prod_union (disjoint_Iio_Ioi j)]

/-- The number of ordered pairs `i < j` in `Fin n`:
`∑ i, #(Ioi i) = n (n-1) / 2`. -/
lemma sum_card_Ioi (n : ℕ) :
    (∑ i : Fin n, #(Finset.Ioi i)) = n * (n - 1) / 2 := by
  have h1 : (∑ i : Fin n, #(Finset.Ioi i)) = ∑ i : Fin n, (n - 1 - (i : ℕ)) := by
    refine Finset.sum_congr rfl (fun i _ => ?_)
    rw [Fin.card_Ioi]
  rw [h1]
  rw [Fin.sum_univ_eq_sum_range (fun k => n - 1 - k) n]
  rw [Finset.sum_range_reflect (fun k => k) n]
  exact Finset.sum_range_id n

/-- **Derivative–Vandermonde identity** (T13 Thm 13.1, the cancellation step),
over an arbitrary commutative ring:

  `∏_j ∏_{i ≠ j} (x i - x j) = (-1)^{n(n-1)/2} · (det (vandermonde x))²`.

The left-hand side is `∏_j B'(-j²)` in the notation of T13 with nodes `x_j = j²`;
the right-hand side is `(-1)^{h(h-1)/2} det(P)²` there. -/
theorem prod_Bp_eq {R : Type*} [CommRing R] {n : ℕ} (x : Fin n → R) :
    (∏ j : Fin n, Bp x j)
      = (-1 : R) ^ (n * (n - 1) / 2) * (Matrix.vandermonde x).det ^ 2 := by
  -- split each factor B'_j into the two order intervals
  have hstep : ∀ j : Fin n, Bp x j
      = (∏ i ∈ Finset.Iio j, (x i - x j)) * (∏ i ∈ Finset.Ioi j, (x i - x j)) :=
    Bp_eq_mul x
  simp only [hstep]
  rw [Finset.prod_mul_distrib]
  -- second factor: `∏ j ∏_{i>j} (x i - x j) = det P`
  have hdet : (∏ j : Fin n, ∏ i ∈ Finset.Ioi j, (x i - x j))
      = (Matrix.vandermonde x).det := by
    rw [Matrix.det_vandermonde]
  -- first factor: swap the two finite products, then collect the signs
  have hsign : (∏ j : Fin n, ∏ i ∈ Finset.Iio j, (x i - x j))
      = (-1 : R) ^ (∑ i : Fin n, #(Finset.Ioi i)) * (Matrix.vandermonde x).det := by
    have hcomm := Finset.prod_comm' (s := Finset.univ) (t := fun j : Fin n => Finset.Iio j)
      (t' := Finset.univ) (s' := fun i : Fin n => Finset.Ioi i)
      (f := fun (j i : Fin n) => x i - x j) (by intro a b; simp)
    rw [hcomm, Matrix.det_vandermonde]
    have hinner : ∀ i : Fin n, (∏ j ∈ Finset.Ioi i, (x i - x j))
        = (-1 : R) ^ #(Finset.Ioi i) * ∏ j ∈ Finset.Ioi i, (x j - x i) := by
      intro i
      have hfun : (fun j => x i - x j) = fun j => -(x j - x i) := by
        funext j
        ring
      rw [hfun, Finset.prod_neg]
    simp only [hinner]
    rw [Finset.prod_mul_distrib, Finset.prod_pow_eq_pow_sum]
  rw [hdet, hsign, sum_card_Ioi n]
  ring

/-! ## Over `ℚ`: the exact cancellation `det(P)² · ∏ γ_j = ± A^n` -/

/-- If the nodes are pairwise distinct then every `B'_j ≠ 0`. -/
lemma Bp_ne_zero {n : ℕ} (x : Fin n → ℚ) (hx : Function.Injective x) (j : Fin n) :
    Bp x j ≠ 0 := by
  rw [Bp]
  refine Finset.prod_ne_zero_iff.mpr (fun i hi => ?_)
  rw [Finset.mem_erase] at hi
  exact sub_ne_zero.mpr (fun h => hi.1 (hx h))

/-- `((-1)^k)⁻¹ = (-1)^k` over `ℚ`. -/
lemma neg_one_pow_inv (k : ℕ) : ((-1 : ℚ) ^ k)⁻¹ = (-1 : ℚ) ^ k := by
  rcases neg_one_pow_eq_or ℚ k with h | h
  · rw [h, inv_one]
  · rw [h]
    norm_num

/-- Field identity behind the cancellation: `d · (c / (s·d)) = s·c` when `s⁻¹ = s`,
`s = ±1`. -/
lemma mul_div_of_inv_eq_self {F : Type*} [Field F] {s c d : F}
    (hd : d ≠ 0) (hinv : s⁻¹ = s) : d * (c / (s * d)) = s * c := by
  rw [div_eq_mul_inv, mul_inv, hinv]
  calc d * (c * (s * d⁻¹)) = s * c * (d * d⁻¹) := by ring
    _ = s * c := by rw [mul_inv_cancel₀ hd, mul_one]

/-- **T13 §4 factor collapse** (machine-checked): with pairwise distinct nodes
`x : Fin n → ℚ` — i.e. `det P ≠ 0` — and arbitrary weights `γ_j = A / B'_j`,

  `(det P)² · ∏_j γ_j = (-1)^{n(n-1)/2} · A^n`.

In T13 (Theorem 13.1) `n = h`, `x_j = j²`, `A = A_s (K!/N!)^{(s-1)/h}`-type data, and
this identity is exactly the step in which the Vandermonde factors "collapse" to
the integer `A_s^h (K!/N!)^{s-1}`; the remaining determinant
`det(M₀ - diag H_j^(s))` is *not* part of this lemma. -/
theorem collapse_factor {n : ℕ} (x : Fin n → ℚ) (hx : Function.Injective x) (A : ℚ) :
    (Matrix.vandermonde x).det ^ 2 * (∏ j : Fin n, A / Bp x j)
      = (-1 : ℚ) ^ (n * (n - 1) / 2) * A ^ n := by
  have hdet : (Matrix.vandermonde x).det ≠ 0 :=
    Matrix.det_vandermonde_ne_zero_iff.mpr hx
  have hdet2 : (Matrix.vandermonde x).det ^ 2 ≠ 0 := pow_ne_zero 2 hdet
  rw [Finset.prod_div_distrib, Finset.prod_const, Finset.card_univ, Fintype.card_fin,
    prod_Bp_eq x]
  exact mul_div_of_inv_eq_self hdet2 (neg_one_pow_inv (n * (n - 1) / 2))

/-! ## The additive p-adic bookkeeping of T13 Corollary 13.2 -/

/-- **T13 Corollary 13.2 (arithmetic core)**: if `Δ₀ = ± A^h f^{s-1} D` with
`A, f, D ≠ 0`, then for every prime `p`

  `v_p(Δ₀) = h·v_p(A) + (s-1)·v_p(f) + v_p(D)`

(here the overall sign is dropped since `v_p(±1) = 0`).  In T13 the three factors
are `A_s^h`, `(K!/N!)^{s-1}` and `det(M₀ - diag H_j^(s))`. -/
theorem padicValRat_three_factor {p : ℕ} [hp : Fact p.Prime] (h s : ℕ) (hs : 1 ≤ s) (A f D : ℚ)
    (hA : A ≠ 0) (hf : f ≠ 0) (hD : D ≠ 0) :
    padicValRat p ((A ^ h) * (f ^ (s - 1)) * D)
      = h * padicValRat p A + (s - 1) * padicValRat p f + padicValRat p D := by
  have hAh : A ^ h ≠ 0 := pow_ne_zero h hA
  have hfh : f ^ (s - 1) ≠ 0 := pow_ne_zero (s - 1) hf
  rw [padicValRat.mul (mul_ne_zero hAh hfh) hD, padicValRat.mul hAh hfh,
    padicValRat.pow, padicValRat.pow]
  have hcast : ((s - 1 : ℕ) : ℤ) = (s : ℤ) - 1 := by
    rw [Nat.cast_sub hs]
    norm_num
  rw [hcast]

/-! ## A concrete sanity instance (`n = 2`) -/

/-- For nodes `x = (4, 9)` the identity `∏_j B'_j = (-1)^{n(n-1)/2} (det P)²`
reads `(9-4)·(4-9) = -25 = -1 · 5²`. -/
example :
    (∏ j : Fin 2, Bp (fun i : Fin 2 => (![4, 9] : Fin 2 → ℚ) i) j) = -25 := by
  rw [prod_Bp_eq]
  have hdet : (Matrix.vandermonde (fun i : Fin 2 => (![4, 9] : Fin 2 → ℚ) i)).det = 5 := by
    rw [Matrix.det_vandermonde, Fin.prod_univ_two]
    rw [show Finset.Ioi (0 : Fin 2) = {1} from by decide,
      show Finset.Ioi (1 : Fin 2) = ∅ from by decide]
    norm_num [Matrix.vandermonde]
  rw [hdet]
  norm_num

end Zeta7Collapse

/-! ## Axiom audit -/

#print axioms Zeta7Collapse.univ_erase_eq_Iio_union_Ioi
#print axioms Zeta7Collapse.disjoint_Iio_Ioi
#print axioms Zeta7Collapse.Bp_eq_mul
#print axioms Zeta7Collapse.sum_card_Ioi
#print axioms Zeta7Collapse.prod_Bp_eq
#print axioms Zeta7Collapse.Bp_ne_zero
#print axioms Zeta7Collapse.neg_one_pow_inv
#print axioms Zeta7Collapse.mul_div_of_inv_eq_self
#print axioms Zeta7Collapse.collapse_factor
#print axioms Zeta7Collapse.padicValRat_three_factor
