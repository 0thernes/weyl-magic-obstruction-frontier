module
-- SPDX-License-Identifier: Apache-2.0
-- Copyright (c) 2026 Alexander Stephen Donahue
/-! Standalone Palomar Challenge contract for `weyl-magic-obstruction-frontier` v1.1.2 (zero local imports). -/
namespace WeylMagic
@[expose] public section
def dotMod2 : Nat → Nat → Nat → Bool
  | 0, _, _ => false
  | k + 1, a, b => xor (((a &&& b) &&& 1) == 1) (dotMod2 k (a >>> 1) (b >>> 1))
def paritySign (b : Bool) : Int :=
  if b then -1 else 1
def sympForm (n a1 b1 a2 b2 : Nat) : Bool :=
  xor (dotMod2 n a1 b2) (dotMod2 n b1 a2)
def popcount : Nat → Nat → Nat
  | 0, _ => 0
  | k + 1, x => (x &&& 1) + popcount k (x >>> 1)
def pauliPhaseExp4 (n a1 b1 a2 b2 : Nat) : Nat :=
  let c1 := popcount n (a1 &&& b1)
  let c2 := popcount n (a2 &&& b2)
  let c3 := popcount n ((a1 ^^^ a2) &&& (b1 ^^^ b2))
  let sw := 2 * popcount n (b1 &&& a2)
  (c1 + c2 + sw + 3 * c3) % 4
def pauliCommSign (n a1 b1 a2 b2 : Nat) : Int :=
  if pauliPhaseExp4 n a1 b1 a2 b2 == 2 then -1 else 1
def sumRange (N : Nat) (f : Nat → Int) : Int :=
  Nat.rec (motive := fun _ => Int) 0 (fun k ih => ih + f k) N
structure GaussInt where
  re : Int
  im : Int
  deriving DecidableEq, Repr
namespace GaussInt
def zero : GaussInt := ⟨0, 0⟩
def one : GaussInt := ⟨1, 0⟩
def I : GaussInt := ⟨0, 1⟩
def add (x y : GaussInt) : GaussInt := ⟨x.re + y.re, x.im + y.im⟩
def sub (x y : GaussInt) : GaussInt := ⟨x.re - y.re, x.im - y.im⟩
def neg (x : GaussInt) : GaussInt := ⟨-x.re, -x.im⟩
def conj (x : GaussInt) : GaussInt := ⟨x.re, -x.im⟩
def mul (x y : GaussInt) : GaussInt :=
  ⟨x.re * y.re - x.im * y.im, x.re * y.im + x.im * y.re⟩
def normSq (x : GaussInt) : Int := x.re * x.re + x.im * x.im
def mulPowI (x : GaussInt) (q : Nat) : GaussInt :=
  match q % 4 with
  | 0 => x
  | 1 => ⟨-x.im, x.re⟩
  | 2 => ⟨-x.re, -x.im⟩
  | _ => ⟨x.im, -x.re⟩
end GaussInt
structure Zeta8 where
  c0 : Int
  c1 : Int
  c2 : Int
  c3 : Int
  deriving DecidableEq, Repr
namespace Zeta8
def zero : Zeta8 := ⟨0, 0, 0, 0⟩
def one : Zeta8 := ⟨1, 0, 0, 0⟩
def z : Zeta8 := ⟨0, 1, 0, 0⟩
def I : Zeta8 := ⟨0, 0, 1, 0⟩
def sqrt2 : Zeta8 := ⟨0, 1, 0, -1⟩
def ofGauss (a b : Int) : Zeta8 := ⟨a, 0, b, 0⟩
def add (x y : Zeta8) : Zeta8 := ⟨x.c0 + y.c0, x.c1 + y.c1, x.c2 + y.c2, x.c3 + y.c3⟩
def neg (x : Zeta8) : Zeta8 := ⟨-x.c0, -x.c1, -x.c2, -x.c3⟩
def conj (x : Zeta8) : Zeta8 := ⟨x.c0, -x.c3, -x.c2, -x.c1⟩
def mul (x y : Zeta8) : Zeta8 :=
  ⟨x.c0 * y.c0 - x.c1 * y.c3 - x.c2 * y.c2 - x.c3 * y.c1,
   x.c0 * y.c1 + x.c1 * y.c0 - x.c2 * y.c3 - x.c3 * y.c2,
   x.c0 * y.c2 + x.c1 * y.c1 + x.c2 * y.c0 - x.c3 * y.c3,
   x.c0 * y.c3 + x.c1 * y.c2 + x.c2 * y.c1 + x.c3 * y.c0⟩
def mulPowI (x : Zeta8) (q : Nat) : Zeta8 :=
  match q % 4 with
  | 0 => x
  | 1 => ⟨-x.c2, -x.c3, x.c0, x.c1⟩
  | 2 => ⟨-x.c0, -x.c1, -x.c2, -x.c3⟩
  | _ => ⟨x.c2, x.c3, -x.c0, -x.c1⟩
def normSqPair (x : Zeta8) : Int × Int :=
  let p := mul x (conj x)
  (p.c0, p.c1)
end Zeta8
def pauliIdempRHS (n : Nat) (s : Nat → Nat → Int) (ra rb : Nat) : Int :=
  let D := 2 ^ n
  sumRange D (fun pa =>
    sumRange D (fun pb =>
      if (pa == 0 && pb == 0) || (pa == ra && pb == rb) then 0
      else if sympForm n pa pb ra rb then 0
      else
        let qa := pa ^^^ ra
        let qb := pb ^^^ rb
        pauliCommSign n pa pb qa qb * (s pa pb * s qa qb)))
def IsScaledPauliMUBSpectrum (n : Nat) (s : Nat → Nat → Int) : Prop :=
  (∀ pa pb, pa < 2 ^ n → pb < 2 ^ n → s pa pb = 0 ∨ s pa pb = 1 ∨ s pa pb = -1) ∧
  (∃ ra rb, ra < 2 ^ n ∧ rb < 2 ^ n ∧ (ra ≠ 0 ∨ rb ≠ 0) ∧ s ra rb ≠ 0) ∧
  (∀ ra rb, ra < 2 ^ n → rb < 2 ^ n → (ra ≠ 0 ∨ rb ≠ 0) →
    ((2 : Int) ^ n) * (((2 : Int) ^ n) - 2) * (((2 : Int) ^ n) - 2) * (s ra rb * s ra rb) =
      pauliIdempRHS n s ra rb * pauliIdempRHS n s ra rb)
def n1MubSign (a b : Nat) : Int :=
  if a == 0 && b == 1 then 0 else 1
def n2MubVec (x : Nat) : GaussInt :=
  if x = 0 then ⟨1, 0⟩
  else if x = 1 then ⟨1, 0⟩
  else if x = 2 then ⟨1, 0⟩
  else ⟨0, 1⟩
