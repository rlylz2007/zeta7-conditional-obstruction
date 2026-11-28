/-
ζ(7)-R2 / WP-F extension — Lean 4 + Mathlib machine verification of the **corrected
q = 6 collapse identity on a real instance** (K = 6, N = 3, q = 6, s = 5).

Mathematical content.  P is the Vandermonde matrix P_{m,j} = (-j^2)^m (m=0..2, j in {4,5,6}),
g_j = kappa_j * gamma_j, W = diag(H_j - delta_j), M0 = diag(g)^{-1} P^{-1} H_C P^{-T}.
The file proves, by exact kernel-checked rational arithmetic (`norm_num`, no `native_decide`):

  (1) Umat = P * D * (M0 - W) * Pᵀ   and   Vmat = P * D * Pᵀ   (entrywise),
  (2) det(Umat) = pref * det(M0 - W) with pref = (-1)^{h(h-1)/2} alpha^h (K!/N!)^{s-1} prod kappa_j,
  (3) the claimed (uncorrected) identity with gamma and H_{C+E} is FALSE for this instance.

This is the instance certificate for Theorem 3.1 of the paper; the general algebraic proof is in
the paper, and the abstract Vandermonde factor is in `T13_Collapse.lean`.
-/

import Mathlib

open Matrix

namespace Zeta7CollapseK6s5

def P : Matrix (Fin 3) (Fin 3) ℚ := fun i j =>
  match i, j with
  | 0, 0 => ((1 : ℚ) / (1 : ℚ))
  | 0, 1 => ((1 : ℚ) / (1 : ℚ))
  | 0, 2 => ((1 : ℚ) / (1 : ℚ))
  | 1, 0 => ((-16 : ℚ) / (1 : ℚ))
  | 1, 1 => ((-25 : ℚ) / (1 : ℚ))
  | 1, 2 => ((-36 : ℚ) / (1 : ℚ))
  | 2, 0 => ((256 : ℚ) / (1 : ℚ))
  | 2, 1 => ((625 : ℚ) / (1 : ℚ))
  | 2, 2 => ((1296 : ℚ) / (1 : ℚ))

def D : Matrix (Fin 3) (Fin 3) ℚ := fun i j =>
  match i, j with
  | 0, 0 => ((-4516688977920000 : ℚ) / (1 : ℚ))
  | 0, 1 => ((0 : ℚ) / (1 : ℚ))
  | 0, 2 => ((0 : ℚ) / (1 : ℚ))
  | 1, 0 => ((0 : ℚ) / (1 : ℚ))
  | 1, 1 => ((2368045830855720960000 : ℚ) / (11 : ℚ))
  | 1, 2 => ((0 : ℚ) / (1 : ℚ))
  | 2, 0 => ((0 : ℚ) / (1 : ℚ))
  | 2, 1 => ((0 : ℚ) / (1 : ℚ))
  | 2, 2 => ((-1638641464057025003520000 : ℚ) / (11 : ℚ))

def W : Matrix (Fin 3) (Fin 3) ℚ := fun i j =>
  match i, j with
  | 0, 0 => ((515993 : ℚ) / (497664 : ℚ))
  | 0, 1 => ((0 : ℚ) / (1 : ℚ))
  | 0, 2 => ((0 : ℚ) / (1 : ℚ))
  | 1, 0 => ((0 : ℚ) / (1 : ℚ))
  | 1, 1 => ((806294831 : ℚ) / (777600000 : ℚ))
  | 1, 2 => ((0 : ℚ) / (1 : ℚ))
  | 2, 0 => ((0 : ℚ) / (1 : ℚ))
  | 2, 1 => ((0 : ℚ) / (1 : ℚ))
  | 2, 2 => ((806308207 : ℚ) / (777600000 : ℚ))

def M0 : Matrix (Fin 3) (Fin 3) ℚ := fun i j =>
  match i, j with
  | 0, 0 => ((-36471841151 : ℚ) / (156829478400000 : ℚ))
  | 0, 1 => ((4422403 : ℚ) / (22004136000 : ℚ))
  | 0, 2 => ((-2076551 : ℚ) / (27941760000 : ℚ))
  | 1, 0 => ((-4422403 : ℚ) / (1048773132288000 : ℚ))
  | 1, 1 => ((-11464766233817 : ℚ) / (441631811174400000 : ℚ))
  | 1, 2 => ((-1494439 : ℚ) / (640916914176000 : ℚ))
  | 2, 0 => ((-2076551 : ℚ) / (921562569768960000 : ℚ))
  | 2, 1 => ((1494439 : ℚ) / (443501986701312000 : ℚ))
  | 2, 2 => ((-940593014783119 : ℚ) / (107316530115379200000 : ℚ))