def n2PauliExpectSq (v : Nat → GaussInt) (a b : Nat) : Int :=
  let sumG :=
    GaussInt.add
      (GaussInt.add
        (let c0 := GaussInt.mul (GaussInt.conj (v 0)) (v (0 ^^^ a))
         if dotMod2 2 b 0 then GaussInt.neg c0 else c0)
        (let c1 := GaussInt.mul (GaussInt.conj (v 1)) (v (1 ^^^ a))
         if dotMod2 2 b 1 then GaussInt.neg c1 else c1))
      (GaussInt.add
        (let c2 := GaussInt.mul (GaussInt.conj (v 2)) (v (2 ^^^ a))
         if dotMod2 2 b 2 then GaussInt.neg c2 else c2)
        (let c3 := GaussInt.mul (GaussInt.conj (v 3)) (v (3 ^^^ a))
         if dotMod2 2 b 3 then GaussInt.neg c3 else c3))
  GaussInt.normSq sumG
def n2Phi4Num (v : Nat → GaussInt) : Int :=
  sumRange 4 (fun a => sumRange 4 (fun b =>
    let m := n2PauliExpectSq v a b
    m * m))
def sumBits : Nat → (Nat → Int) → Int
  | 0, f => f 0
  | n + 1, f => sumBits n (fun x => f (2 * x)) + sumBits n (fun x => f (2 * x + 1))
structure PauliSubgroup (n : Nat) where
  inH : Nat → Nat → Bool
  hasZero : inH 0 0 = true
  closedXor : ∀ a1 b1 a2 b2, a1 < 2 ^ n → b1 < 2 ^ n → a2 < 2 ^ n → b2 < 2 ^ n →
    inH a1 b1 = true → inH a2 b2 = true → inH (a1 ^^^ a2) (b1 ^^^ b2) = true
def subgroupCharSum (n : Nat) (H : PauliSubgroup n) (ra rb : Nat) : Int :=
  sumBits n (fun pa =>
    sumBits n (fun pb =>
      if H.inH pa pb then paritySign (sympForm n pa pb ra rb) else 0))
def walshTransform (n : Nat) (f : Nat → Bool) (u : Nat) : Int :=
  sumBits n (fun x => paritySign (xor (f x) (dotMod2 n u x)))
def IsBent (m : Nat) (f : Nat → Bool) : Prop :=
  ∀ u, u < 2 ^ (2 * m) →
    walshTransform (2 * m) f u = (2 : Int) ^ m ∨ walshTransform (2 * m) f u = -((2 : Int) ^ m)
def sumSubcube (n M : Nat) (g : Nat → Int) : Int :=
  sumBits n (fun x => if (x &&& M) == x then g x else 0)
def anfSum (n : Nat) (f : Nat → Bool) (M : Nat) : Int :=
  sumSubcube n M (fun x => if f x then 1 else 0)
def quad4Eval (qMask x : Nat) : Bool :=
  let x0 := (x &&& 1) == 1
  let x1 := ((x >>> 1) &&& 1) == 1
  let x2 := ((x >>> 2) &&& 1) == 1
  let x3 := ((x >>> 3) &&& 1) == 1
  let t0 := ((qMask &&& 1) == 1) && x0 && x1
  let t1 := (((qMask >>> 1) &&& 1) == 1) && x0 && x2
  let t2 := (((qMask >>> 2) &&& 1) == 1) && x0 && x3
  let t3 := (((qMask >>> 3) &&& 1) == 1) && x1 && x2
  let t4 := (((qMask >>> 4) &&& 1) == 1) && x1 && x3
  let t5 := (((qMask >>> 5) &&& 1) == 1) && x2 && x3
  xor (xor (xor t0 t1) (xor t2 t3)) (xor t4 t5)
def deg2Eval4 (qMask lin : Nat) (c0 : Bool) (x : Nat) : Bool :=
  xor (xor (quad4Eval qMask x) (dotMod2 4 lin x)) c0
def isBent4Bool (f : Nat → Bool) : Bool :=
  (List.range 16).all fun u =>
    let w := walshTransform 4 f u
    w == 4 || w == -4
def countNondegenQuad4 : Nat :=
  ((List.range 64).filter fun q => isBent4Bool (quad4Eval q)).length
def inEa (f : Nat → Bool) (a x : Nat) : Bool :=
  f x == f (x ^^^ a)
def z4RealExpect4 (f h : Nat → Bool) (a : Nat) : Int :=
  sumBits 4 (fun x => if inEa f a x then paritySign (xor (h x) (h (x ^^^ a))) else 0)
def hasZeroTripleQuad4 (qMask : Nat) : Bool :=
  (List.range 15).any fun a0 =>
    let a := a0 + 1
    (List.range 15).any fun b0 =>
      let b := b0 + 1
      let c := a ^^^ b
      (c != 0) &&
      (List.range 16).all fun x =>
        xor (xor (inEa (quad4Eval qMask) a x) (inEa (quad4Eval qMask) b x))
            (inEa (quad4Eval qMask) c x) == false
def w42ExpectZ8 (v : Nat → Zeta8) (a b : Nat) : Zeta8 :=
  let a0 := a / 2; let a1 := a % 2
  let b0 := b / 2; let b1 := b % 2
  let term (x : Nat) : Zeta8 :=
    let x0 := x / 2; let x1 := x % 2
    let xa := 2 * ((x0 + a0) % 4) + ((x1 + a1) % 2)
    let prod := Zeta8.mul (Zeta8.conj (v x)) (v xa)
    Zeta8.mulPowI prod (b0 * x0 + 2 * b1 * x1)
  Zeta8.add (Zeta8.add (Zeta8.add (term 0) (term 1)) (Zeta8.add (term 2) (term 3)))
            (Zeta8.add (Zeta8.add (term 4) (term 5)) (Zeta8.add (term 6) (term 7)))
def w44ExpectZ8 (v : Nat → Zeta8) (a b : Nat) : Zeta8 :=
  let a0 := a / 4; let a1 := a % 4
  let b0 := b / 4; let b1 := b % 4
  let term (x : Nat) : Zeta8 :=
    let x0 := x / 4; let x1 := x % 4
    let xa := 4 * ((x0 + a0) % 4) + ((x1 + a1) % 4)
    let prod := Zeta8.mul (Zeta8.conj (v x)) (v xa)
    Zeta8.mulPowI prod (b0 * x0 + b1 * x1)
  let s0 := Zeta8.add (Zeta8.add (term 0) (term 1)) (Zeta8.add (term 2) (term 3))
  let s1 := Zeta8.add (Zeta8.add (term 4) (term 5)) (Zeta8.add (term 6) (term 7))
  let s2 := Zeta8.add (Zeta8.add (term 8) (term 9)) (Zeta8.add (term 10) (term 11))
  let s3 := Zeta8.add (Zeta8.add (term 12) (term 13)) (Zeta8.add (term 14) (term 15))
  Zeta8.add (Zeta8.add s0 s1) (Zeta8.add s2 s3)
def w42ExpectSqG (v : Nat → GaussInt) (a b : Nat) : Int :=
  let a0 := a / 2; let a1 := a % 2
  let b0 := b / 2; let b1 := b % 2
  let term (x : Nat) : GaussInt :=
    let x0 := x / 2; let x1 := x % 2
    let xa := 2 * ((x0 + a0) % 4) + ((x1 + a1) % 2)
    let prod := GaussInt.mul (GaussInt.conj (v x)) (v xa)
    GaussInt.mulPowI prod (b0 * x0 + 2 * b1 * x1)
  let s := GaussInt.add
    (GaussInt.add (GaussInt.add (term 0) (term 1)) (GaussInt.add (term 2) (term 3)))
    (GaussInt.add (GaussInt.add (term 4) (term 5)) (GaussInt.add (term 6) (term 7)))
  GaussInt.normSq s
def w44ExpectSqG (v : Nat → GaussInt) (a b : Nat) : Int :=
  let a0 := a / 4; let a1 := a % 4
  let b0 := b / 4; let b1 := b % 4
  let term (x : Nat) : GaussInt :=
    let x0 := x / 4; let x1 := x % 4
    let xa := 4 * ((x0 + a0) % 4) + ((x1 + a1) % 4)
    let prod := GaussInt.mul (GaussInt.conj (v x)) (v xa)
    GaussInt.mulPowI prod (b0 * x0 + b1 * x1)
  let s0 := GaussInt.add (GaussInt.add (term 0) (term 1)) (GaussInt.add (term 2) (term 3))
  let s1 := GaussInt.add (GaussInt.add (term 4) (term 5)) (GaussInt.add (term 6) (term 7))
  let s2 := GaussInt.add (GaussInt.add (term 8) (term 9)) (GaussInt.add (term 10) (term 11))
  let s3 := GaussInt.add (GaussInt.add (term 12) (term 13)) (GaussInt.add (term 14) (term 15))
  GaussInt.normSq (GaussInt.add (GaussInt.add s0 s1) (GaussInt.add s2 s3))
def psi42Z8 : Nat → Zeta8
  | 0 => ⟨0, -1, 0, 0⟩
  | 1 => ⟨-1, 0, -1, 0⟩
  | 2 => ⟨1, 0, 0, 0⟩
  | 3 => ⟨0, 0, 0, 0⟩
  | 4 => ⟨0, 0, 0, -1⟩
  | 5 => ⟨0, 0, 0, 0⟩
  | 6 => ⟨0, 0, 1, 0⟩
  | _ => ⟨0, 1, 0, -1⟩
def w42Z8SpectrumCounts (v : Nat → Zeta8) (idVal flatVal : Int) : Nat × Nat × Nat × Nat :=
  Nat.rec (motive := fun _ => Nat × Nat × Nat × Nat → Nat × Nat × Nat × Nat)
    (fun acc => acc)
    (fun a' ihA acc =>
      let accA : Nat × Nat × Nat × Nat :=
        Nat.rec (motive := fun _ => Nat × Nat × Nat × Nat → Nat × Nat × Nat × Nat)
          (fun accB => accB)
          (fun b' ihB accB =>
            let p := Zeta8.normSqPair (w42ExpectZ8 v a' b')
            let r0 := p.1
            let r1 := p.2
            let cI := accB.1; let cZ := accB.2.1; let cF := accB.2.2.1; let cO := accB.2.2.2
            let next :=
              if r1 != 0 then (cI, cZ, cF, cO + 1)
              else if r0 == idVal then (cI + 1, cZ, cF, cO)
              else if r0 == 0 then (cI, cZ + 1, cF, cO)
              else if r0 == flatVal then (cI, cZ, cF + 1, cO)
              else (cI, cZ, cF, cO + 1)
            ihB next)
          8 acc
      ihA accA)
    8 (0, 0, 0, 0)
def psi44Z8 : Nat → Zeta8
  | 0  => ⟨3, 0, 1, 0⟩
  | 1  => ⟨-1, 0, 3, 0⟩
  | 2  => ⟨-3, 0, -1, 0⟩
  | 3  => ⟨-1, 0, 3, 0⟩
  | 4  => ⟨0, 3, 0, 1⟩
  | 5  => ⟨0, 1, 0, 7⟩
  | 6  => ⟨0, 3, 0, 1⟩
  | 7  => ⟨0, 3, 0, 1⟩
  | 8  => ⟨-3, 0, -1, 0⟩
  | 9  => ⟨-1, 0, 3, 0⟩
  | 10 => ⟨-1, 0, -7, 0⟩
  | 11 => ⟨-5, 0, -5, 0⟩
  | 12 => ⟨0, -3, 0, -1⟩
  | 13 => ⟨0, -3, 0, -1⟩
  | 14 => ⟨0, 5, 0, -5⟩
  | _  => ⟨0, 3, 0, 1⟩
def w44Z8RowCounts (v : Nat → Zeta8) (idVal flatVal : Int) (a : Nat) : Nat × Nat × Nat × Nat :=
  let step (b : Nat) (acc : Nat × Nat × Nat × Nat) : Nat × Nat × Nat × Nat :=
    let p := Zeta8.normSqPair (w44ExpectZ8 v a b)
    let r0 := p.1; let r1 := p.2
    let cI := acc.1; let cZ := acc.2.1; let cF := acc.2.2.1; let cO := acc.2.2.2
    if r1 != 0 then (cI, cZ, cF, cO + 1)
    else if r0 == idVal then (cI + 1, cZ, cF, cO)
    else if r0 == 0 then (cI, cZ + 1, cF, cO)
    else if r0 == flatVal then (cI, cZ, cF + 1, cO)
    else (cI, cZ, cF, cO + 1)
  step 15 (step 14 (step 13 (step 12 (step 11 (step 10 (step 9 (step 8
    (step 7 (step 6 (step 5 (step 4 (step 3 (step 2 (step 1 (step 0 (0, 0, 0, 0))))))))))))))))
def addCount4 (x y : Nat × Nat × Nat × Nat) : Nat × Nat × Nat × Nat :=
  (x.1 + y.1, x.2.1 + y.2.1, x.2.2.1 + y.2.2.1, x.2.2.2 + y.2.2.2)