def M0_old : Matrix (Fin 3) (Fin 3) ℚ := fun i j =>
  match i, j with
  | 0, 0 => ((1512560196214271 : ℚ) / (2048 : ℚ))
  | 0, 1 => ((-7021007002800 : ℚ) / (11 : ℚ))
  | 0, 2 => ((2596176739485 : ℚ) / (11 : ℚ))
  | 1, 0 => ((17973777927168 : ℚ) / (125 : ℚ))
  | 1, 1 => ((121719497023707807711 : ℚ) / (137500 : ℚ))
  | 1, 2 => ((109328088102912 : ℚ) / (1375 : ℚ))
  | 2, 0 => ((56980559440 : ℚ) / (1 : ℚ))
  | 2, 1 => ((-937312140800 : ℚ) / (11 : ℚ))
  | 2, 2 => ((18958020925415558427637 : ℚ) / (85536 : ℚ))

def Hdiag : Matrix (Fin 3) (Fin 3) ℚ := fun i j =>
  match i, j with
  | 0, 0 => ((257875 : ℚ) / (248832 : ℚ))
  | 0, 1 => ((0 : ℚ) / (1 : ℚ))
  | 0, 2 => ((0 : ℚ) / (1 : ℚ))
  | 1, 0 => ((0 : ℚ) / (1 : ℚ))
  | 1, 1 => ((806108207 : ℚ) / (777600000 : ℚ))
  | 1, 2 => ((0 : ℚ) / (1 : ℚ))
  | 2, 0 => ((0 : ℚ) / (1 : ℚ))
  | 2, 1 => ((0 : ℚ) / (1 : ℚ))
  | 2, 2 => ((268736069 : ℚ) / (259200000 : ℚ))

def M0mH : Matrix (Fin 3) (Fin 3) ℚ := fun i j =>
  match i, j with
  | 0, 0 => ((-162565414028651 : ℚ) / (156829478400000 : ℚ))
  | 0, 1 => ((4422403 : ℚ) / (22004136000 : ℚ))
  | 0, 2 => ((-2076551 : ℚ) / (27941760000 : ℚ))
  | 1, 0 => ((-4422403 : ℚ) / (1048773132288000 : ℚ))
  | 1, 1 => ((-3662674305166477 : ℚ) / (3533054489395200 : ℚ))
  | 1, 2 => ((-1494439 : ℚ) / (640916914176000 : ℚ))
  | 2, 0 => ((-2076551 : ℚ) / (921562569768960000 : ℚ))
  | 2, 1 => ((1494439 : ℚ) / (443501986701312000 : ℚ))
  | 2, 2 => ((-111265687668350904463 : ℚ) / (107316530115379200000 : ℚ))

def M0oldmH : Matrix (Fin 3) (Fin 3) ℚ := fun i j =>
  match i, j with
  | 0, 0 => ((367552127679552103 : ℚ) / (497664 : ℚ))
  | 0, 1 => ((-7021007002800 : ℚ) / (11 : ℚ))
  | 0, 2 => ((2596176739485 : ℚ) / (11 : ℚ))
  | 1, 0 => ((17973777927168 : ℚ) / (125 : ℚ))
  | 1, 1 => ((7571926470850806434895611 : ℚ) / (8553600000 : ℚ))
  | 1, 2 => ((109328088102912 : ℚ) / (1375 : ℚ))
  | 2, 0 => ((56980559440 : ℚ) / (1 : ℚ))
  | 2, 1 => ((-937312140800 : ℚ) / (11 : ℚ))
  | 2, 2 => ((1895802092541555833895409723 : ℚ) / (8553600000 : ℚ))

def Umat : Matrix (Fin 3) (Fin 3) ℚ := fun i j =>
  match i, j with
  | 0, 0 => ((771226079036518218823056 : ℚ) / (5 : ℚ))
  | 0, 1 => ((-27776415839203251239321088 : ℚ) / (5 : ℚ))
  | 0, 2 => ((1000257899273697444026738688 : ℚ) / (5 : ℚ))
  | 1, 0 => ((-27776415839203251239321088 : ℚ) / (5 : ℚ))
  | 1, 1 => ((1000257899273697444026738688 : ℚ) / (5 : ℚ))
  | 1, 2 => ((-36016957667853955318313484288 : ℚ) / (5 : ℚ))
  | 2, 0 => ((1000257899273697444026738688 : ℚ) / (5 : ℚ))
  | 2, 1 => ((-36016957667853955318313484288 : ℚ) / (5 : ℚ))
  | 2, 2 => ((1296802309471858662040954994688 : ℚ) / (5 : ℚ))