def w44Z8SpectrumCounts (v : Nat → Zeta8) (idVal flatVal : Int) : Nat × Nat × Nat × Nat :=
  let r := w44Z8RowCounts v idVal flatVal
  addCount4
    (addCount4 (addCount4 (r 0) (r 1)) (addCount4 (r 2) (r 3)))
    (addCount4
      (addCount4 (addCount4 (r 4) (r 5)) (addCount4 (r 6) (r 7)))
      (addCount4
        (addCount4 (addCount4 (r 8) (r 9)) (addCount4 (r 10) (r 11)))
        (addCount4 (addCount4 (r 12) (r 13)) (addCount4 (r 14) (r 15)))))
def v42SuperMub : Nat → GaussInt
  | 0 => ⟨-2, 5⟩
  | 1 => ⟨-2, 5⟩
  | 2 => ⟨-9, 9⟩
  | 3 => ⟨-9, -10⟩
  | 4 => ⟨-11, -4⟩
  | 5 => ⟨-11, -4⟩
  | 6 => ⟨-1, -18⟩
  | _ => ⟨0, 1⟩
def v44SuperMub : Nat → GaussInt
  | 0  => ⟨9, -10⟩
  | 1  => ⟨-7, -1⟩
  | 2  => ⟨4, 4⟩
  | 3  => ⟨2, 15⟩
  | 4  => ⟨1, 1⟩
  | 5  => ⟨-7, 0⟩
  | 6  => ⟨2, -1⟩
  | 7  => ⟨5, 2⟩
  | 8  => ⟨14, -7⟩
  | 9  => ⟨-6, 14⟩
  | 10 => ⟨3, 6⟩
  | 11 => ⟨-5, -1⟩
  | 12 => ⟨-2, 1⟩
  | 13 => ⟨0, -16⟩
  | 14 => ⟨3, 4⟩
  | _  => ⟨-4, 13⟩
def w42MomentsG (v : Nat → GaussInt) : Int × Int × Int :=
  Nat.rec (motive := fun _ => Int × Int × Int → Int × Int × Int)
    (fun acc => acc)
    (fun a' ihA acc =>
      let accA : Int × Int × Int :=
        Nat.rec (motive := fun _ => Int × Int × Int → Int × Int × Int)
          (fun accB => accB)
          (fun b' ihB accB =>
            let m := w42ExpectSqG v a' b'
            let m2 := m * m
            let m3 := m2 * m
            let m4 := m2 * m2
            ihB (accB.1 + m2, accB.2.1 + m3, accB.2.2 + m4))
          8 acc
      ihA accA)
    8 (0, 0, 0)
def w44RowMomentsG (v : Nat → GaussInt) (a : Nat) : Int × Int × Int :=
  let step (b : Nat) (acc : Int × Int × Int) : Int × Int × Int :=
    let m := w44ExpectSqG v a b
    let m2 := m * m
    let m3 := m2 * m
    let m4 := m2 * m2
    (acc.1 + m2, acc.2.1 + m3, acc.2.2 + m4)
  step 15 (step 14 (step 13 (step 12 (step 11 (step 10 (step 9 (step 8
    (step 7 (step 6 (step 5 (step 4 (step 3 (step 2 (step 1 (step 0 (0, 0, 0))))))))))))))))
def addMom3 (x y : Int × Int × Int) : Int × Int × Int :=
  (x.1 + y.1, x.2.1 + y.2.1, x.2.2 + y.2.2)
def w44MomentsG (v : Nat → GaussInt) : Int × Int × Int :=
  let r := w44RowMomentsG v
  addMom3
    (addMom3 (addMom3 (r 0) (r 1)) (addMom3 (r 2) (r 3)))
    (addMom3
      (addMom3 (addMom3 (r 4) (r 5)) (addMom3 (r 6) (r 7)))
      (addMom3
        (addMom3 (addMom3 (r 8) (r 9)) (addMom3 (r 10) (r 11)))
        (addMom3 (addMom3 (r 12) (r 13)) (addMom3 (r 14) (r 15)))))
def twoStabParsevalNum (H p q : Int) : Int :=
  let D := 2 * H
  let a := q - 2 * p
  let b := q - p
  2 * (D - 1) * D * (p * p) +
  (D - 1) * (H - 1) * D * (a * a) +
  (D - 1) * H * (4 * (b * b) - D * (a * a))
def twoStabPhi4Num (H p q : Int) : Int :=
  let D := 2 * H
  let a := q - 2 * p
  let b := q - p
  let s3 := 4 * (b * b) - D * (a * a)
  (D * D) * (q * q * q * q) +
  2 * (D - 1) * (D * D) * (p * p * p * p) +
  (D - 1) * (H - 1) * (D * D) * (a * a * a * a) +
  (D - 1) * H * (s3 * s3)
def n4StationaryCubic (p q : Int) : Int :=
  453 * p * p * p - 651 * p * p * q + 311 * p * q * q - 49 * q * q * q
def n4Phi4Scaled2 (p q : Int) : Int :=
  6795 * (p * p * p * p) - 13020 * (p * p * p * q) + 9330 * (p * p * q * q) -
  2940 * (p * q * q * q) + 347 * (q * q * q * q)
def n5RuptureVec : Nat → GaussInt
  | 0  => ⟨1,-2⟩   | 1  => ⟨-1,0⟩   | 2  => ⟨-2,-3⟩  | 3  => ⟨-2,-3⟩
  | 4  => ⟨0,-1⟩   | 5  => ⟨-5,3⟩   | 6  => ⟨-2,2⟩   | 7  => ⟨1,1⟩
  | 8  => ⟨0,1⟩    | 9  => ⟨1,-2⟩   | 10 => ⟨1,-1⟩   | 11 => ⟨1,0⟩
  | 12 => ⟨0,-1⟩   | 13 => ⟨-2,-3⟩  | 14 => ⟨-1,0⟩   | 15 => ⟨0,3⟩
  | 16 => ⟨0,-1⟩   | 17 => ⟨-1,2⟩   | 18 => ⟨-3,2⟩   | 19 => ⟨-5,-2⟩
  | 20 => ⟨-1,-1⟩  | 21 => ⟨1,0⟩    | 22 => ⟨-3,1⟩   | 23 => ⟨2,2⟩
  | 24 => ⟨0,3⟩    | 25 => ⟨1,0⟩    | 26 => ⟨-3,3⟩   | 27 => ⟨1,1⟩
  | 28 => ⟨-3,2⟩   | 29 => ⟨3,-2⟩   | 30 => ⟨-3,0⟩   | _  => ⟨1,3⟩
def fwhtList : Nat → List Int → List Int
  | 0, xs => xs
  | k + 1, xs =>
    let half := 2 ^ k
    let lo := xs.take half
    let hi := xs.drop half
    let sums := List.zipWith (· + ·) lo hi
    let diffs := List.zipWith (· - ·) lo hi
    fwhtList k sums ++ fwhtList k diffs
def n5RowPhi4 (v : Nat → GaussInt) (a : Nat) : Int :=
  let reList := (List.range 32).map fun x =>
    (GaussInt.mul (GaussInt.conj (v x)) (v (x ^^^ a))).re
  let imList := (List.range 32).map fun x =>
    (GaussInt.mul (GaussInt.conj (v x)) (v (x ^^^ a))).im
  let fre := fwhtList 5 reList
  let fim := fwhtList 5 imList
  (List.zipWith (fun r im => let m := r * r + im * im; m * m) fre fim).foldl (· + ·) 0
def n5Phi4Num (v : Nat → GaussInt) : Int :=
  let r := n5RowPhi4 v
  let s4 (k : Nat) : Int := r k + r (k + 1) + r (k + 2) + r (k + 3)
  (s4 0 + s4 4 + s4 8 + s4 12) + (s4 16 + s4 20 + s4 24 + s4 28)
def n5NormSq (v : Nat → GaussInt) : Int :=
  sumRange 32 (fun x => GaussInt.normSq (v x))
structure Zeta9 where
  c0 : Int
  c1 : Int
  c2 : Int
  c3 : Int
  c4 : Int
  c5 : Int
  deriving DecidableEq, Repr
namespace Zeta9
def zero : Zeta9 := ⟨0, 0, 0, 0, 0, 0⟩
def add (x y : Zeta9) : Zeta9 :=
  ⟨x.c0 + y.c0, x.c1 + y.c1, x.c2 + y.c2, x.c3 + y.c3, x.c4 + y.c4, x.c5 + y.c5⟩
def pow (k : Nat) : Zeta9 :=
  match k % 9 with
  | 0 => ⟨1, 0, 0, 0, 0, 0⟩
  | 1 => ⟨0, 1, 0, 0, 0, 0⟩
  | 2 => ⟨0, 0, 1, 0, 0, 0⟩
  | 3 => ⟨0, 0, 0, 1, 0, 0⟩
  | 4 => ⟨0, 0, 0, 0, 1, 0⟩
  | 5 => ⟨0, 0, 0, 0, 0, 1⟩
  | 6 => ⟨-1, 0, 0, -1, 0, 0⟩
  | 7 => ⟨0, -1, 0, 0, -1, 0⟩
  | _ => ⟨0, 0, -1, 0, 0, -1⟩
def conjExact (x : Zeta9) : Zeta9 :=
  ⟨x.c0 - x.c3, -x.c2, -x.c1, -x.c3, x.c5 - x.c2, x.c4 - x.c1⟩
def mul (a b : Zeta9) : Zeta9 :=
  let t0 := a.c0 * b.c0
  let t1 := a.c0 * b.c1 + a.c1 * b.c0
  let t2 := a.c0 * b.c2 + a.c1 * b.c1 + a.c2 * b.c0
  let t3 := a.c0 * b.c3 + a.c1 * b.c2 + a.c2 * b.c1 + a.c3 * b.c0
  let t4 := a.c0 * b.c4 + a.c1 * b.c3 + a.c2 * b.c2 + a.c3 * b.c1 + a.c4 * b.c0
  let t5 := a.c0 * b.c5 + a.c1 * b.c4 + a.c2 * b.c3 + a.c3 * b.c2 + a.c4 * b.c1 + a.c5 * b.c0
  let t6 := a.c1 * b.c5 + a.c2 * b.c4 + a.c3 * b.c3 + a.c4 * b.c2 + a.c5 * b.c1
  let t7 := a.c2 * b.c5 + a.c3 * b.c4 + a.c4 * b.c3 + a.c5 * b.c2
  let t8 := a.c3 * b.c5 + a.c4 * b.c4 + a.c5 * b.c3
  let t9 := a.c4 * b.c5 + a.c5 * b.c4
  let t10 := a.c5 * b.c5
  let u7 := t7 - t10
  let u6 := t6 - t9
  let u4 := t4 - t10
  let u3 := t3 - t9
  ⟨t0 - u6, t1 - u7, t2 - t8, u3 - u6, u4 - u7, t5 - t8⟩
def normSq (x : Zeta9) : Zeta9 := mul x (conjExact x)
def ofInt (n : Int) : Zeta9 := ⟨n, 0, 0, 0, 0, 0⟩
end Zeta9
structure Zeta5 where
  c0 : Int
  c1 : Int
  c2 : Int
  c3 : Int
  deriving DecidableEq, Repr
namespace Zeta5
def zero : Zeta5 := ⟨0, 0, 0, 0⟩
def add (x y : Zeta5) : Zeta5 := ⟨x.c0 + y.c0, x.c1 + y.c1, x.c2 + y.c2, x.c3 + y.c3⟩
def ofInt (n : Int) : Zeta5 := ⟨n, 0, 0, 0⟩
def pow (k : Nat) : Zeta5 :=
  match k % 5 with
  | 0 => ⟨1, 0, 0, 0⟩
  | 1 => ⟨0, 1, 0, 0⟩
  | 2 => ⟨0, 0, 1, 0⟩
  | 3 => ⟨0, 0, 0, 1⟩
  | _ => ⟨-1, -1, -1, -1⟩
def conj (x : Zeta5) : Zeta5 :=
  ⟨x.c0 - x.c1, -x.c1, x.c3 - x.c1, x.c2 - x.c1⟩
def mul (a b : Zeta5) : Zeta5 :=
  let t0 := a.c0 * b.c0
  let t1 := a.c0 * b.c1 + a.c1 * b.c0
  let t2 := a.c0 * b.c2 + a.c1 * b.c1 + a.c2 * b.c0
  let t3 := a.c0 * b.c3 + a.c1 * b.c2 + a.c2 * b.c1 + a.c3 * b.c0
  let t4 := a.c1 * b.c3 + a.c2 * b.c2 + a.c3 * b.c1
  let t5 := a.c2 * b.c3 + a.c3 * b.c2
  let t6 := a.c3 * b.c3
  ⟨t0 + t5 - t4, t1 + t6 - t4, t2 - t4, t3 - t4⟩
def normSq (x : Zeta5) : Zeta5 := mul x (conj x)
end Zeta5
def sumZ9 : Nat → (Nat → Zeta9) → Zeta9
  | 0, _ => Zeta9.zero
  | k + 1, f => Zeta9.add (sumZ9 k f) (f k)
def addMod3Vec (n x a : Nat) : Nat :=
  match n with
  | 0 => 0
  | k + 1 => ((x % 3 + a % 3) % 3) + 3 * addMod3Vec k (x / 3) (a / 3)
def Zeta9.mulW3 (x : Zeta9) : Zeta9 :=
  ⟨-x.c3, -x.c4, -x.c5, x.c0 - x.c3, x.c1 - x.c4, x.c2 - x.c5⟩