def Vmat : Matrix (Fin 3) (Fin 3) ℚ := fun i j =>
  match i, j with
  | 0, 0 => ((-148752133446340730880000 : ℚ) / (1 : ℚ))
  | 0, 1 => ((5357444759565342474240000 : ℚ) / (1 : ℚ))
  | 0, 2 => ((-192927211044783249162240000 : ℚ) / (1 : ℚ))
  | 1, 0 => ((5357444759565342474240000 : ℚ) / (1 : ℚ))
  | 1, 1 => ((-192927211044783249162240000 : ℚ) / (1 : ℚ))
  | 1, 2 => ((6946859603131034228490240000 : ℚ) / (1 : ℚ))
  | 2, 0 => ((-192927211044783249162240000 : ℚ) / (1 : ℚ))
  | 2, 1 => ((6946859603131034228490240000 : ℚ) / (1 : ℚ))
  | 2, 2 => ((-250123946058817191794442240000 : ℚ) / (1 : ℚ))

def pref : ℚ := ((567857334350472552349851026614981015007862910982553600000000000000 : ℚ) / (1 : ℚ))

def pref_old : ℚ := ((-207360000 : ℚ) / (1 : ℚ))

/-- The determinant factorisation lemma (over ℚ). -/
theorem det_factor {n : Type*} [Fintype n] [DecidableEq n]
    (A B Y : Matrix n n ℚ) :
    Matrix.det (A * B * Y * Aᵀ) = (Matrix.det A) ^ 2 * Matrix.det B * Matrix.det Y := by
  rw [Matrix.det_mul, Matrix.det_mul, Matrix.det_mul, Matrix.det_transpose]
  ring

/-- Entrywise form of `Umat = P * D * (M0 - W) * Pᵀ`. -/
theorem U_factor : ∀ i j : Fin 3, Umat i j = (P * D * (M0 - W) * Pᵀ) i j := by
  intro i j
  fin_cases i <;> fin_cases j <;>
    norm_num [P, D, M0, W, Umat, Matrix.mul_apply, Fin.sum_univ_succ]

/-- Entrywise form of `Vmat = P * D * Pᵀ`. -/
theorem V_factor : ∀ i j : Fin 3, Vmat i j = (P * D * Pᵀ) i j := by
  intro i j
  fin_cases i <;> fin_cases j <;>
    norm_num [P, D, Vmat, Matrix.mul_apply, Fin.sum_univ_succ]

theorem hU : Umat = P * D * (M0 - W) * Pᵀ := Matrix.ext U_factor

theorem hV : Vmat = P * D * Pᵀ := Matrix.ext V_factor

/-- `M0mH` is the explicit matrix `M0 - Hdiag`. -/
theorem hM0mH : M0mH = M0 - Hdiag := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [M0mH, M0, Hdiag]

/-- The corrected collapse identity at `X = 0` for `K = 6, s = 5`. -/
theorem corrected_identity_X0 :
    Matrix.det Umat = pref * Matrix.det (M0 - W) := by
  rw [hU, det_factor]
  have hpref : pref = (Matrix.det P) ^ 2 * Matrix.det D := by
    rw [Matrix.det_fin_three P, Matrix.det_fin_three D]
    norm_num [pref, P, D]
  rw [hpref]

/-- The claimed (uncorrected) identity is false for this instance. -/
theorem claimed_identity_false :
    Matrix.det Umat ≠ pref_old * Matrix.det (M0_old - Hdiag) := by
  have h : M0_old - Hdiag = M0oldmH := by
    ext i j
    fin_cases i <;> fin_cases j <;> norm_num [M0oldmH, M0_old, Hdiag]
  rw [h, Matrix.det_fin_three, Matrix.det_fin_three]
  norm_num [Umat, M0oldmH, pref_old]

end Zeta7CollapseK6s5

/-! ## Axiom audit -/
#print axioms Zeta7CollapseK6s5.corrected_identity_X0
#print axioms Zeta7CollapseK6s5.claimed_identity_false
#print axioms Zeta7CollapseK6s5.U_factor
#print axioms Zeta7CollapseK6s5.V_factor
#print axioms Zeta7CollapseK6s5.hM0mH