def Zeta9.mulW32 (x : Zeta9) : Zeta9 :=
  ⟨x.c3 - x.c0, x.c4 - x.c1, x.c5 - x.c2, -x.c0, -x.c1, -x.c2⟩
def fft3Z9 : Nat → List Zeta9 → List Zeta9
  | 0, xs => xs
  | k + 1, xs =>
    let step := 3 ^ k
    let p0 := xs.take step
    let rest := xs.drop step
    let p1 := rest.take step
    let p2 := rest.drop step
    let rec combine : List Zeta9 → List Zeta9 → List Zeta9 → List Zeta9 × List Zeta9 × List Zeta9
      | u0 :: r0, u1 :: r1, u2 :: r2 =>
        let (a0, a1, a2) := combine r0 r1 r2
        let y0 := Zeta9.add (Zeta9.add u0 u1) u2
        let y1 := Zeta9.add (Zeta9.add u0 (Zeta9.mulW3 u1)) (Zeta9.mulW32 u2)
        let y2 := Zeta9.add (Zeta9.add u0 (Zeta9.mulW32 u1)) (Zeta9.mulW3 u2)
        (y0 :: a0, y1 :: a1, y2 :: a2)
      | _, _, _ => ([], [], [])
    let (s0, s1, s2) := combine p0 p1 p2
    fft3Z9 k s0 ++ fft3Z9 k s1 ++ fft3Z9 k s2
def addCount4P5 (x y : Nat × Nat × Nat × Nat) : Nat × Nat × Nat × Nat :=
  (x.1 + y.1, x.2.1 + y.2.1, x.2.2.1 + y.2.2.1, x.2.2.2 + y.2.2.2)
def w3RowCounts (n : Nat) (g : Array Nat) (a : Nat) : Nat × Nat × Nat × Nat :=
  let D : Nat := 3 ^ n
  let idVal := Zeta9.ofInt ((D : Int) * (D : Int))
  let flatVal := Zeta9.ofInt (D : Int)
  let baseVec := (List.range D).map fun x =>
    let xa := addMod3Vec n x a
    let e := (g.getD xa 0 + 9 - g.getD x 0) % 9
    Zeta9.pow e
  let spec := fft3Z9 n baseVec
  spec.foldl (fun acc z =>
    let ns := Zeta9.normSq z
    if ns == idVal then (acc.1 + 1, acc.2.1, acc.2.2.1, acc.2.2.2)
    else if ns == Zeta9.zero then (acc.1, acc.2.1 + 1, acc.2.2.1, acc.2.2.2)
    else if ns == flatVal then (acc.1, acc.2.1, acc.2.2.1 + 1, acc.2.2.2)
    else (acc.1, acc.2.1, acc.2.2.1, acc.2.2.2 + 1)) (0, 0, 0, 0)
def sumTreeC4 : Nat → (Nat → Nat × Nat × Nat × Nat) → Nat → Nat × Nat × Nat × Nat
  | 0, f, off => f off
  | k + 1, f, off =>
    let step := 3 ^ k
    addCount4P5 (addCount4P5 (sumTreeC4 k f off) (sumTreeC4 k f (off + step)))
                (sumTreeC4 k f (off + 2 * step))
def w3SpectrumCounts (n : Nat) (g : Array Nat) : Nat × Nat × Nat × Nat :=
  sumTreeC4 n (fun a => w3RowCounts n g a) 0
def gChar3_n1 : Array Nat := #[0, 1, 2]
def gChar3_n2 : Array Nat := #[0, 2, 4, 0, 5, 1, 0, 5, 1]
def gChar3_n3 : Array Nat :=
  #[0, 0, 0, 0, 6, 3, 0, 6, 3,
    2, 5, 2, 2, 2, 5, 5, 5, 8,
    4, 4, 1, 1, 7, 1, 4, 1, 4]
def alltop5_n1 (x : Nat) : Nat := (x * x * x) % 5
def alltop5_n2 (x : Nat) : Nat :=
  let x0 := x % 5; let x1 := x / 5
  (2 * x0 * x0 * x0 + 2 * x0 * x1 * x1) % 5
def w5_n1SpectrumCounts : Nat × Nat × Nat × Nat :=
  let idVal := Zeta5.ofInt 25
  let flatVal := Zeta5.ofInt 5
  let rec loopA (a : Nat) (acc : Nat × Nat × Nat × Nat) : Nat × Nat × Nat × Nat :=
    match a with
    | 0 => acc
    | a' + 1 =>
      let rec loopB (b : Nat) (accB : Nat × Nat × Nat × Nat) : Nat × Nat × Nat × Nat :=
        match b with
        | 0 => accB
        | b' + 1 =>
          let rec sumX (x : Nat) (s : Zeta5) : Zeta5 :=
            match x with
            | 0 => s
            | x' + 1 =>
              let xa := (x' + a') % 5
              let e := (alltop5_n1 xa + 5 - alltop5_n1 x' + b' * x') % 5
              sumX x' (Zeta5.add s (Zeta5.pow e))
          let ns := Zeta5.normSq (sumX 5 Zeta5.zero)
          let (cI, cZ, cF, cO) := accB
          let next :=
            if ns == idVal then (cI + 1, cZ, cF, cO)
            else if ns == Zeta5.zero then (cI, cZ + 1, cF, cO)
            else if ns == flatVal then (cI, cZ, cF + 1, cO)
            else (cI, cZ, cF, cO + 1)
          loopB b' next
      loopA a' (loopB 5 acc)
  loopA 5 (0, 0, 0, 0)
def w5_n2RowCounts (a : Nat) : Nat × Nat × Nat × Nat :=
  let idVal := Zeta5.ofInt 625
  let flatVal := Zeta5.ofInt 25
  let a0 := a % 5; let a1 := a / 5
  (List.range 25).foldl (fun acc b =>
    let b0 := b % 5; let b1 := b / 5
    let s := (List.range 25).foldl (fun sAcc x =>
      let x0 := x % 5; let x1 := x / 5
      let xa := ((x0 + a0) % 5) + 5 * ((x1 + a1) % 5)
      let e := (alltop5_n2 xa + 5 - alltop5_n2 x + b0 * x0 + b1 * x1) % 5
      Zeta5.add sAcc (Zeta5.pow e)) Zeta5.zero
    let ns := Zeta5.normSq s
    let (cI, cZ, cF, cO) := acc
    if ns == idVal then (cI + 1, cZ, cF, cO)
    else if ns == Zeta5.zero then (cI, cZ + 1, cF, cO)
    else if ns == flatVal then (cI, cZ, cF + 1, cO)
    else (cI, cZ, cF, cO + 1)) (0, 0, 0, 0)
def w5_n2SpectrumCounts : Nat × Nat × Nat × Nat :=
  (List.range 25).foldl (fun acc a => addCount4P5 acc (w5_n2RowCounts a)) (0, 0, 0, 0)
end
end WeylMagic
namespace WeylMagic.Spec
@[expose] public section
def stmt_t1a : Prop :=
  ∀ (n : Nat), 3 ≤ n → n % 2 = 1 → ∀ (K : Int),
    ((2 : Int) ^ n) * (((2 : Int) ^ n) - 2) * (((2 : Int) ^ n) - 2) ≠ K * K
def stmt_t1b : Prop :=
  ∀ (n : Nat) (s : Nat → Nat → Int), IsScaledPauliMUBSpectrum n s →
    ∃ K : Int, ((2 : Int) ^ n) * (((2 : Int) ^ n) - 2) * (((2 : Int) ^ n) - 2) = K * K
def stmt_t1c : Prop :=
  ∀ (n : Nat), 3 ≤ n → n % 2 = 1 → ∀ (s : Nat → Nat → Int), ¬ IsScaledPauliMUBSpectrum n s
def stmt_t1d : Prop :=
  IsScaledPauliMUBSpectrum 1 n1MubSign ∧
  (sumRange 4 (fun x => GaussInt.normSq (n2MubVec x)) = 4) ∧
  (∀ a b, a < 4 → b < 4 →
    if a = 0 ∧ b = 0 then n2PauliExpectSq n2MubVec a b = 16
    else if a = 0 then n2PauliExpectSq n2MubVec a b = 0
    else n2PauliExpectSq n2MubVec a b = 4) ∧
  (4 * n2Phi4Num n2MubVec = 7 * 256)
def stmt_t2a : Prop :=
  ∀ (n : Nat) (H : PauliSubgroup n) (c : Nat → Nat → Int),
    (∀ ra rb, ra < 2 ^ n → rb < 2 ^ n → H.inH ra rb = false → c ra rb ≠ 0) →
    (∀ ra rb, ra < 2 ^ n → rb < 2 ^ n → (ra ≠ 0 ∨ rb ≠ 0) →
      subgroupCharSum n H ra rb * c ra rb = 0) →
    ∀ ra rb, ra < 2 ^ n → rb < 2 ^ n →
      (∀ pa pb, pa < 2 ^ n → pb < 2 ^ n → H.inH pa pb = true →
        sympForm n pa pb ra rb = false) →
      H.inH ra rb = true
def stmt_t2b : Prop :=
  ∀ (m : Nat) (R I : Int),
    R * R + I * I = ((2 : Int) ^ m) * ((2 : Int) ^ m) →
    ((R = (2 : Int) ^ m ∨ R = -((2 : Int) ^ m)) ∧ I = 0) ∨
    (R = 0 ∧ (I = (2 : Int) ^ m ∨ I = -((2 : Int) ^ m)))
def stmt_t2c : Prop :=
  ∀ (m : Nat), 2 ≤ m → ∀ (f : Nat → Bool), IsBent m f →
    ∀ (M : Nat), m < popcount (2 * m) M → (anfSum (2 * m) f M) % 2 = 0
def stmt_t2d : Prop :=
  countNondegenQuad4 = 28 ∧
  ((List.range 64).all fun q => !isBent4Bool (quad4Eval q) || hasZeroTripleQuad4 q) = true
def stmt_t2e : Prop :=
  ∀ (qMask lin : Nat) (c0 : Bool), qMask < 64 →
    isBent4Bool (quad4Eval qMask) = true →
    ∀ (h : Nat → Bool),
      (∀ d, 0 < d → d < 16 →
        z4RealExpect4 (deg2Eval4 qMask lin c0) h d = 4 ∨
        z4RealExpect4 (deg2Eval4 qMask lin c0) h d = -4) → False
def stmt_t3a : Prop :=
  sumRange 8 (fun x => (Zeta8.normSqPair (psi42Z8 x)).1) = 8 ∧
  sumRange 8 (fun x => (Zeta8.normSqPair (psi42Z8 x)).2) = 0 ∧
  w42Z8SpectrumCounts psi42Z8 64 8 = (1, 7, 56, 0)
def stmt_t3b : Prop :=
  sumRange 16 (fun x => (Zeta8.normSqPair (psi44Z8 x)).1) = 320 ∧
  sumRange 16 (fun x => (Zeta8.normSqPair (psi44Z8 x)).2) = 0 ∧
  w44Z8SpectrumCounts psi44Z8 102400 6400 = (1, 15, 240, 0)
def stmt_t3c : Prop :=
  sumRange 8 (fun x => GaussInt.normSq (v42SuperMub x)) = 1001 ∧
  let (n4, n6, n8) := w42MomentsG v42SuperMub
  n4 = 1851540086824 ∧
  n6 = 1114095888133087352 ∧
  n8 = 1022331659421630523334728 ∧
  8 * n4 < 15 * (1001 ^ 4) ∧
  64 * n6 < 71 * (1001 ^ 6) ∧
  512 * n8 > 519 * (1001 ^ 8)
def stmt_t3d : Prop :=
  sumRange 16 (fun x => GaussInt.normSq (v44SuperMub x)) = 1596 ∧
  let (n4, n6, n8) := w44MomentsG v44SuperMub
  n4 = 12399519780160 ∧
  n6 = 17475825055844169216 ∧
  n8 = 42256971384682869158123968 ∧
  16 * n4 < 31 * (1596 ^ 4) ∧
  256 * n6 < 271 * (1596 ^ 6) ∧
  4096 * n8 > 4111 * (1596 ^ 8)
def stmt_t3e : Prop :=
  (32 * (1596 ^ 4) < 17 * 12399519780160) ∧
  (16 * 12399519780160 < 31 * (1596 ^ 4)) ∧
  (31 * 10000000 < 16 * 21505201)
def stmt_t4a : Prop :=
  (∀ H p q : Int, twoStabParsevalNum H p q = (2 * H - 1) * (2 * H) * (q * q)) ∧
  (∀ p q : Int, 3 * twoStabPhi4Num 1 p q - 4 * (4 * (q * q * q * q)) =
    8 * ((3 * (p * p) - q * q) * (3 * (p * p) - q * q))) ∧
  (4 * twoStabPhi4Num 2 1 2 = 7 * (16 * 16)) ∧
  (9 * twoStabPhi4Num 4 1 3 = 16 * (64 * 81))
def stmt_t4b : Prop :=
  (∀ p q : Int, twoStabPhi4Num 8 p q = 128 * n4Phi4Scaled2 p q) ∧
  (n4StationaryCubic 3774568 10000000 < 0) ∧
  (0 < n4StationaryCubic 3774569 10000000) ∧
  (10000000 * n4Phi4Scaled2 3774568 10000000 < 21505202 * (2 * (10000000 ^ 4))) ∧
  (21505201 * (2 * (10000000 ^ 4)) < 10000000 * n4Phi4Scaled2 3774568 10000000) ∧
  (∀ p q : Int, 0 < q → 10 * p ≤ 4 * q →
    0 < 1359 * (p * p) - 1302 * (p * q) + 311 * (q * q))
def stmt_t4c : Prop :=
  (∀ p q : Int, 3 * (1024 * (q * q * q * q)) ≤ twoStabPhi4Num 16 p q) ∧
  (n5NormSq n5RuptureVec = 254) ∧
  (n5Phi4Num n5RuptureVec = 11097089024) ∧
  (n5Phi4Num n5RuptureVec < 3 * (254 ^ 4))
def stmt_t4d : Prop :=
  (∀ (N : Nat) (S D_minus_1 : Int) (w : Nat → Int),
    sumRange N w = S * D_minus_1 →
    (S * D_minus_1) * (S * D_minus_1) ≤ (N : Int) * sumRange N (fun i => w i * w i)) ∧
  ((9 + 3 * 3) * 4 > 7 * 9) ∧
  ((918 + 31 * 31) = 1879 ∧ 1879 * 32 > 63 * 918) ∧
  ((3402 + 63 * 63) * 6 = 13 * 3402 ∧ 13 * 64 > 127 * 6)
def stmt_t5a : Prop :=
  (∀ x a : Nat, x < 3 → a < 3 →
    ((((((x + a) % 3 : Nat) : Int) - (x : Int)) -
      ((a : Int) + 3 * (a : Int) * (x : Int) * (x : Int) +
       3 * (a : Int) * ((a : Int) + 1) * (x : Int))) % 9 = 0)) ∧
  (∀ x y z a b c : Int,
    (3 * ((x + a) * (x + a) * (y + b) - x * x * y) =
      3 * (b * x * x + 2 * a * x * y) +
      3 * (2 * a * b * x + a * a * y) +
      3 * (a * a * b)) ∧
    (6 * ((x + a) * (y + b) * (z + c) - x * y * z) =
      6 * (c * x * y + b * x * z + a * y * z) +
      6 * (b * c * x + a * c * y + a * b * z) +
      6 * (a * b * c)))
def stmt_t5b : Prop :=
  ∀ (D : Nat), 0 < D → ∀ (χ : Nat → Zeta9) (shift : Nat → Nat → Nat),
    (∀ y, y < D →
      sumZ9 D (fun x => Zeta9.mul (χ x) (Zeta9.conjExact (χ y))) =
      sumZ9 D (fun h => Zeta9.mul (χ (shift h y)) (Zeta9.conjExact (χ y)))) →
    (sumZ9 D (fun y => Zeta9.mul (χ (shift 0 y)) (Zeta9.conjExact (χ y))) = Zeta9.ofInt D) →
    (∀ h, 0 < h → h < D →
      sumZ9 D (fun y => Zeta9.mul (χ (shift h y)) (Zeta9.conjExact (χ y))) = Zeta9.zero) →
    Zeta9.normSq (sumZ9 D χ) = Zeta9.ofInt D
def stmt_t5c : Prop :=
  w3SpectrumCounts 1 gChar3_n1 = (1, 2, 6, 0) ∧
  w3SpectrumCounts 2 gChar3_n2 = (1, 8, 72, 0) ∧
  w3SpectrumCounts 3 gChar3_n3 = (1, 26, 702, 0) ∧
  w5_n1SpectrumCounts = (1, 4, 20, 0) ∧
  w5_n2SpectrumCounts = (1, 24, 600, 0)
def stmt_t5d : Prop :=
  ∀ (D s c σ q : Int),
    D * (s * s) = q * q → c * c + σ * σ = q * q →
    let N := 2 * (q * q) + 2 * (s * c)
    D * (N * (q * q) - (s * s * (σ * σ) + (q * q + s * c) * (q * q + s * c))) =
      (D - 1) * (q * q * q * q)
def stmt_all_weyl_magic_theorems : Prop :=
  stmt_t1a ∧ stmt_t1b ∧ stmt_t1c ∧ stmt_t1d ∧
  stmt_t2a ∧ stmt_t2b ∧ stmt_t2c ∧ stmt_t2d ∧ stmt_t2e ∧
  stmt_t3a ∧ stmt_t3b ∧ stmt_t3c ∧ stmt_t3d ∧ stmt_t3e ∧
  stmt_t4a ∧ stmt_t4b ∧ stmt_t4c ∧ stmt_t4d ∧
  stmt_t5a ∧ stmt_t5b ∧ stmt_t5c ∧ stmt_t5d
end
end WeylMagic.Spec
namespace WeylMagic.Palomar
@[expose] public section
theorem prove_t1a : WeylMagic.Spec.stmt_t1a := sorry
theorem prove_t1b : WeylMagic.Spec.stmt_t1b := sorry
theorem prove_t1c : WeylMagic.Spec.stmt_t1c := sorry
theorem prove_t1d : WeylMagic.Spec.stmt_t1d := sorry
theorem prove_t2a : WeylMagic.Spec.stmt_t2a := sorry
theorem prove_t2b : WeylMagic.Spec.stmt_t2b := sorry
theorem prove_t2c : WeylMagic.Spec.stmt_t2c := sorry
theorem prove_t2d : WeylMagic.Spec.stmt_t2d := sorry
theorem prove_t2e : WeylMagic.Spec.stmt_t2e := sorry
theorem prove_t3a : WeylMagic.Spec.stmt_t3a := sorry
theorem prove_t3b : WeylMagic.Spec.stmt_t3b := sorry
theorem prove_t3c : WeylMagic.Spec.stmt_t3c := sorry
theorem prove_t3d : WeylMagic.Spec.stmt_t3d := sorry
theorem prove_t3e : WeylMagic.Spec.stmt_t3e := sorry
theorem prove_t4a : WeylMagic.Spec.stmt_t4a := sorry
theorem prove_t4b : WeylMagic.Spec.stmt_t4b := sorry
theorem prove_t4c : WeylMagic.Spec.stmt_t4c := sorry
theorem prove_t4d : WeylMagic.Spec.stmt_t4d := sorry
theorem prove_t5a : WeylMagic.Spec.stmt_t5a := sorry
theorem prove_t5b : WeylMagic.Spec.stmt_t5b := sorry
theorem prove_t5c : WeylMagic.Spec.stmt_t5c := sorry
theorem prove_t5d : WeylMagic.Spec.stmt_t5d := sorry
theorem prove_all_weyl_magic_theorems : WeylMagic.Spec.stmt_all_weyl_magic_theorems := sorry
end
end WeylMagic.Palomar
