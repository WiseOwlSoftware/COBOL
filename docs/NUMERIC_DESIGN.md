# WiseOwl COBOL — Numeric Model (native scaled-integer) (deep-dive design)

> **Status: LIVE / authoritative subsystem design** for the WiseOwl COBOL rewrite (COBOL -> idiomatic
> typed-native C# via Roslyn; no byte substrate). The condensed cross-referenced view is
> `docs/DESIGN.md` §6; THIS is the full design (decisions + rationale + C# mapping + hard
> problems + edge cases). The locked invariants and cross-cutting consistency live in the SSOT.

## Summary

Decision-complete design for WiseOwl COBOL's native scaled-integer numeric model. SUBSTRATE (owner-locked, documented + hardened): every fixed-point datum is a native integer holding its UNSCALED value (all digits; decimal point = compile-time scale metadata). Storage CLR type by capacity: PIC ≤18 digits → `long`; 19–38 digits → `Int128` (value type); COMP-1/COMP-2 → `float`/`double`; COMP-5 / BINARY-CHAR family → `long`/`Int128` by digit tier, bounded to the native two's-complement byte width by binary-wrap. NO `decimal`, NO `BigInteger`.

THE CENTRAL HARDENING: the runtime's value engine (`src/WiseOwl.Cobol.Runtime/Numeric/CobolNum.cs`) is Int128-monomorphic, NOT long — a long-only engine would silently overflow real COMPUTE (e.g. `COMPUTE c = a * b` on two PIC 9(18) = 36 digits). The single intermediate carrier is an Int128 value + its compile-time scale (conceptually `CobolInt(Int128 Unscaled, int Scale)`). Storage stays the narrow native type; every operand widens long→Int128 at op entry, scales-align, computes in Int128, and a single `TryStore` rescales/rounds/truncates/bounds-checks back into the receiver's storage type. A product whose digit bound passes the Int128 lane, and a sum or difference whose alignment alone passes it, take the exact wide form (`CobolExact`), which leaves it only when the value does; the size error condition is for a value outside the range where it lands (DOC-A.1-179).

INTERMEDIATE PRECISION (ISO §2023:8.8.1, mined from the proven legacy `decimal` path): arithmetic operates on the algebraic VALUE (§2023:8.8.1.2). Per-operator result scale: ADD/SUBTRACT → max(scales); MULTIPLY → sum(scales); DIVIDE/COMPUTE-division → a guard scale = max(receiver-scales, operand-scales) + DIV_GUARD_DIGITS (DIV_GUARD_DIGITS=14, reproducing the legacy decimal accumulator's ~28-sig-digit headroom — the one policy `decimal` auto-picked that I must make explicit). EXPONENTIATION: native = **EXACT for an integer exponent while the value fits the 256-bit wide form (77 digits), and exact on the arbitrary-precision `CobolBig` past it (|value| < 10^6145), reduced once to 34 digits by round-to-odd where lowered** (⚖ OWNER DECISION, not a double approximation past `Int128`: `NumericRenderer.Power` — `CobolWide.Pow` for a literal exponent whose bound fits, else `CobolExact.Pow`, an Int128 landing that cannot hold the value raising EC-SIZE-OVERFLOW; see D19); standard modes = `CobolDec.Pow` per §2023:8.8.1.5.4 (integer powers by repeated SDIDI multiply — r2a–d exactly). Statement-arithmetic enforces the composite-of-operands limit (31 digits; 18 at --std 85, §1985:VI.6.4.4 SR2) (§2023:14.7.7 SR2, p595); COMPUTE expressions have NO composite limit (§2023:8.8.1.2 GR7) — Int128 is the cap, SIZE ERROR past ~38 digits. Default mode = NATIVE arithmetic (§2023:8.8.1.3, implementor-defined = Int128 fixed-point); STANDARD (2002) / STANDARD-DECIMAL (2014, decimal128) are implemented via the `CobolDec` SDIDI, and STANDARD-BINARY is documented-unsupported (spec-obsolete).

ALL USAGES with capacity/truncation: DISPLAY/COMP/COMP-4/BINARY → DigitCount discipline (PIC 99 COMP holds 0–99 not 0–32767); COMP-3/PACKED → 2n−1 packed-digit capacity; COMP-5/BINARY-CHAR…DOUBLE → native two's-complement width (PIC S9(4) COMP-5 = −32768..32767, PIC 9(4) COMP-5 = 0..65535); COMP-1/COMP-2 → IEEE, bypass the scaled engine. The 8 ROUNDED modes are the `CobolRounding` enum; `Store` is the no-SIZE-ERROR (silent-truncation) branch and `TryStore` (bool, receiver-unchanged-on-overflow, PROHIBITED-inexact → SIZE ERROR) is the ON SIZE ERROR branch.

NUMERIC-EDITED formatting: PORT the proven two-pass legacy `PicRuntime.FormatByEditPattern`/`FormatNumericEdited` verbatim (Z * $ + - CR DB B 0 / . , fixed+floating insertion, asterisk fill, BLANK WHEN ZERO, full-field-blank) into a `CobolEdit.Format(CobolInt, EditPattern, env)` runtime helper; the receiver field is a C# `string`. SIGN OVERPUNCH — TWO ORTHOGONAL AXES (D5): `SignKind` is the POSITION (`NumericSign` ∈ {LeadingOverpunch, TrailingOverpunch[default], LeadingSeparate('+'/'-'), TrailingSeparate, BinaryMinus}) and `SignEncoding` is the CHARACTER SET a fused sign uses (`SignEncoding` ∈ {Ibm[default], Ascii}, the compile option `--sign-encoding`, kb/Work PB803). Both conventions' tables live once in `ZonedSign` — `ibm` positive 0→'{',1→'A'…9→'I' / negative 0→'}',1→'J'…9→'R' (NIST-exact against the legacy); `ascii` positive = the plain digits / negative 0→'p'…9→'y'. The VALID SIGN SET the NUMERIC class condition tests is derived from those same tables, never written a second time. P scaling, mixed float/fixed, IS NUMERIC, comparison scale-align, MOVE rescale all specified below.

## Decisions

### D1. Runtime value engine is Int128-monomorphic via a `readonly record struct CobolInt(Int128 Unscaled, int Scale)`; storage stays the narrow native type (long/Int128/native-int/float/double).

**Rationale.** Native `long` overflows real COMPUTE: a long-only engine caps Pow10 at 10^18 and does `num *= Pow10(exp)` / `Rescale` on `long`, so `COMPUTE c = a*b` with two PIC 9(18) operands (36 digits) silently overflows. Int128 holds 38 digits — covers every legal COBOL fixed-point picture (max 31 digits ISO §2023:8.3.3.3.2, 38 in some 2002 profiles) AND their sum/product intermediates within the 31-digit composite limit. Int128 is a hardware-adjacent value type (two longs, no GC, no allocation) — orders cheaper than BigInteger and exactly the 'fixed-size Int128 escape hatch' the architecture names.

**Rejected alternatives.** (a) Keep long-only — REJECTED: silently wrong on common multiply/divide; the whole point of the rewrite is correctness. (b) decimal/BigInteger intermediates — REJECTED: owner-locked out (decimal is software 96-bit/28-digit and can't even hold standard-decimal's 34; BigInteger allocates). (c) Generic `INumber<T>` arithmetic monomorphized per storage width — REJECTED: codegen + JIT-bloat complexity, unreadable generated C#, and storage-width-typed math reintroduces the very overflow we're eliminating. One Int128 path is the singular pattern.

> **Realization.** The engine is Int128-monomorphic, and the carrier is realized as **Int128-TYPED C# expressions
> + the COMPILE-TIME scale the renderer already owns (`NumX`, a node on a `ScaledCarrier` with its scale) + monomorphic `CobolNum` kernels taking
> `(Int128 value, int scale)`** — i.e. `CobolInt` with its `Scale` field resolved statically. Rationale: the
> renderer computes every scale at compile time and emits them as constants; a runtime `Scale` field would box
> static knowledge into per-value state and add construction ceremony to every generated expression for no
> semantic gain. The kernel surface (`Rescale`, `Store`, `TryStore`, `Divide`,
> `FormatDisplay*`, `ParseDisplay`, `DigitMagnitude`/`FromAlphanumeric`/`FromAlphanumericSending` — D25) IS this
> section's Align/Add/Sub/Mul/Div engine, in Int128.
> Every emitted operation forces wide math (`(Int128)(a) op (b)`); a ≤18-digit receiver stores through one
> width-aware `(long)` cast at the store site (`NumValue.Narrowed` — Int128 storage for 19+ digits uses the
> wide tier). A product whose operands' digit bounds may pass 38 digits is formed exactly instead (the 256-bit
> `CobolWide`, or past 77 digits the exact `CobolExact` carrier, which tries the VALUE on the wide form and leaves it only when the
> value does: the arbitrary-precision `CobolBig`), an operand of unknown bound being bounded by its
> `Int128` carrier (39 digits), so no product is ever a checked Int128 multiply.

### D2. DIVIDE/COMPUTE-division quotient is computed at an explicit guard scale = max(the receiver's fraction scale, the operands' PRECISION) + DIV_GUARD_DIGITS, DIV_GUARD_DIGITS = 14; the final per-receiver store rescales+rounds to the receiver's scale.

**Rationale.** The proven legacy lowerer (ArithmeticLowerer.LowerDivide) computes division into a `decimal` accumulator (≈28-29 significant digits) and only rescales to the receiver on the final IrMoveAccumulatedToTarget — so its division 'intermediate scale' is decimal's natural headroom, the ONE scale `decimal` auto-picked that Int128 forces me to make explicit. 14 guard digits past the deepest receiver/operand scale reproduces that headroom while staying inside Int128's 38 digits for realistic operand sizes; rounding then happens exactly once, at the receiver, honoring the ROUNDED mode (ISO §2023:14.7 — ROUNDED applies to the transfer into the resultant, NOTE 1 p595).

> **Realization.** `NumericRenderer.Divide` keeps the exact single-rounding path for the OUTERMOST division (no
> guard needed — `RoundDiv` rounds on the true integer remainder) and truncates the NESTED case at ONE working scale,
> `CobolNum.NestedQuotientScale(receiver scale, precision)`: the larger of the two plus
> `CobolNum.NestedQuotientGuardDigits` (14), one rule in the runtime that the compiler applies at compile time and
> `CobolDecWithPrecision` at run time. ⛔ **The guard is added to the operands' PRECISION, never to an intermediate's scale**
>: `NumX.FractionPrecision` is the fraction digits a value's operands carry — a field's or literal's
> scale, the larger for a sum, the sum for a product, unchanged by a negation — and a nested quotient's PRECISION is
> its operands', not its scale (which holds its guard digits). The first realization added the guard to
> `max(receiver, a.Scale, b.Scale)`, and since a nested quotient's scale already held 14 guard digits the next
> division added 14 more: the scale compounded 14, 28, 42 with depth until `COMPUTE R = A / B / B / B / B` (0.5)
> and `(A / B) * (A / B) * (A / B)` (64) left the Int128 carrier and ended the run unit with EC-SIZE-OVERFLOW; the
> clamp of the guard against the dividend's alignment headroom (exponent ≤ 20) bounded one step, never the sum.
> The quotient's LANE is decided from its digit bound — the dividend's integer digits (its digit bound less its
> scale; an operand of unknown bound is bounded by its `Int128`, 39 digits) plus the divisor's fraction digits plus
> the working scale — exactly as a product's is: within the carrier's 38 digits it is the scaled `Int128`
> quotient (whose dividend alignment that bound also proves fits); past it, while the bound fits 77 digits, the SAME
> truncated quotient on the exact 256-bit form (`CobolWide.DivTruncated`, for an exact wide operand too), because the
> lane is a representation and must not change the value (an intrinsic's value, of unknown
> bound, would take the SDIDI's round-to-odd and `FUNCTION INTEGER(X) / 7 * 7` would be 2.000000 beside `X / 7 * 7`'s 1.999999);
> past 77 digits by BOUND, the SAME truncated quotient on the run-time-scaled exact carrier (`CobolExact.DivTruncated`: the
> VALUE tried on the wide form, the arbitrary-precision form past it — a product of two intrinsic values,
> 39 + 39 digits, is not the SDIDI's); and beside an SDIDI-carried operand (a NUMVAL
> value — `CombineCore` routes a nested quotient with such an operand to `Divide`), the SAME truncated
> quotient on the SDIDI, held to its 34 significant digits by round-to-odd (`CobolDec.DivTruncatedToOdd`), so a
> quotient of at most 34 digits is exact there too (the SDIDI's own quotient of the exact value
> would make the product above it round back up, and `FUNCTION INTEGER(X) * FUNCTION INTEGER(Y) / 7 * 7` would be 2.000000).
> Every lane carries `NumX.Precision` (the SDIDI's scale is 0, so its products, sums and quotients state the operands'
> fraction digits explicitly), so the next quotient's working scale does not depend on the lane either. ⛔ **An SDIDI
> value's precision is the fraction digits it is WRITTEN or DECLARED at, never the placeholder 0 of its scale and never
> a count that depends on its value** (`CobolDec.FractionDigits`, the places the value
> is HELD at, `-Exp`): a floating-point literal's is its written scale, known at compile time (the significand's places
> less the exponent: `2.50E0` has the 2 of `2.50` and of a `PIC 9V99` item, `1.0E-15` the 16 of
> `0.0000000000000010`); a NUMVAL-family value's is its argument's written places, known only at run time
> (`NUMVAL ("2.50")` has 2, because the family lifts its argument EXACTLY at the parsed scale); and a value an
> operation formed, a function's returned value or a power formed on the SDIDI, has the places its result is held at
> (an exact sum or product keeps its operands', the larger or the sum, a ZERO operand's places and a zero result's
> included, since §2023:8.8.1.5.3 performs the operations as ISO/IEC 60559 5.4.1 does and its exact results, zero among them,
> take the preferred exponent: `0.000 + 2.5` is held at 3 places as `0.001 + 2.5` is, a zero quotient at the dividend's
> less the divisor's, `CobolDec.Zero`, `pb3538_zero_operand_precision`; an EXACT quotient or square root
> the same, at the preferred exponent and never padded to 34 digits: `6 / 3` and `SQRT (4)` are held at 0 places,
> `FUNCTION MEAN (1 2 3)` is 2 as the literal is, `DecUnscaled.ToPreferredExponent`,
> `pb3954_exact_quotient_places`; only a result the SDIDI rounded
> holds its 34 significant digits), also known only at run time (`NumX.RuntimePrecision`). So the NOTATION never changes the
> precision: `2.50`, `2.50E0`, `NUMVAL ("2.50")` and a `PIC 9V99` item all truncate a quotient at 16 places with no
> receiver. Counting the value's SIGNIFICANT fraction digits instead would drop the trailing zero, so
> `IF 2.50E0 / 3 * 1000000000000000 > 833333333333333` would be NOT GREATER where the `2.50` spelling is GREATER (
> `pb3538_written_precision`); the written scale still decides, as it does for a fixed-point operand and in
> GnuCOBOL's `cob_decimal`, so `2.5E0` and `2.5` truncate one place sooner than `2.50`. A binary64 approximation
> lifted to the SDIDI (a floating-math function's value, §2023:15.4.1) has no written
> scale: it is held at the places of its shortest round-trip decimal. A nested quotient over such a value, and every sum,
> difference, product and negation between it and that quotient, is then also spelled as a `CobolDecWithPrecision`
> (the value paired with its operands' precision, `NumX.WithPrecision`: an alternative spelling of the same
> evaluation, never a second one), whose `DivTruncatedToOdd` applies `NestedQuotientScale` to the carried precision and
> carries that precision, not the working scale, upward. Given 0, `IF FUNCTION NUMVAL ("0.000000000000001") / 2 > 0`
> and `IF 1.0E-15 / 2 > 0` were NOT GREATER (the quotient truncated at 14 places). The precision is bounded by the
> significand (a significand the SDIDI has rounded has at most 34 digits, so the places end at most 33 past the leading
> digit), never by a scale chosen without it, and it does not grow with depth (`pb3538_runtime_precision_quotients`,
> `pb3538_float_literal_precision`, `pb3538_written_precision`, `CobolDecWithPrecisionTests`). Only a
> final-transfer quotient over a wide operand and a floating-point edited resultant take the exact quotient of the
> operands' EXACT values, reduced to the SDIDI's 34 digits once by round-to-odd (`CobolExact.DivToOdd`:
> the dividend's own 34-digit image divided by its factor stored 999999999999998 for `A * A * A / (A * A)` of
> A = 999999999999999) and rounded once at the receiver. Depth therefore changes neither a nested quotient's
> precision nor its lane, and the only size errors left are a zero divisor and a VALUE outside the
> range where it lands. The truncating quotient with exact operations above it follows GnuCOBOL (`cob_decimal_div`
> truncates by `mpz_tdiv_q`; its products and sums are exact), so `2 / 7 * 7` into `S9(9)V9(6)` is 1.999999.
> REJECTED (measured): every nested quotient on the SDIDI by round-to-odd. It is bounded too, but it moves
> every nested division onto software decimal128 and the operations above it onto the SDIDI's 34-digit
> intermediate rounding, which changed the GnuCOBOL-aligned `2 / 7 * 7` to 2.000000 (pb60's ARITH2 leg, the one red
> of 18,125 conformance cases). The guard reproduces the legacy-decimal headroom the goldens encode.

**Rejected alternatives.** (a) Quotient at receiver scale directly (legacy IrPicDivide degenerate path) — REJECTED for the general case: rounds before the receiver knows its scale, loses guard digits, fails NIST division-rounding tests. (b) Unbounded rational/exact division — REJECTED: COBOL division is inherently lossy at a finite scale; exactness is undefined for non-terminating quotients. (c) decimal accumulator like legacy — REJECTED: locked out + caps at 28 digits anyway.

**ROUNDED phrase & size-error wiring.** The ROUNDED phrase (§2023:14.7.4) is wired per-receiver through `FixedPointStore.Store(value, scale, profile, mode)`; the eight modes resolve in the binder (no phrase → Truncation, MODE IS x → the named mode, bare ROUNDED → the program's DEFAULT ROUNDED mode from the OPTIONS paragraph — `OptionsModel.DefaultRounding`, resolved in `ArithmeticReceiverBinder.RoundingOf`, ISO §2023:11.9.6, NearestAwayFromZero when absent). For a **single (outermost) division feeding a receiver** — the DIVIDE statement and a COMPUTE whose working scale equals the receiver scale — the quotient is computed *directly at the receiver scale with the receiver's mode* via `CobolNum.Divide`→`RoundDiv`, which is **exact** because `RoundDiv` rounds on the true integer remainder (it sees all lost precision), so no guard digits are needed. A division **nested inside a larger expression** (where intermediate precision must survive further operations) uses the D2 guard-scale model (compute the quotient at `max(receiver scale, operands' precision)+DIV_GUARD_DIGITS` with truncation, then round once at the receiver), on the Int128 carrier while its digit bound fits and on the SDIDI otherwise. `TryStore` (D6) is emitted whenever an ON SIZE ERROR phrase is present — it returns false (receiver unchanged) on a high-order capacity overflow or a PROHIBITED-inexact rescale, so `ROUNDED MODE IS PROHIBITED` on an inexact result raises the size error (a division's PROHIBITED-inexactness is caught in `DivideOrThrow` from the exact remainder, since the division rounds at the receiver scale). Two-phase per §2023:14.7.7 GR4: a `try`/`catch (CobolSizeError | OverflowException)` wraps the per-receiver stores; `DivideOrThrow` (zero divisor) and `AddChecked`/`SubChecked` (intermediate overflow, §2023:14.7.5 case 5) are emitted ONLY in that checked context, so a statement WITHOUT the phrase keeps the unchecked `Divide`/`+`/`Store` path. **SEVERAL resultants:** operands that are identified and evaluated ONCE render for the receiver SET, `ReceiverContext.OfSet` (the widest scale and integer part, binary64 only when EVERY receiver is float, and `FloatEdited` when ANY is — the one rule, replacing five hand-written copies in `ArithmeticEmitter`), and a PRODUCT or QUOTIENT at the root of a multi-receiver `COMPUTE` is each receiver's own final transfer, so it renders PER receiver (`Combine(…, RcvFor(r), outermost: true)`, as `MULTIPLY`/`DIVIDE … GIVING` always did) rather than once at the widest scale plus guard digits — the once-rendered quotient made a NEAREST-EVEN tie of `0.125000…001` look exact (stored `.12`, `.13` owed), let a PROHIBITED tail past the 14th guard digit through, and cut `1 / 3E24` to `+0.00E+00` for a floating-point edited receiver. A division NESTED under a set that holds a floating-point edited resultant forms on the SDIDI by round-to-odd for the same reason (`NumericRenderer.Divide`).

### D3. Default arithmetic mode = NATIVE (§2023:8.8.1.3); the Int128 fixed-point engine IS the documented implementor-defined native technique. ARITHMETIC IS STANDARD-DECIMAL is implemented (the SDIDI via `CobolDec`); STANDARD-BINARY is documented-unsupported (spec-obsolete).

> **Arithmetic modes (per edition, end to end):**
> - **NATIVE** (the default): the documented implementor-defined technique IS the exact Int128 fixed-point engine
>   (D1/D2) — per §2023:8.8.1.3 fully conformant.
> - **STANDARD-DECIMAL — implemented** (`WiseOwl.Cobol.Runtime/Values/Numeric/CobolDec.cs`): the SDIDI (§2023:8.8.1.5.2)
>   as `readonly record struct CobolDec(Int128 Sig, int Exp)` — every operation computes EXACTLY (a 256-bit
>   hi:lo-UInt128 scratch for products/quotients; shift-subtract 256÷128 division, clarity-first until profiled)
>   and rounds ONCE per op to 34 significant digits with the INTERMEDIATE ROUNDING mode (§2023:11.9.11: default
>   NEAREST-AWAY-FROM-ZERO; NEAREST-EVEN; TRUNCATION; PROHIBITED ⇒ EC-SIZE-TRUNCATION, surfaced as the size
>   error until the EC model), then range-checks at the decimal128 bounds (§2023:8.8.1.5.2 GR2 — adjusted exponent
>   > +6144 ⇒ EC-SIZE-OVERFLOW; below the 10⁻⁶¹⁷⁶ subnormal quantum the value re-rounds onto it, and a nonzero
>   value that rounds to zero there ⇒ EC-SIZE-UNDERFLOW; the ONE `Clamp` in the `Round34Wide` funnel).
>   Fixed-point operands lift EXACTLY (≤31 digits ≤ 34); a FLOAT DATA ITEM converts via
>   `CobolDec.FromBinary64(d, mode)` — the §2023:8.8.1.5.1 implementor-defined conversion, defined as the binary64's
>   EXACT algebraic value (a double is always a terminating decimal) rounded ONCE to 34 digits under the
>   INTERMEDIATE ROUNDING mode, because §2023:8.8.1.5.2 GR1 rounds "the operand value [that] cannot be expressed
>   exactly in an SDIDI" by 11.9.11: a COMP-2 holding 0.1 enters as
>   0.1000000000000000055511151231257827, not 0.1, and under PROHIBITED an inexact one raises
>   EC-SIZE-TRUNCATION; an infinity ⇒ the decimal128 infinity (`CobolDec.SdidiInfinity`), over which an invalid operation is EC-DATA-INCOMPATIBLE, a signaling NaN ⇒ the invalid-operation EC-DATA-INCOMPATIBLE and a quiet one the quiet NaN `CobolDec.NaN` (D-FLOAT-TO-SDIDI). The
>   same value enters whether an operator stands beside it or not, so `COMPUTE D = F` and `COMPUTE D = F + 0` store one value (a MOVE of a FLOAT-SHORT or FLOAT-LONG item is no arithmetic and converts by D-FLOAT-TO-FIXED); a float item that is the WHOLE
>   expression is converted at the store (`NumericStoreEmitter.StoreArith`), an operand beside an operator at
>   `DecOperand`. An engine-produced APPROXIMATION (a floating-math function's returned value, a function of approximations only, a non-integer power) is
>   not a data item: it enters through `CobolDec.FromApproximation`, its SHORTEST round-trip decimal (at most 17
>   digits; what a reader of `FUNCTION SIN (1)` expects), and it LANDS into a fixed-point receiver by the same value
>   (`FloatKind.Approximation`, `NumericResults.FromDouble`; the `FloatKind` of `Binary64Carrier` chooses it at every emitted
>   landing) while a float item lands as its usage says (`FloatKind`, D16), and so does a value a function derives from a float ITEM's content
>   (ABS, MAX, MIN, an odd MEDIAN, INTEGER, INTEGER-PART, FRACTION-PART, REM, SUM, MEAN, RANGE, MIDRANGE: `IntrinsicCarrierRules.Binary64ResultIsApproximation`,
>   asked by `FunctionValueLane.Of` and `Binary64FunctionRenderer.RenderFloat`). The renderer routes `Combine`/`Power`/comparisons through
>   `CobolDec` when the mode is in effect (`SdidiCarrier`; the mode branch runs BEFORE the D16 float branch);
>   **exponentiation** is `CobolDec.Pow` (§2023:8.8.1.5.4: integer exponents by square-and-multiply over `Mul` —
>   exactly r2a–r2d for 1–4, the r2e implementor-defined form beyond, r3's `1/(b**|e|)` for negatives, the
>   §2023:8.8.1.2 GR6 / r4 EC-SIZE-EXPONENTIATION legs; a non-integer exponent is the r2e double approximation
>   converted through `FromApproximation`). The receiver's ROUNDED applies only at the final transfer via the
>   `FixedPointStore.Store/TryStore(CobolDec, …)` overloads (§2023:14.7 NOTE 1). The final transfer has an UNCHECKED and a
>   CHECKED form: `CobolDec.ToUnscaled` (MOVE / no-phrase store) keeps only the low-order
>   digits of a magnitude past the Int128 carrier — the same high-order truncation the store then applies —
>   while `ToUnscaledChecked` (ridden by `TryStore(CobolDec)` and the emitter's checked numeric-edited
>   transfer) raises `CobolSizeError` EC-SIZE-TRUNCATION for it (§2023:14.7.5 case 3 / no-phrase rule 4), so
>   `10 ** 100 ON SIZE ERROR` fires and leaves the receiver unchanged. Every PROHIBITED raise carries its
>   level-3 name — EC-SIZE-TRUNCATION per §2023:14.7.4.3 GR7 (the transfer) and §2023:11.9.11.2 GR3d (the intermediate) —
>   so an EXCEPTION-STATUS / USE / PERFORM-WHEN selection sees the right condition. An Int128 significand represents every
>   decimal128 value's 34-digit significand exactly; only the rejection of `decimal` (96-bit/28-digit) stands.
> - **Intrinsic functions under the standard modes (§2023:15.4.1 r1):** a function WITH an equivalent arithmetic
>   expression must return exactly the SDIDI-evaluated EAE value. The exact-Int128 family (MAX/MIN/
>   RANGE/SUM/MEDIAN/MIDRANGE/ABS/SIGN/INTEGER…) satisfies it **for an argument list that is entirely
>   fixed-point** — every EAE step is exact in both engines
>   (the remarks of `NumericFunctions`; the one recorded residue: an exact result
>   past 34 digits — FACTORIAL 31–33, a >34-digit SUM chain — keeps MORE precision than the per-op-rounded
>   SDIDI would). MOD and REM are not of that family: their expression rounds a quotient and a product, so
>   `ModDec` and `RemDec` evaluate it operation by operation for integers as for fractions (MOD (10^37, 7) is 0, not the
>   integer remainder 3). ⛔ **The word "satisfies" holds only while the argument's lift is EXACT (D27):**
>   for ABS / SIGN / INTEGER-PART / FRACTION-PART — the unary functions with an equivalent arithmetic expression — an
>   argument whose digit bound is past the SDIDI's 34 (a 16-byte binary container, an unknown bound) is ROUNDED by
>   §2023:8.8.1.5.2 GR1, so those calls take the SDIDI body; INTEGER and the selection functions have no expression and stay exact.
>   ⛔ **"ALREADY SATISFIES IT", UNQUALIFIED, IS FALSE IN THREE MEASURED WAYS.**
>   The claim, unqualified, is what
>   made the family look reviewed:
>   · **A `Dec`-carried argument did not COMPILE.** `NumX` has settled carriers — exact scaled `Int128`, the
>     `CobolDec` SDIDI, binary64 — and `IntrinsicRenderer` handled two, so a §2023:15.3 type-10 arithmetic-expression
>     argument (legal at 2014/2023) reached `MaxScaled(params Int128[])` as a raw `CobolDec` and Roslyn reported
>     `CS1503` on conforming source. **Now landed at the ONE choke point, `FunctionNumericArguments.Arg`**, through the
>     same `WorkingScale(floor)` discipline the NUMVAL and float families use.
>   · **A float argument still demotes the whole list to binary64** — ✅ **CLOSED IN TWO STAGES**: the
>     mode-before-float ordering is at the ONE landing, and **the Dec-carrier body
>     itself** — the `…Dec` bodies, dispatched by `DecimalFunctionRenderer.RenderDec`: under a standard mode a
>     Dec/float-bearing argument list evaluates its §2023:15.4.1 r1 equivalent arithmetic expression ON the SDIDI
>     (arguments lifted exactly per §2023:8.8.1.5.1/.2 r1, NEVER quantized) and lands at the receiver once. An
>     all-fixed-point list stays on the exact Int128 family (the documented equivalence above). The same change
>     removed the COBOL0899 stage: ANNUITY / PRESENT-VALUE / VARIANCE / STANDARD-DEVIATION now evaluate
>     their inexact-division EAEs in SDIDI form (STANDARD-DEVIATION's root is the §2023:15.4.1-last-¶ prose
>     approximation, converted in per §2023:8.8.1.5.1), and the prose family's binary64 results CONVERT in
>     (`CobolDec.FromApproximation`) instead of truncating to unscaled at a receiver-derived working scale. Covered by
>     `pb56_dec_carrier_intrinsics` (golden) + `CobolIntrinsicsDecTests` (bodies + the exact-carrier agreement
>     theory).
>   · **MEDIAN and MIDRANGE wrapped on the EXACT path**, at one fifth the magnitude of MAX/MIN/SUM/RANGE,
>     because returning at scale common+1 spends a decimal digit of carrier headroom that its siblings do not.
>     **Now `EC-SIZE-OVERFLOW`** per the substrate paragraph's escape-boundary policy, which the code had simply
>     never implemented (`NumericResults.ExactMul`).
>   · **SUM and RANGE wrapped the same way and were NOT reached by that pass**: `SumScaled` was
>     `Int128 s = 0; foreach (var x in xs) s += x;` and `RangeScaled` was `MaxScaled(xs) - MinScaled(xs)`, both
>     in an unchecked context, while the per-argument `RescaleEscape` bounds each ALIGNED ARGUMENT and says
>     nothing about their sum. The helpers are now named for the OPERATION they guard — `ExactAdd` / `ExactSub` /
>     `ExactMul` over the one `SizeEscape` — rather than for MEDIAN's halving, which is what made them look
>     inapplicable to their siblings.
>   MEAN's one inexact division evaluates in SDIDI form in EVERY mode (IntrinsicRenderer; native arithmetic too,
  `ValueShape.Mean`, so the quotient is never cut at a receiver's scale), making the spec's
>   §2023:15.4.1 RV1 relation (its NOTE 2) `FUNCTION MEAN(a b c) = (a+b+c)/3` TRUE. The prose-approximation family (SQRT/trig/
>   log/E/PI) has no EAE, so its VALUE is implementor-defined in every mode (§2023:15.4.1 last ¶) — but never its
>   CONTAINER: under a standard mode the returned value **is itself contained in an SDIDI** (§2023:15.4.1: "the
>   returned value for numeric and integer functions is contained in a temporary standard data item in the
>   intermediate form defined for the arithmetic mode in effect"; §2023:8.8.1.5.1 makes the mode "a method of
>   evaluating an arithmetic expression, an arithmetic statement, the SUM clause, **and certain integer and
>   numeric functions as specified in 15.4.1**"), the binary64 approximation entering it through the §2023:8.8.1.5.1
>   conversion. ⛔ **A reading "converting into expressions per
>   §2023:8.8.1.5.2 GR1" describes only the OPERAND case and lets the container rule be read as
>   receiver-conditional.** `Binary64FunctionRenderer.RenderFloat` had duly tested the receiver SHAPE first, so under
>   `ARITHMETIC IS STANDARD-DECIMAL` (and 2002's plain `STANDARD`) the SDIDI arm was unreachable for every
>   receiver-less or float-receiver reference and the raw binary64 escaped into the item-92 text, MOVE-source,
>   float-receiver and relation channels: `DISPLAY FUNCTION SIN(1E-20)` printed `1E-20` where the SDIDI's text
>   is `0.00000000000000000001`, and `MOVE FUNCTION TAN(a)` / `COMPUTE r = FUNCTION TAN(a)` returned
>   16331239353195368.96 and 16331239353195370.00 for ONE call — which §2023:15.4.1's "the returned value is the same
>   for all instances of a given function within a single execution of the runtime element" forbids outright.
>   **The mode-before-D16 ordering stated above therefore binds `RenderFloat` exactly as it binds
>   `CombineCore`, `Power` and `Landed`**; the residue it governs is the family with neither an EAE nor a
>   `RenderDec` body — ACOS/ASIN/ATAN/COS/SIN/TAN/LOG/LOG10/RANDOM. Covered by `pb253_prose_float_standard_container`
>   (2002) and `pb253_prose_float_sdidi_container` (2014 + 2023).
>   (ANNUITY / PRESENT-VALUE / VARIANCE / STANDARD-DEVIATION are evaluated on the SDIDI under the standard
>   modes; none is refused as COBOL0899.)
>   **The NUMVAL family under the standard modes (RV-15.67.4-1a / RV-15.69.4-3):** NUMVAL /
>   NUMVAL-C / NUMVAL-F have no EAE, but their returned value is FIXED by their own rules — §2023:15.67.4 RV1 and
>   §2023:15.68.4 RV1 "the numeric value represented by argument-1", and §2023:15.69.4 RV3 says it outright for NUMVAL-F
>   under standard-decimal (r2 grants NATIVE and standard-binary the approximation) — and §2023:15.4.1 places it in
>   an SDIDI temporary. So the standard-mode value is the ONE positional scan's (sign, unscaled, frac[, exp])
>   lifted to `CobolDec` EXACTLY at the parsed scale (`NumvalFunctions.NumvalDec` / `NumvalCDec` / `NumvalFDec`
>   — projections of the same `NvScan`/`NvfScan` the native twins and the TEST- validators ride, sharing the
>   native twins' reject projections), dispatched by `DecimalFunctionRenderer.RenderDec`'s NUMVAL arm, which routes
>   UNCONDITIONALLY under the standard modes (the argument is a string — no carrier question arises). No working
>   scale, no receiver, no ≥6/≥9 floor: `NUMVAL("1.2345678")` is 1.2345678 in every channel, a 34-digit argument
>   (legal under the standard-mode digit cap) is exact, and NUMVAL-F's E-exponent lifts through
>   `CobolDec.FromParsed` — the ONE §2023:8.8.1.5.2 GR2 range check every SDIDI result gets (`1E+9999` ⇒
>   EC-SIZE-OVERFLOW). ⛔ **The NATIVE-mode value is the same SDIDI** (for NUMVAL / NUMVAL-C;
>   for NUMVAL-F, whose §2023:15.69.4 RV2 approximation the implementor resolves to r3's exact value so that no
>   receiver shape, channel or mode changes it; `ValueShape.Parse` is the ONE fact, asked by
>   `FunctionCarrierLaw.DecidedByFunction`). There is no scaled-`Int128` projection of the family left.
>   Covered by `pb60_numval_standard_decimal`, `pb3839_numval_f_one_value` + the NUMVAL tests in
>   `CobolIntrinsicsDecTests` (incl. the one-projection theory on the shared fixed-point domain).
> - **The RW SUM clause (§2023:8.8.1.5.1 names it):** documented-equivalence consumption at the ReportWriterEmitter
>   chokepoint — each §2023:13.18.54.4 GR3 accumulation is one ≤32-digit fixed-point addition, exact and digit-identical
>   in both engines; no routing needed.
> - **STANDARD-BINARY — documented-unsupported** (COBOL0806 at every edition that has it): spec-obsolete
>   (§2023:8.8.1.4.1 NOTE 1); a binary128 SDIDI has no exact .NET carrier; revisit only if the spec retains it. Its
>   2014 introduction edge is the pass's `arithmetic-standard-binary-2014` row (0900 below 2014; pending —
>   no compiling cell).
> - **Plain `ARITHMETIC IS STANDARD`** (the 2002 mode — the 2002 OPTIONS paragraph's NATIVE|STANDARD clause):
>   obsolete 2014, dropped by ISO 2023 (Annex E.2 item 21; §2023:8.8.1.2 names only the three). Implemented on the
>   same CobolDec decimal carrier but NOT the SDIDI's model: its standard intermediate data item
>   holds 32 digits in the range 10^-999 to 10^1000 - 10^968 (§2002:8.8.1.3.1.1, §2014:8.8.1.3.1.1), so the emitter
>   runs the engine's operations at TRUNCATION and cuts every operation result with `CobolDec.ToSidi` (32 digits,
>   EC-SIZE-OVERFLOW / EC-SIZE-UNDERFLOW outside the range; `NumericRenderer.StandardIntermediate`); an integer power
>   develops one standard intermediate per multiplication (`CobolDec.PowStandard`, `MulStep`; §2002:8.8.1.3.6). It
>   rounds to 31 digits with `CobolDec.ToSidiRounded` in §2002:8.8.1.3.1.3's three situations: a comparison and a sign
>   condition (`NumericRenderer.SidiRoundedNode`), a move to a resultant without ROUNDED (`SidiAtTransfer`, which asks whether
>   the phrase is WRITTEN, `Receiver.Rounded` carried as `ReceiverContext.Rounded`, never its mode: ROUNDED MODE IS TRUNCATION
>   and a bare ROUNDED under DEFAULT ROUNDED MODE IS TRUNCATION are written phrases; reached by
>   every final transfer: COMPUTE, the in-place statements, the GIVING forms through `ArithmeticEmitter.EmitGiving`'s
>   per-receiver `Settle`, a report's SUM accumulation, and a SOURCE expression's implicit COMPUTE through `SidiMovedUnrounded`), and a function argument with no equivalent arithmetic expression
>   (`FunctionNumericArguments.StandardArgument` over `IntrinsicCarrierRules.RoundsStandardArgument`: the functions with one,
>   SQRT, and MAX / MIN / ORD-MAX / ORD-MIN, whose arguments are compared, keep all 32 digits, and INTEGER keeps them at
>   2002 alone, `DialectBehavior.IntegerArgumentRoundedUnderStandardArithmetic`, VCR row 7.81). INTERMEDIATE ROUNDING IS
>   PROHIBITED (2014) rounds nothing at 31 digits (`ToSidiRounded` returns the value unchanged) and makes an inexact
>   result EC-SIZE-TRUNCATION; INTERMEDIATE ROUNDING IS TRUNCATION (2014) rounds to 31 digits as 2002 does, NEAREST-AWAY-FROM-ZERO
>   whatever the DEFAULT ROUNDED clause says (§2014:8.8.1.3.1.3.4, §2014:11.9.5.2 GR1; `SidiRoundingOf`), and it is the phrase implied when
>   none is written (determination D-STANDARD-INTERMEDIATE-ROUNDING). A numeric function's returned value is a standard intermediate data item
>   (§2002:15.3.1; `NumericRenderer.FunctionValue`), and a function with an equivalent arithmetic expression evaluates it
>   in the 32-digit model: every decimal body (the `…Dec` bodies of the function families) takes a `DecArithmetic`, the ONE parameter that
>   is either the SDIDI (`DecArithmetic.Sdidi`, 34 digits, per-operation rounding) or the standard intermediate data
>   item (`DecArithmetic.Standard`, each operation cut by `ToSidi`), and `DecimalFunctionRenderer.RenderDec` takes every such
>   call under ARITHMETIC IS STANDARD (the exact family's digit-identity with the SDIDI is a 34-digit one). FUNCTION PI
>   and FUNCTION E are their equivalent expressions' 32-digit constants, EXP is `E ** argument-1` over that E, SQRT is the
>   exact root truncated to 32 digits (§2002:15.68.3 RV2), and MOD and REM are their expressions there as under STANDARD-DECIMAL.
>   The FUNCTION INTEGER that MOD's, REM's (through INTEGER-PART), INTEGER-PART's and FRACTION-PART's expressions name is
>   `DecArithmetic.Integer` / `IntegerPart`: at 2014 its argument is rounded to 31 digits as a written INTEGER argument is
>   (`DecArithmetic.Standard`'s second parameter, from `NumericRenderer.DecArithmetic`), so INTEGER-PART
>   (1 / 3 * 3) is 1 there and 0 at 2002.
>   The compile-time 2002 mode (`CompileTimeArithmetic.Standard2002`) calls the same `ToSidi` (one spelling of the model).
>   **Native arithmetic stays in force for an operation with a native operand**: "When a data item
>   described with a usage of binary-char, binary-short, binary-long, binary-double, float-short, float-long, or
>   float-extended is an operand in an arithmetic expression, an arithmetic statement, the SUM clause, or certain integer
>   and numeric functions, the techniques used shall be those specified for native arithmetic" (§2002:8.8.1.3,
>   §2014:8.8.1.3). The operation set is one rule, `NativeArithmeticOperations` (the `>>FLAG-NATIVE-ARITHMETIC` detector
>   asks it too). The granularity is the OPERATION, as the rule speaks: an arithmetic statement is one operation, and so
>   is each arithmetic expression or numeric or integer function no enclosing operation covers
>   (`NativeArithmeticOperations.IsOwnOperation`). An operand is a data item however it is written: a data reference, an
>   object property, a user-defined function's function-identifier (whose temporary the RETURNING item describes, §2014:8.4.2.2.3 GR1) or
>   an inline method invocation, each read by `BinderContext.OperandItem`. Its subscripts and arguments are operands of the
>   reference or the activation, not of the operation. Each binds under the arithmetic its own operands put in force: the
>   expression binder and `IntrinsicBinder.BindIntrinsic` ask `BinderContext.OperationArithmetic` (`OmittedKeywordArithmetic` for an
>   intrinsic written without the word FUNCTION), push the answer around the bind and stamp it on the bound root
>   (`BoundExpr.NativeArithmeticOperation`), which `NumericRenderer` and `IntrinsicRenderer` push in turn
>   (`EmitContext.InOperationArithmetic`). `StatementBinder.BindStatement` also decides each statement as a whole
>   (`StatementUsesNativeArithmetic`: native when it has an operation and every one is native) and stamps it
>   (`BoundStatement.NativeArithmeticOperation`, scoped by `StatementEmitter.EmitStatement`), so what a statement decides
>   outside its operations agrees with them.
>   **A report SUM clause is one operation**: `ReportWriterBinder` asks `BinderContext.SumClauseArithmetic` over
>   the clause's addends (a rolled addend's SOURCE operand included), binds the addends under it and records it on
>   `ReportSumModel.NativeArithmetic`, which `ReportSumEmitter.SumAddition` pushes around the counter's ADD-consistent
>   addition, so a FLOAT-LONG addend sums in binary64 as the ADD statement does. Both phases read the model in force through `OptionsModel.InForce`: the
>   binder's `BinderContext.Options` and the emitter's `EmitContext.CurrentOptions`. In `IF FL > 1 AND D / 3 * 3 = 20`
>   the first relation's operation is native and the second's standard (EQ, as it is alone); a bound function keeps the
>   arithmetic it was bound under (`BoundIntrinsicCall.Arithmetic`), which the sending temporary reads.
>   **The comparison has an arithmetic of its own**: "If one or both of the operands of the comparison are data items for which
>   native arithmetic applies, the comparison shall be done by the rules for native arithmetic" (§2002:8.8.4.1.1.3,
>   §2014:8.8.4.1.1.3), so `FL = 0.1` compares binary64 values and `D / T * T = BL` does not round its left side to 31 digits.
>   `ConditionRenderer.NumericRelationalNode` pushes it, asking `NativeOperands.IsNativeOperand` of each side.
>   The
>   `arithmetic-standard-2002` dual-window row emits 0900 below 2002, the 0903 obsolete flag at 2014, and 0807
>   at 2023 (error strict / warning permissive).
> - **Edition gates:** the OPTIONS paragraph is 2002+ (COBOL0804, `options-paragraph-2002` — with ARITHMETIC
>   NATIVE|STANDARD); the 2014-only clauses each carry their own 0900 row (`options-default-rounded-2014`,
>   `options-intermediate-rounding-2014`, `options-float-binary/decimal-2014` (ENTRY-CONVENTION has no row: the
>   clause is 2002, and at 2002 COBOL is the entry-convention-name WiseOwl defines), `options-initialize-2014`,
>   and the STANDARD-BINARY/STANDARD-DECIMAL keyword rows); ROUNDED MODE IS is 2014+ (COBOL0803); the
>   composite-of-operands check is 18 digits at COBOL-85 (§1985:VI.6.4.4 SR2) and 31 from 2002 (§2023:14.7.7 SR2;
>   see the Edition gating section).

**Rationale.** §2023:8.8.1.3 lets the implementor define native arithmetic and it is the default when no ARITHMETIC clause is present — which is the entire NIST/conformance corpus. STANDARD-DECIMAL requires a decimal128 (34-digit, exp ±6144) decimal-floating type per §2023:8.8.1.5.2 / ISO 60559:2020 — modeled exactly by an Int128 significand (`CobolDec`), never .NET `decimal` (96-bit/28-digit). STANDARD-BINARY is marked obsolete by the spec itself (NOTE, §2023:8.8.1.4 / p9086). Native = Int128 fixed-point is fully conformant and reproduces the NIST-passing legacy behavior.

**Rejected alternatives.** (a) Implement STANDARD-DECIMAL via .NET `decimal`/`BigInteger` — REJECTED: the lock forbids both; STANDARD-DECIMAL is instead the exact Int128-significand SDIDI (`CobolDec`). (b) Claim full ISO arithmetic-mode conformance without the modes — REJECTED: would be an uncited spec-compat claim; NATIVE + STANDARD-DECIMAL is the honest, conformant surface.

### D4. Port the legacy two-pass NUMERIC-EDITED formatter (PicRuntime.FormatByEditPattern + FormatNumericEdited) verbatim into a value-level `CobolEdit.Format(CobolInt value, EditPattern pat, PicEnvironment env) → string`; the edited field's CLR storage is `string`.

**Rationale.** NUMERIC-EDITED is a famously fiddly subsystem (fixed vs floating $ + -, asterisk check-protect, BLANK WHEN ZERO, full-field-blank-on-zero, comma/B suppression inside floating zones, CR/DB, DECIMAL-POINT IS COMMA, CURRENCY SIGN). The legacy engine passes 364 NIST tests, so it is the proven PORTING SOURCE — re-deriving from scratch risks regressions the conformance corpus already covers. AUTHORITY NOTE (process rule #1): the ISO spec (§2023:13.18.40 PICTURE editing rules), not the legacy engine, defines correctness — validate the ported formatter clause-by-clause against the spec, resolve any legacy↔spec discrepancy to the SPEC (dialect-gated when the behavior is edition-varying), and treat NIST as a regression net that VERIFIES, never scopes. It needs no byte buffer: it produces a C# string directly, which is exactly the edited item's native representation (PicCategory.NumericEdited → `string`).

**Rejected alternatives.** (a) Rewrite the editor from the ISO §2023:14.9.x grammar — REJECTED: high regression risk against a battle-tested oracle; the task explicitly says mine the legacy for behavior. (b) Use .NET ToString format strings — REJECTED: cannot express floating insertion, check-protect, overpunch, or COBOL's zero-suppression rules. (c) Keep editing in a byte buffer — REJECTED: no byte substrate; the value→string transform is pure.

**⛔ THE SIMPLE INSERTION SYMBOLS ARE A SET, DEFINED ONCE.** §2023:13.18.40.5 GR3 names them — "the symbols 'B', '0', '/', ',' and, if literal=1 is specified, character-1 are used as the simple insertion editing symbols" — and rules 6 and 7 then spend that set again, in identical words: "Any of the simple insertion editing symbols embedded in this string or to the immediate right of this string are part of the string". `CobolEdit.SimpleInsertionSymbols` / `IsSimpleInsertionSymbol` / `TrySimpleInsertion` are that one definition and FOUR consumers read it: `Format`'s pass 1 (place the insertion character — rule 3's "the insertion character occupying the same character position in the edited item as the associated symbol occupies in character-string-1"), `Format`'s pass 2 (a member of a zero-suppression string takes the replacement character), `FindFloatingPlacement` (a member of a floating string is a landing position for the floating character, rule 6 a) and `FormatAlphanumeric` (Table 7 gives category alphanumeric-edited simple insertion and nothing else). While each site spelled the set out for itself two copies had drifted to the pair `{',', 'B'}`, so `PIC ZZ/ZZ` MOVE 12 rendered `  /12` and `PIC ++/++9` MOVE 5 rendered ` +/  5`. Two properties are load-bearing beside the set itself:

- **Membership is EMBEDDED or to the immediate RIGHT, never LEFT.** Table 10 admits `B 0 /` and `,` before a `Z`, and such a symbol is *not* part of the string: `PIC 0ZZ9` MOVE 1 is `0  1`, `PIC ,ZZ9` MOVE 1 is `,  1`. §2023:13.18.40.4 GR15 states the same from the VALIDATE side ("the character zero if the symbol '0' is neither part of floating insertion editing nor of zero suppression with replacement editing; otherwise … the corresponding floating insertion character or replacement character"). Pass 2 therefore carries an `inString` flag set by the first Z / `*` / floating member.
- **A PICTURE EDITING character-1's FORM decides, not its rendered characters.** `EditRule.SimpleInsertion` is the IS form (rule 3); the FOR form is FIXED insertion (rule 5: "When character-1 is used, and is not a simple insertion character, it represents literal-2, or literal-3 as the insertion characters"), so it is not absorbed by a suppression string beside it. A FOR phrase may name the same literal on both sides, which makes `Neg == Pos` an unsound proxy — hence the explicit flag, set at the one producer (`EditingPhraseAnalyzer.ValidateEditing`).

The compiler's `PictureComposition.MarkFloating` reads the same `IsSimpleInsertionSymbol` for rule 6's adjacency walk (it adds rule 6 b's decimal point), so the compile-time floating-string detector and the runtime editor cannot disagree about what a string contains. Goldens `conformance:cases/13.18.40-PICTURE/pb490_simple_insertion_strings_85 and conformance:cases/13.18.40.5-Editing-rules/pb490_simple_insertion_strings_2002 and conformance:cases/13.18.40.5-Editing-rules/pb490_simple_insertion_strings_2014 and conformance:cases/13.18.40.5-Editing-rules/pb490_simple_insertion_strings_2023`, `conformance:cases/13.18.40-PICTURE/pb490_editing_simple_insertion` and `conformance:cases/12.3.7-SPECIAL-NAMES/pb490_simple_insertion_comma_mode` hold the rendered bytes.

**The ALPHANUMERIC-EDITED arm takes the same `EditRule[]` channel.** §2023:13.18.40.4 GR7 admits character-1 as an alphanumeric-edited constituent ("at least one symbol 'A' or one symbol 'X', and at least one instance of character-1 or one of the symbols from the set 'B', '0', '/'"), so `PIC XXTXX EDITING T IS ":"` renders `AB:CD`. The rules reach it because the one character-edited store, `ElementaryMoveConverter.CharacterStore`, passes `CobolEdit.FormatSimpleInsertion` the item's `EditMask`, which holds the picture and `PicInfo.EditingRules` together (`EditMaskTable`, the one mask argument the numeric edits pass too), so the mask LETTER never reaches the edited image.

### D5. NumProfile carries TWO ORTHOGONAL SIGN AXES — `SignKind` (the enum `NumericSign`: LeadingOverpunch / TrailingOverpunch[default] / LeadingSeparate / TrailingSeparate / BinaryMinus), which is the sign's POSITION, and `SignEncoding` (the enum `SignEncoding`: Ibm[default] / Ascii), which is the CHARACTER SET a fused sign uses. ⛔ Both tables of both conventions live in ONE place, `ZonedSign` — never in the encoder, and never a second time in the class condition. The convention is selected by the compile option `--sign-encoding` (kb/Work PB803, owner decision) and is a property of the COMPILED PROGRAM.

**The latitude, exactly.** ISO §2023:13.18.52.4 GR4 — "Neither the representation nor the position of that operational sign is specified by the symbol 'S'. The implementor shall specify the position and representation of the operational sign" — and GR5 b) — "The implementor defines what constitutes valid signs for data items" — are Annex A.1 items **177** and **178**, both REQUIRED and both required to be documented (`docs/CONFORMANCE.md` §7). §2023:8.5.1.5 states the same obligation from the other end. Two rules are NOT latitude and constrain the shape: GR5 a) associates a fused sign with a DIGIT position, so it adds no character position (`PIC S9(3) SIGN IS LEADING` and `... TRAILING` are each 3 bytes); and GR6 b) pins the SEPARATE signs to '+' and '-', so `SignEncoding` never reaches a SEPARATE item.

**The two conventions**, surveyed from GnuCOBOL's own testsuite behaviour (`data_display.at`, cases `DISPLAY: Sign EBCDIC` → `{ABCDEFGHI}JKLMNOPQR` and `DISPLAY: Sign ASCII (2)` → `0123456789pqrstuvwxy`) — behaviour only; none of its sources or tables are read or copied:

| `--sign-encoding` | positive 0-9 | negative 0-9 | `PIC S9(4)` = −1234 | ...SIGN LEADING |
|---|---|---|---|---|
| `ibm` **(default)** | `{ABCDEFGHI` | `}JKLMNOPQR` | `123M` | `J234` |
| `ascii` | `0123456789` | `pqrstuvwxy` | `123t` | `q234` |

`ibm` is what IBM Enterprise COBOL, Micro Focus and GnuCOBOL's `-fsign=ebcdic` write; `ascii` is GnuCOBOL's `-fsign=ascii`, its default on a PC host. The value is named `ibm` and NOT "ebcdic" because nothing about those characters is EBCDIC-encoded on an ASCII host — they are what an EBCDIC-descended CONVENTION produces after translation, and the misnomer would make the option unreadable.

**The VALID SIGN SET (item 178) is derived from the same tables**, not written a second time: at the sign position, a plain digit 0-9 (an item whose sign was never punched — what a group MOVE of raw characters deposits) plus every character of the convention's two tables; every other position must be a plain digit. §2023:8.8.4.4.4 GR3n.1.a closes "Valid operational signs are defined in 13.18.52, SIGN clause", so the NUMERIC class condition asks `ZonedSign.IsSignCharacter` — the same table the encoder punches with and the decoder unpunches with.

**How the convention reaches the runtime.** `CompilerDriver.Options.SignEncoding` → `EditionContext` → `DataBinder.Edition` → `EmitContext.SignEncoding`, and from there into the ONE place a `NumProfile` is written (`PicInfo.ProfileValues(SignEncoding)`, a METHOD precisely so the parameter cannot be forgotten, built as a node by `NumProfileTree.Of`) which the class condition reads too (`CobolClass.IsNumericZoned`, by the profile's encoding). Nothing is read from the process environment. A PROFILE states `SignEncoding` only when it is NOT the default.

**One run unit, one convention.** Modules read each other's storage, so a module that holds a fused sign states its convention at its registration and a run unit refuses a second one (DESIGN-external-repository §15.4, `ModuleRepresentation`; COBOL9742 at a REPOSITORY entry). A data file's convention is whatever wrote it: a file records none.

**Adding a THIRD convention is a row plus an enum member.** `ZonedSign.Tables` is indexed by the enum, and the option's accepted spellings are DERIVED from the enum's member names.

**Rationale.** Confirmed NIST-exact against the legacy NIST-passing integration tests under the `ibm` default: PIC S9(3) +42→"04B", -42→"04K", -150→"0015}", +150→"0015{", SIGN LEADING -37→"}37". A signed-DISPLAY item's character image (what DISPLAY emits and what file records carry) is determined entirely by the two axes — a bare `Signed` bool cannot reproduce the image, and `SignKind` alone cannot reproduce it once the character set is a choice. The default with no SIGN clause is TRAILING overpunch under the `ibm` tables.

**Rejected alternatives.** (a) Keep only `Signed` bool — REJECTED: cannot produce the overpunched DISPLAY image or SIGN SEPARATE; would fail any signed-display NIST test. (b) Store sign as a separate C# `bool isNegative` field beside magnitude — REJECTED: the unscaled Int128/long already carries the sign natively; the SignKind affects only the EXTERNAL image (DISPLAY/serialization), so it belongs in formatting metadata, not a parallel storage field. (c) Fold the convention into `NumericSign` as eight members (leading/trailing x ibm/ascii x ...) — REJECTED: position and character set are ORTHOGONAL, so one enum would be their product and a third convention would double it again. (d) Read the convention from an environment variable at run time — REJECTED: it would make the whole run unit one convention, which is precisely the interchange property the owner's "keep both" answer needs to NOT have; and a program's data representation must not depend on how the program was launched. (e) Declare the option per golden in `tests/conformance/*/manifest.json` — REJECTED: the manifest is a DISCOVERY register of flat name lists, and the negative corpus already declares its per-case compile fact in the SOURCE (`*> reject-at:`); the positive corpus's `*> options: sign-encoding=ascii` header keeps ONE convention for "what this program needs in order to compile", in the file that moves with it.

### D5b. The DEVICE FORM of a numeric item is a second, orthogonal compile option: `--numeric-display decimal|digits` (the enum `NumericDisplayForm`, default `decimal`, owner decision PB3467). ⛔ It reaches DISPLAY's ISO §2023:14.9.11.4 GR1 conversion and ACCEPT's §2023:14.9.1.4 GR1 conversion (its inverse) and nothing else: MOVE's character image, a comparison's text and a record image all stay the digit image D5 describes, so `FormatDisplay` is unchanged and is not a second formatter beside the new one — the emitter chooses which of the two a DISPLAY operand is written against, and which of two readers an ACCEPT receiver is converted by, at compile time. The reader is `DeviceNumber.ParseDeviceDecimal` (`DeviceNumber.cs`, beside the composition it inverts), reached through `AcceptSource.DeviceNumeric`, which sizes the transfer (a character-form item its own size, a binary or packed one the whole record); `digits` keeps `ParseDisplay` over the item's own size.

**The form.** `decimal` is GnuCOBOL 3.2.0's default configuration (the rule-1 precedent for an implementor latitude): the digit positions, the decimal point at the net scale `NumProfile.FractionDigits` (V fraction, leading P, trailing P) in the program's separator, and a signed item's sign as a leading `+`/`-` (trailing for SIGN TRAILING SEPARATE). A BINARY-CAPACITY item shows its container's digits (`DeviceNumber.DeviceDigits`: 3, 5, 10, 20, 39 for 1, 2, 4, 8, 16 bytes). `digits` is D5's image. The table of measured values and the divergences from GnuCOBOL are `docs/CONFORMANCE.md` item 56.

**One composition, two carriers.** `DeviceNumber.DisplayDecimal(Int128|string, NumProfile, bool commaMode)` and `DisplayDecimalU(UInt128, …)` end in `DeviceNumber.Compose`: a native carrier supplies the magnitude digits and sign from the value, an item stored as its character image supplies them from the image (sign position read by `SignKind` and `SignEncoding`, every other position carried as stored). `DisplayDeviceText.Of` is the single entry; it passes the unit's DECIMAL-POINT mode into `FieldAsString`, whose four numeric arms ask `NumericText`/`ImageText` for the form, so a windowed item and its native twin print identically (§2023:13.18.44.4 GR1).

### D6. Harden `Store` → `TryStore`: returns bool (false = ON SIZE ERROR), leaves receiver unchanged on overflow, raises SIZE ERROR for ROUNDED MODE PROHIBITED when the result is inexact at the receiver scale; capacity check is discipline-specific (DigitCount / PackedDecimal 2n−1 / BinaryCapacity two's-complement-by-width).

**Rationale.** The current new FixedPointStore.Store silently `%= Pow10(Digits)` truncates with no SIZE ERROR — that is only the no-ON-SIZE-ERROR branch. The legacy clean FixedPointStore.TryStore is the proven correct shape (ISO §2023:14.7.5: on SIZE ERROR the receiver is unmodified and the imperative clause runs). The three capacity disciplines are already correctly modeled by NumericTruncation; TryStore must consult them. COMP-5 unsigned-8-byte (0..ulong.Max) exceeds `long`, so its storage type is `Int128` (the monomorphic wide engine carries the full range) and the capacity check branches on signed-vs-unsigned width.

**Rejected alternatives.** (a) Throw on overflow — REJECTED: SIZE ERROR is a recoverable COBOL condition with an imperative handler, not an exception; throwing would skip the receiver-unchanged rule and the NOT ON SIZE ERROR path. (b) Always truncate silently — REJECTED: wrong when ON SIZE ERROR is present and wrong for PROHIBITED.

> **BinaryCapacity enforcement.** The BinaryCapacity leg is enforced in BOTH `Store`
> (WRAP by native two's-complement width: the deterministic no-ON-SIZE-ERROR truncation, the width analog of
> high-order digit truncation) and `TryStore` (range check → SIZE ERROR when the value leaves the byte-width
> range), keyed off `NumProfile.StorageLength` and branching signed vs unsigned (`WrapBinary` / `InBinaryRange`,
> §2023:14.9.25.4 GR6.d.2.b for the unsigned magnitude rule). The unsigned 8-byte range (0..2^64−1) is carried by the
> **Int128** substrate rather than a native `ulong` — the monomorphic wide engine already represents it, so no
> separate storage type is needed (COMP-5 and BINARY-DOUBLE both stay long/Int128 by digit tier). The
> **BINARY-CHAR family** (USAGE BINARY-CHAR/-SHORT/-LONG/-DOUBLE, ISO §2023:13.18.60.4 GR12) rides this exact leg:
> `PicInfo.BinaryItem` synthesizes a PICTURE-less Numeric item with the fixed byte width (1/2/4/8 → StorageWidth),
> BinaryCapacity truncation, SIGNED default / UNSIGNED, and an implied DISPLAY digit count = the range's
> max-magnitude decimal width (CHAR 3 / SHORT 5 / LONG 10 / DOUBLE 19 signed · 20 unsigned — the spec gives no
> implied PICTURE, GR21, so this is the documented implementor choice). PICTURE is prohibited on the family
> (§2023:13.16.3 SR8 → COBOL0870).

### D7. COMP-1/COMP-2 (and mixed float/fixed expressions) bypass the scaled-integer engine: the float operand promotes the whole sub-expression to `double`, computed in IEEE, and the final store to a fixed-point receiver converts double→CobolInt at the receiver scale (round per mode).

**Rationale.** ISO §2023:8.8.1: a floating operand makes the result floating. The legacy MoveNumericToNumeric / StoreArithmeticResult explicitly guard `if (Usage is Comp1 or Comp2) skip fixed-point scaling` and store the IEEE value directly. COMP-1=float, COMP-2=double are hardware IEEE (no PIC truncation). The 31-digit composite rule excludes float operands (§ rule 2b p595: when any operand is float, the limit applies to the OTHER operands only).

**Rejected alternatives.** (a) Force floats through the Int128 scaled path — REJECTED: float values aren't base-10 fixed-point; scaling them is meaningless and lossy. (b) Promote everything to decimal when a float is present — REJECTED: locked out + wrong (COBOL float arithmetic is IEEE binary, not decimal).

### D17. NumProfile carries a REQUIRED `ByteForm` field — the enum `NumericByteForm` (None / Zoned / Binary / Packed / PackedNoSign) — because the CAPACITY discipline can never imply the BYTE REPRESENTATION: USAGE DISPLAY and USAGE BINARY are both `DigitCount`.

*Landed (V59 step 2). Load-bearing spec: §2023:13.18.60.4 GR4 (BINARY "a radix of 2 is used"), GR7 (DISPLAY, an alphanumeric coded character set aligned on a character boundary), GR11 (PACKED-DECIMAL "a radix of 10 … the minimum possible configuration", and the 2023 WITH NO SIGN phrase), GR12 (the fixed-width binary usages); §2023:4.2.16 + Annex A.1 items 205/215 (documenting BINARY's and PACKED-DECIMAL's representation is a REQUIRED implementor-documentation item).*

**Rationale.** A usage decides THREE orthogonal facts — capacity (`Truncation`), byte representation (`ByteForm`), sign presentation (`SignKind`) — and the profile carried only two of them. Because the two it carried *looked* sufficient, the record-image codec derived the representation from the digit count, so a `PIC 9(4) COMP` and a `PIC 9(4) COMP-3` both reached a file as the four ASCII bytes `31 32 33 34` while `FUNCTION BYTE-LENGTH` reported 2 and 3 (V59; §2023:15.14.4 RV1 vs §2023:15.50.4 RV3 cannot disagree in a single-byte-character model). The forms are implementor-defined and therefore OURS to pin: `Binary` = two's complement, BIG-ENDIAN, `StorageLength` bytes; `Packed` = BCD two digits per byte, trailing sign nibble `0xC`/`0xD` (`0xF` for an unsigned item); `PackedNoSign` = digit nibbles only; `Zoned` = one byte per digit position, sign per `SignKind`. Big-endian and the `0xF` unsigned nibble follow the IBM / Micro Focus / GnuCOBOL survey — the latter deliberately diverging from our own legacy `PicRuntime.EncodeComp3`, which writes `0x0C` for any positive value. Every `Usage` has a chosen representation in the table, so a new usage cannot inherit a representation nobody chose.

**The codec.** `NumericImage.cs` (`FormatImage`/`ParseImage`, beside `FormatDisplay`) is the ONE place a value becomes bytes and back — whole-group image, file record, SORT key window, Tier-B REDEFINES backing all go through it, and the bytes ride the SAME Latin-1 `string` carrier as a DISPLAY leaf (`RecordFraming`), so no second whole-group mechanism appears. `None` at a byte boundary THROWS (a compiler invariant break, not a COBOL condition). Decoding is tolerant in the standard's own direction: a non-decimal packed nibble contributes no digit and a foreign sign nibble reads by the universal rule (`0xB`/`0xD` negative, everything else positive), matching how the zoned decoder treats incompatible data (§2023:14.6.13.2, undefined → deterministic).

**The width ladder must be SUFFICIENT, not merely conventional.** §2023:13.18.60.4 GR4 closes with "Sufficient computer storage shall be allocated by the implementor to contain the maximum range of values implied by the associated decimal picture character-string." `1-2-4-8` is exactly right through 18 digits and then stops; a 19–38-digit picture (legal at COBOL-2002+, already stored as `Int128`) takes a **16-byte tier**, because a signed 19-digit maximum 10^19−1 exceeds 2^63−1. Sign-independent, per GR12's SIGNED/UNSIGNED-same-width precedent. Before this, `FUNCTION BYTE-LENGTH` answered 8 for `PIC S9(31) COMP`.

**Rejected alternatives.** (a) Derive the form from `Truncation` — REJECTED: that IS the defect (DISPLAY and BINARY share `DigitCount`). (b) Derive "has a packed sign nibble" from `StorageLength` — REJECTED: the widths COLLIDE at odd digit counts (3 digits is 2 bytes with or without the nibble), so an odd-digit unsigned item's last digit would decode as a sign; `PackedNoSign` is its own member. (c) Default the field to `Zoned` instead of `required` + `None = 0` — REJECTED: an unstated form would silently claim one byte per digit, which is the same substitution bug one level down; `None` makes a codec handed a form-less profile (USAGE INDEX, §2023:13.18.60.4 GR10) fail loud. (d) Carry the form on a separate image-only struct — REJECTED: the record-image codec already threads the leaf's `NumProfile`, and a second carrier for one concept is the §2023:4.1 incoherence trap.

### D16. The floating-point USAGE TRIO (FLOAT-SHORT / FLOAT-LONG / FLOAT-EXTENDED) extends D7 to the full implementor-defined float facility (Phase 6a); the pinned IEEE family (FLOAT-BINARY-*/FLOAT-DECIMAL-*) is a separate leg (Phase 6b, stays loud).

*Implemented (Phase 6a). Load-bearing spec: §2023:13.18.60.4 GR13.*

**Scope (6a).** `FLOAT-SHORT`→`System.Single`, `FLOAT-LONG`→`double`, `FLOAT-EXTENDED`→`double`
(no .NET quad — conformant via the §2023:13.18.60.4 GR13 **subset nesting** short⊆long⊆extended, :22824: every long value
is expressible in extended, so equality satisfies it), and the vendor synonyms `COMP-1`=FLOAT-SHORT, `COMP-2`=FLOAT-LONG.
GR13 (:22824): the trio are *signed numeric data items in an implementor-defined floating-point
format* — so representation/range are OUR choice (IEEE binary32/64), documented per conformance item 207. **COMP-1/2
(the `Usage.Float`/`Double` vendor synonyms) share every operation of this facility** — arithmetic, DISPLAY, and MOVE
all route through the float paths below. **6b (stays COBOL0899):**
`FLOAT-BINARY-32/64/128` + `FLOAT-DECIMAL-16/34` (§2023:13.18.60.4 GR14-GR20 :22826-22904) — a DISTINCT facility with pinned
bit layouts, the endianness (GR19) + decimal-encoding (GR20) phrases, and (decimal64/128) a type .NET lacks; plus the
external-float PICTURE `E`. Shipping the binary family without decimal/endianness would be the forbidden "broad
half-done" — 6a is the complete implementor-defined facility, 6b the pinned one.

**Representation.** A float elementary item is a NATIVE `float`/`double` field (never the scaled substrate, no
NumProfile, no character image) — the loud Tier-C island in any group/REDEFINES/record (the `IsImageCapable`/
`IsCharacterImage`/`StoreAsImage` guards already require `IsFloat:false`). PICTURE-less (§2023:13.18.60.2 — a `PIC` with a
float usage is a new **COBOL1521** reject; the 08xx declaration band is exhausted); a new `PicInfo.FloatItem(usage)` factory (mirrors `IndexItem`/
`PointerItem`, `Digits:0/Scale:0` inert). `Usage.FloatShort/Long/Extended` fold into `IsFloat`; a new `IsSingle`
predicate (Float/FloatShort) drives the `f` literal suffix + the `(float)` store cast. `ClrType` short→float,
long/extended→double; init `0f`/`0d`.

**Arithmetic (extends D7; NATIVE §2023:8.8.1.3, the default).** Under NATIVE, any expression with ≥1 float operand
evaluates ENTIRELY in `double` (a single operand widens exactly; result category floating). Realized by the
`Binary64Carrier` of `NumX` (beside `SdidiCarrier`): a float leaf is a value on it (`(double)(read)`);
`NumericRenderer.RealOf(x)` is the ONE double-conversion helper, total over the carriers, and passes a binary64 through;
`Combine` takes the binary64 lane under NATIVE, and `Negate`/`Power` have an arm for it. **Under STANDARD /
STANDARD-DECIMAL the mode branch runs FIRST** (P10 Step 12): a float operand converts into SDIDI form through
`CobolDec.FromBinary64` (the §2023:8.8.1.5.1 implementor-defined conversion — the binary64's exact value rounded once to 34 digits)
and the operations are the SDIDI ones; comparisons likewise convert each operand not already in SDIDI form to
it (a float via `CobolDec.FromBinary64`) and compare in SDIDI (§2023:8.8.4.2.4 — under standard-decimal arithmetic
each operand not already a standard-decimal intermediate is converted to that form and the comparison is made
between the two intermediates). Store to a FIXED receiver lands via a new
`CobolFloat.ToScaled(double,scale,mode)` (double→unscaled Int128, rounded; ±Inf/overflow past the carrier
RAISE `CobolSizeError` EC-SIZE-TRUNCATION, never a saturated sentinel; NaN→0) then the EXISTING `FixedPointStore.Store`/`TryStore` funnel (ROUNDED +
SIZE ERROR for free; MOVE truncates toward zero §2023:14.6.8.2, COMPUTE uses the receiver ROUNDED mode). An arithmetic
store INTO a float receiver is the float arm of the same funnel (`FloatResultant`): the value — exact
for a scaled/SDIDI carrier, the binary64 intermediate for a `Real` one — is rounded ONCE into the receiver's binary
format under the receiver's §2023:14.7.4.3 mode (implied TRUNCATION by rule 2, rules 3–10 alike; PROHIBITED an exactness
test), and under ON SIZE ERROR / EC-SIZE checking a value past the format's largest finite magnitude after that
rounding is §2023:14.7.5 case 3 (EC-SIZE-TRUNCATION, receiver unchanged). An EXACT native value (`CobolExact`: a selected float item's
41-digit content, an exact sum, a power) lands in a float receiver from ALL its digits, once (`FloatResultant.FromExact`): `NumericRenderer.Settle` leaves the
value exact when `ReceiverContext.LandsAsBinary64` and the statement's store (`NumericStoreEmitter.FloatStore`) makes the transfer, telling an
underflow from a value too large; an argument crossing, which has no such store, transfers in `Settle`. The SDIDI's 34-digit image of it,
truncated, sat one binary64 below the item. A binary64 intermediate lands in a binary64
receiver unchanged under every mode. **The binary64 lane's operations are checked like the scaled lane's** where
size-error checking is enabled (`CobolFloat.AddChecked`/`SubChecked`/`MulChecked`/`DivChecked`,
`CobolPower.Binary64Checked`): a zero divisor is EC-SIZE-ZERO-DIVIDE (§2023:14.7.5 case 2) and a result
outside binary64 is EC-SIZE-OVERFLOW / -UNDERFLOW (case 5) through the one `CobolFloat.InBinary64Range` the float
intrinsic family shares; unchecked the sum, difference and product are the bare IEEE operators and the quotient is
`CobolFloat.Div`. **A zero divisor raises in EVERY lane, checked or not**: `CobolNum.Divide`,
`CobolFloat.Div` and `CobolDec.Div` all throw the one `CobolSizeError.ZeroDivide()` (§2023:14.7.5 case 2 exists whether
or not checking is enabled — checking picks only the disposition, and with checking off it is DOC-A.1-70's abnormal
termination, save in a COBOL-85 arithmetic statement, which ends and lets the program continue); `ZeroDivisorLaneTests` holds all three arms and both checked twins.

**MOVE/DISPLAY/compare.** literal→float = the fixed→float cast; float→fixed = `ToScaled`; float→float = a `ClrType`
cast. DISPLAY = `CobolFloat.Display(float/double)` — invariant-culture shortest round-trip (§2023:14.9.11.4 GR1
implementor-defined; goldens use exact binary fractions for cross-platform stability). Compare = under NATIVE
arithmetic (the default), a native `double` comparison when either operand is `Real` (§2023:8.8.4.2.4 — native
arithmetic compares by native rules; IEEE NaN-unordered / ±0-equal fall out of C# — spec-conformant, no epsilon);
under STANDARD / STANDARD-DECIMAL each operand not already in SDIDI form is converted to it (a `Real` via
`CobolDec.FromBinary64`) and the comparison is made in SDIDI (§2023:8.8.4.2.4). The runtime file is `CobolFloat.cs`.

**Floating-point LITERALS (§2023:8.3.3.3.3).** A `FLOATLIT` lexer
token — `( [0-9]+ '.' [0-9]* | '.' [0-9]+ ) 'E' [-+]? [0-9]+` (significand SHALL include a decimal point, §2023:8.3.3.3.3
r2; 'E' not `[eE]` — the lexer is case-insensitive) placed BEFORE `DECIMALLIT` so maximal munch keeps `1.5E3` one
token — plus a `FLOATLIT` alt in `numericLiteralCore` (and the DECIMAL-POINT IS COMMA twin `COMMA_FLOATLIT`).
`EmitText.UnscaledLit` renders a literal of either notation as its unscaled digits at a scale (`NumericLiteral.TryUnscaledParts`).
The literal FORMAT is a COBOL-2002 introduction (the construct catalogue `floating-point-literal-2002`, VCR row 7.37;
COBOL-85's numeric literal is fixed-point alone): `LiteralScreen.GateFloatingPoint` refuses it below 2002 with
COBOL0900 on the TOKEN (`LiteralTokens.FloatingPointTypes`), position-blind, so no consumer carries its own gate.
⛔ **THE LITERAL IS ITS EXACT VALUE IN EVERY POSITION AND EVERY MODE** (owner decision D-B).
`NumericRenderer.LiteralNum` is the ONE
rendering: a floating-point literal becomes its §2023:8.3.3.3.3 rule-5 value — significand × 10^exponent — as unscaled digits at a compile-time scale, exactly
as the fixed-point literal of the same value is held (a significand of 36 digits, §2023:8.3.3.3.3 SR2, keeps every one; the SDIDI would keep 34), whether it sits in an arithmetic expression or statement, a MOVE source, a relation / EVALUATE
comparand, a PERFORM VARYING FROM / BY value or a function argument. The former native arm made it a binary64
operand on D16's §2023:8.8.1.3 latitude, and §2023:14.9.2.4 GR4 (with its §2023:14.9.44.4 GR4 SUBTRACT twin) does not grant that:
GR4 excludes only operands "described with usage" binary-*/float-*, a LITERAL is not described with usage
anything, and §2023:14.7.7 SR2 lists "a floating-point literal" as its OWN bullet beside the usage list — proof the
drafters name it when they mean it. Measured: `ADD 1.0E+0` to a PIC 9(20) holding 12345678901234567890 owed …891
and delivered …168.
**D16 IS A RULE OF ARITHMETIC EXPRESSIONS.** `CombineCore`'s `Real` lane takes precedence whenever
a float ITEM or a float RECEIVER is present — that is native float arithmetic, IEEE binary64.
⛔ **THE SUM OF ADD AND SUBTRACT IS NOT AN EXPRESSION'S** (`NumericRenderer.Sum.cs`). GR4 stops holding only for an operand
described with one of the seven usages it lists. FLOAT-SHORT, FLOAT-LONG and FLOAT-EXTENDED are listed; FLOAT-BINARY-32 and FLOAT-BINARY-64 are not
(§2023:14.7.7 SR2 names "a standard floating-point usage" beside the seven where both are meant), and a function has no usage. So the two statements, their
CORRESPONDING pairs and a SUM counter's addition go through `Sum` / `Difference` / `SumInto`, never `Combine`, and `NumericLanes.Sum` gives the lane of each addition:
- binary64 when an item of the listed float usages is one of its operands, or when every resultant is one (a set with a standard floating-point item in it is not);
- the scaled `Int128` lane, or the form its digit law needs, when both operands are on it;
- the run-time-scaled exact value (`CobolExact`) otherwise: a standard floating-point item enters by `CobolExact.FromStandardFloat`, its exact expansion WITHOUT the mark by
  which `FromBinary64` makes a float item's content own an expression's operation; a function's value by `CobolExact.AsSumOperand`, which drops that mark.
Each resultant takes the exact sum by one rounding in its own mode, a FLOAT-BINARY one included, so without ROUNDED it is truncated toward zero (§2023:14.7.4.3 GR2, GR10).
A NaN or an infinity has no digits: the sum over it is the binary64's (`CobolExact.IsNonFinite`). What D16 does not claim is that the notation of a literal changes its
VALUE: `ADD 1.0E+0` computes what `ADD 1.0` computes, and `2 ** 0.5E+0` what `2 ** 0.5` computes, because those
are the same values. The notation does not
select a lane either: `A * B + 0.0E+0` is `A * B + 0.0`, and INTERMEDIATE ROUNDING (§2023:11.9.11) reaches neither under native
arithmetic (CONFORMANCE.md A.1 item 82).
**A LITERAL WHOSE EXPONENT PLACES IT PAST THE Int128 LANE** (`NumericLanes.LiteralLeavesScaledLane`: its scale is past the lane's 38
places, or negative) is the run-time-scaled exact value (`ExactCarrier`) natively and in a MOVE, with every digit.
**A STANDARD MODE ROUNDS AT THE CONVERSION, NOT AT THE LITERAL.** §2023:8.8.1.5.2 GR1 converts an operand of an arithmetic expression into
the SDIDI, and §2023:8.8.4.2.4 an operand of a relation, so the conversion is `DecOperandNode`'s beside an operator, `SidiAtTransfer`'s for an
expression of one operand (`COMPUTE A = B`, §2002:8.8.1.3.1, item 1's NOTE) and `ConditionRenderer.NumericRelationalNode`'s for a relation, each
asking `StandardConversionRounds`; a MOVE's sending operand is none of them.
**The exactness ruling stops at a float item** (owner decision). The exactness ruling
(rule 1 supersedes D19 (a), so a value the standard defines exactly is computed exactly) does NOT reach an
expression with a float ITEM operand or a float receiver: that expression stays wholly IEEE binary64, every other
operand converted to binary64 first, whether it is a fixed-point item, a literal or an exact-valued function such as
EXP10. So `A1 + A2` over FLOAT-LONG 0.1 and 0.2 stores +0.3000000000000000444 into S9V9(19), and
`ZF + FUNCTION EXP10 (-6)` with ZF = 0 truncates binary64 10**-6 (0.000000999999999999999954...) to 0.000000 in
9V9(6), where GnuCOBOL 3.2 stores .2999999999999999750 and 0.000001. SUM, MEAN, RANGE, MIDRANGE and ABS over such
arguments share the binary64 lane (`NumericLane.Binary64`) and so the same values. CONFORMANCE.md DOC-A.1-123 publishes the rule.
The binder checks the literal's FORM (SR2/SR3/SR4 — COBOL1661) at the ONE normalizer and its RANGE at the ONE
expression chokepoint (`CheckLiteral`, now decimal128 in every mode — one carrier, one range) and, separately, at
the VALUE funnel for a FLOAT-* subject, where §2023:13.18.63.3 SR2 asks for "permissible values within the range
indicated by the PICTURE clause or the USAGE clause" (cite.py-verified verbatim) and, a FLOAT-* subject having
no PICTURE, the bound is therefore the ITEM's binary form. The implementor-defined exponent range of
§2023:8.3.3.3.3 SR3 is published in CONFORMANCE.md §7 A.1 item 82, together with its one residual: SR2 admits a 36-digit
significand and the SDIDI carrier holds 34, so a 35th/36th significand digit rounds at `CobolDec.FromParsed`.
⚠ **Known exception, registered not fixed:** the CALL argument emitter renders a bare numeric-literal argument
through `EmitText.UnscaledLit` rather than this rendering (BY CONTENT: a raw Roslyn CS1503) and
(BY VALUE: the fraction digits truncated away).

**Float-integration edge cases.** The Real integration covers these paths: a float source/result into a
NUMERIC-EDITED receiver (MOVE + COMPUTE) lands via `ToScaled` at the MASK scale (`EditMask.Scale`; an `EditMask`
takes the item's `EditRule[]` as a REQUIRED argument: the render, the size-error bound, the scale and
the de-edit all read its ONE derivation of which mask symbols are digit positions, so a floating
extended editing sign control symbol — §2023:13.18.40.5 GR6 — cannot be a digit in one and an insertion in another;
— NOT
`pic.Scale`, which is 0 for an edited item); every ROUNDED mode — NEAREST-TOWARD-ZERO included, where
`MidpointRounding.ToZero` would have been wrong because it is DIRECTED and truncates all values, not just ties —
comes from the ONE `CobolNum.RoundDiv` kernel over the value the landing chose, so the float lane has no rounding rule of
its own (no `RoundScaled`/`NearestTowardZero` pair exists); a fractional level-88 VALUE on a float
uses a native-double membership branch (exact-inverse membership, not a scale-0 truncation); a fixed-only expression
into a float receiver uses a `TargetReal` flag that makes the whole RHS Real when every target is float (so `10/3`
evaluates in binary64, not at receiver-scale 0; reset at the condition-render entry, the H1 staleness discipline);
PROHIBITED on an inexact float raises `CobolSizeError.ProhibitedInexact` from the landing's own rounding and leaves the
receiver unchanged (§2023:14.7.4.3 GR7, checked or not); a transcendental intrinsic into a float receiver returns Real from `RenderFloat` when
`TargetReal` (full binary64, not quantized to 9 digits).

**Edition gate.** The trio introduced 2002 → the `ConstructRegistry` introduction gate stands (COBOL0900 below
2002, silent ≥2002; default `--std` 2023). COMP-1/2 accepted at ALL editions (universal vendor synonyms of the
conformant usages — a documented asymmetry, matches the legacy engine).

### D18. Every WORKING SCALE is capped at the receiver's Int128 headroom, and a RECEIVER-LESS float render is not quantized at all (`ReceiverContext.WorkingScale(floor)` / `.Receiverless`).

**Decision.** Two rules, one carrier. (a) When a fixed-point receiver governs the render, a value landed at a
WORKING scale uses `ws = min(max(receiverScale, floor), 38 − receiverIntegerDigits)` (`ReceiverContext.WorkingScale`),
where `floor` is the landing's own choice. The float family and `**` do not land at a working scale at all
(`FloatLanding` quantizes at the receiver's own scale), and the NUMVAL family has none (
the SDIDI carries it); what remains is the landing of an SDIDI intermediate into the `Int128` lane
(`SdidiLandingScaleFloor` = 6) and MAX / MIN's receiver-bound selection (`WorkingScale(s)` with the common argument scale
as the floor: a selected value must reach a ROUNDED receiver with every digit it has; when the receiver's
headroom cap would fall below that common scale — a receiver of more than `38 − s` integer digits — the selection takes the
SDIDI instead (`FunctionCarrierLaw`), so the cap never truncates it). One method
parameterised by the floor — NOT one rule per family, because the defect is a property of the working-scale-then-rescale
SHAPE and not of which function produced the value, and a per-family copy is exactly how PB5 fixed the float clamp while
leaving `Numval`/`NumvalF` clamping at `long.MaxValue`.
(b) When NOTHING governs the render — `ReceiverContext.None`: a relation operand, a sign condition, a
DISPLAY/STRING text operand, a MOVE source — a float-family value stays binary64 (`Binary64Carrier`) and is never
quantized. ⛔ (b) IS NOT THE ONLY UNQUANTIZED SHAPE ANY MORE: a NESTED float operand inside a larger expression
keeps its binary64 too (D20), and both answers now come from the single
`ReceiverContext.FloatLanding` decision rather than from a receiver-shape test each consumer writes for itself.

**Corollary of (a) and (b).** `NumericRenderer.Align` has a `Real` arm: rule (b) lets a binary64 reach the receiver-less
integral sites (subscript, SET amount, PERFORM VARYING FROM/BY, report VARYING, RETRY count), and without it the double
expression would go straight to a caller expecting a scaled integral. It belongs at the ONE choke point rather than at
forty call sites.

**The round-UP sibling: `NumericRenderer.AlignRoundedUp`.** `Align` truncates on every lane
— that is its contract, and it is right for the value-semantics intermediate sites it serves. A handful of clauses
instead say the expression is **"rounded up to the next whole number"**, and those must NOT reach `Align`.
The population is **closed, not sampled**: a sweep of the standard for that phrase returns exactly TWO normative
sites — **§2023:14.7.9.3 GR1** (the RETRY phrase's `arithmetic-expression-1`, an n-TIMES count) and **§2023:14.9.3.4 GR1**
(ALLOCATE's `arithmetic-expression-1`, a byte count). `AlignRoundedUp` is the one place that rule is written; both
clauses call it, and neither round-up-ruled emit site reaches `Align(…, 0)` — the defect this came from was not a
wrong helper but a call site choosing the wrong one
(`RETRY 1.5 TIMES` emitted 1 re-attempt where GR1 requires 2, and `RETRY 0.5 TIMES` emitted 0, silently degrading
to the no-retry case).

The mode is **`CobolRounding.TowardGreater`** — round toward positive infinity, which *is* "rounded up to the next
whole number" on every lane (`CobolFloat` via `Math.Ceiling`, `CobolNum`/`CobolDec` by adding one only when
positive). Deliberately **not** `AwayFromZero`, which agrees on positives but rounds −1.5 to −2 where the rule
requires −1. Both clauses guard their own negatives — §2023:14.9.3.4 GR2 shunts ≤ 0 to NULL, §2023:14.7.9.3 GR4a shunts a
negative or zero expression to the unsuccessful path before the rounded value is used — so the choice is
behaviour-neutral at both of today's sites and simply correct at the next one. The lane structure mirrors `Align`
exactly, checked landings included.

⚠ **One named exemption, so it is not read as drift.** ALLOCATE's NATIVE-FLOAT lane keeps `CobolPtr.AllocateReal`,
which fuses the same ceiling with GR2's ≤ 0 ⇒ NULL and with the storage-not-available outcomes only the ALLOCATE
statement defines (a NaN or over-wide request answers "not available" instead of raising). Routing it through a
checked emitter-side landing would trade that defined outcome for a size-error condition and re-open a green
outcome. The rounding RULE is still written once; `AllocateReal`'s ceiling is that rule realised inside the
statement's own outcome machinery.

The RETRY phrase's SECONDS arm is governed by a DIFFERENT rule and keeps its own truncating rendering: §2023:14.7.9.3
GR2 stores the timeout period through an implicit COMPUTE **without** the ROUNDED phrase into a `9(n)V9(m)`
temporary. One clause, two arms, two roundings — see `FILES_DESIGN.md` **D8**.

**Rationale.** `FromDouble` saturates at `Int128.MaxValue`, and the store then rescales
ws→receiver scale, which DIVIDES the sentinel back down. The receiver's digit-capacity check — the one mechanism
that would raise the size error — therefore never sees it, which is why the saturation would be SILENT rather than
loud. The flat `max(Scale, 9)` needed `receiverIntegerDigits + 9` digits where Int128 supplies 38, so a `PIC 9(31)`
receiver was two digits short: `COMPUTE R = FUNCTION EXP(70)` stored 0170141183460469231731687303715 — wrong by a
factor of ~15 — and reported NO SIZE ERROR. The cap restores BOTH halves of the contract, and the second is what
makes it sufficient rather than merely better: a value that fits cannot saturate, and a value that does not
saturates to a sentinel that STILL exceeds the receiver after the rescale, so the store raises the size error
condition (§2023:14.7.5 case 5 — a native intermediate outside its implementor-defined range, that range being declared
checked under §2023:8.8.1.3). The checked landing does not rely on the sentinel at all: a
value past the `Int128` carrier RAISES EC-SIZE-TRUNCATION (`CobolFloat.BeyondCarrier`), because a saturated
sentinel is invisible to a receiver whose capacity IS the carrier (a 16-byte COMP-5: `COMPUTE R = FUNCTION
VARIANCE(A, 1)` stored 2^127 - 1 and took NOT ON SIZE ERROR). The cap still matters: it keeps a value that fits the
receiver inside the carrier at the working scale, so "past the carrier" is exactly "fits no receiver".

Rule (b) is the half no working-scale choice can reach, because with no receiver there is no scale to quantize TO
and the `ws = 9` stand-in was arbitrary. §2023:15.4.1 leaves "the characteristics and representation of the returned
value" to the implementor under native arithmetic, and **WiseOwl COBOL's determination is that the §2023:15.4.1 float
family's returned value IS a binary64** — the quantization is part of the TRANSFER into a fixed-point receiver
(§2023:14.6.8), not part of the value. Every consumer of a receiver-less numeric already had a `Real` arm and is more
correct on it: a relation compares natively (§2023:8.8.4.2.4, the arm a COMP-2 operand already took), the text channel
renders through the one `CobolFloat.Display` a float ITEM uses (§2023:14.9.11.4 GR1), and a MOVE source lands through
`CobolFloat.ToScaledUnchecked` at the receiver's scale — no sentinel is ever stored as a value. This is also what `docs/CONFORMANCE.md`
had ALREADY documented ("a FLOAT-valued function renders through the same shortest-round-trip `CobolFloat.Display`
a COMP-2 item does, so the function and an item holding its value agree"); the working-scale form silently broke
it, printing `2.000000000` for `FUNCTION SQRT(4)` against a determination that says "no zero padding", and
printing the saturation sentinel outright for `FUNCTION EXP10(31)`.

**Blast radius, measured.** The cap BINDS only past 29 integer digits (below that `38 − intDigits ≥ 9` and the
float floor still wins), so no ordinary picture changed; the whole Conformance corpus moved exactly one golden,
`da2_function_as_text`, and it moved TOWARD its own stated determination.

**Rejected alternatives.** (a) Widen the clamp constant — REJECTED and provably impossible: at ws = 9 a 31-digit
receiver needs 40 digits and Int128 supplies 38, whatever constant is chosen. (b) Raise inside `FromDouble` —
REJECTED: it cannot see a receiver, the capacity check already reports the condition correctly, and raising there
would convert an EC-SIZE-TRUNCATION into an EC-SIZE-OVERFLOW with different fatality for no gain. It would also
abort legal source in the receiver-less case (`DISPLAY FUNCTION EXP10(31)`), which is worse than rejecting it.
(c) Encode "receiver-less" as `IntegerDigits == 0` — REJECTED: an all-fraction receiver (`PIC V9(9)`) also has
zero integer digits but DOES define a quantization scale, hence the separate `Receiverless` flag.

Goldens: `pb13_float_quantize_headroom` (the two cases the queue carried) and `pb13_float_quantize_siblings` (the
four the sibling sweep found, `**` included — it reaches the same quantizer and carried the identical defect).

### D20. A float returned value is quantized ONLY where it is transferred to a fixed-point resultant, and there it takes the STATEMENT's rounding decision, ONCE, at that identifier's scale (`ReceiverContext.FloatLanding(finalTransfer)`).

**Decision.** The float→fixed quantizer's SCALE and its ROUNDING MODE are one decision, taken in one place:

- **The final transfer** — the quantized value IS the value transferred to a single resultant identifier
  (`NumericRenderer.Outermost`, the same question `Divide` asks) — lands at **the resultant identifier's scale
  with the statement's own ROUNDED mode**. §2023:14.7.4.1: "If, after decimal point alignment, the number of places in
  the fractional part of the result of an arithmetic operation is greater than the number of places provided for
  the fraction of the resultant identifier, truncation is relative to the size provided for the resultant
  identifier." §2023:14.7.4.3 GR2: "If the ROUNDED phrase is not specified, execution is as if ROUNDED MODE IS
  TRUNCATION had been specified." Landing AT that scale also makes the store's rescale the identity, so no second
  rounding can contradict the first.
- **A nested intermediate is NOT QUANTIZED AT ALL** — it keeps its binary64 and the expression continues in
  IEEE binary64 (D16's `CombineCore` `Real` lane). There is no transfer here, so there is no scale to quantize
  TO; §2023:14.7.4.3's per-mode rules each bind to "the resultant identifier" and the single receiver store performs
  the one rounding.
- A **float receiver** and a **receiver-less** render keep the binary64 for the same reason (D18 b), and
  `FloatLanding` now answers that too — see "The receiver-shape half is folded in" below.
- A **floating-point numeric-edited** resultant (`FloatEdited`, data-model design D21) is never a final transfer for this
  purpose: it has no fixed fraction scale to round at, so it keeps the binary64 and the store normalizes it into the
  mask and rounds the significand by the receiver's mode (landing it at the ≥ 9 working
  scale with truncation first would make `SQRT(1.5241383936E-24)` into `+9.999E+99` display +0.000E+00).

Two consumers, one rule: `Binary64FunctionRenderer.RenderFloatNative` (the §2023:15.4.1 float family) and
`NumericRenderer.Power` (native `**`). `NumericResults.FromDouble` takes the mode as a
REQUIRED parameter — no default — so a new call site must decide rather than inherit.

**A nested operand keeps its binary64.** Landing a nested intermediate at the
≥9 capped working scale with truncation, which truncates the returned value one digit too early and lets every
operation above it propagate the loss. ONE binary64 then gave TWO answers depending only on how it reached the
expression: `COMPUTE R = FUNCTION SQRT(3) * 2` into `PIC 9V9(9)` gave 3.464101614 where `C2 * 2` with
`C2 = FUNCTION SQRT(3)` gave the correct 3.464101615; `FUNCTION SQRT(10) ** 2` gave 9.999999998 against
10.000000000; a chain of three lost three digits. §2023:15.4.1 forbids the split outright, and the RELATION channel,
which never quantized, already agreed with the COMP-2 item — the arithmetic channel was the one arm out of step.

**Guard digits were REJECTED, and the reason is structural.** The obvious repair is `Divide`'s: a nested quotient
carries D2's guard digits (`CobolNum.NestedQuotientGuardDigits`). It does not transfer, because `Divide` clamps its guard against ITS OWN radix
alignment, which it knows, while a LANDING cannot know how many multiplications sit above it. At guard 14 a
nested float operand lands at scale 23 and `FUNCTION SQRT(10) * FUNCTION SQRT(10)` multiplies two scale-23
operands into a scale-46 product — past the 38-digit Int128 carrier, where the unchecked no-phrase store WRAPS.
Keeping the binary64 removes the question instead of tuning it, and makes §2023:15.4.1's identity hold BY
CONSTRUCTION across the arithmetic, relation, text and MOVE channels.

**The receiver-shape half is folded in.** `FloatLanding` returns a `FloatLandingDecision` — `Binary64`, or
`At(scale, mode)` — rather than a bare `(scale, mode)` pair, because while "do not quantize" had nowhere to live
BOTH consumers wrote the receiver-shape test out for themselves (`Receiver.Real || Receiver.Receiverless` in
`RenderFloatNative`, `b.Real || e.Real || _rcv.Real || _rcv.Receiverless` in `Power`), and neither private copy
would learn about the nested case: this codebase's recurring two-arm shape.
`NUMVAL-F` does NOT consult the decision — it is not a binary64 at all: its value is the EXACT decimal parse in
every channel (§2023:15.69.4 RV2's approximation resolved to r3's value), landed by the SDIDI rules.

**Rationale.** The quantizer hard-coded `NearestAwayFromZero` at a working scale in BOTH
positions while the MOVE channel (`CobolFloat.ToScaledUnchecked`) had always taken the receiver's mode at the
receiver's scale. The two channels land the SAME value, so what
remained was purely a mode difference — and it was a wrong answer: with `S PIC 9V9(9)`,
`MOVE FUNCTION SQRT(3) TO S` gave 1.732050807 (§2023:14.6.8.2 GR4) and `COMPUTE S = FUNCTION SQRT(3)` gave
1.732050808, one returned value landing two ways in one receiver, which §2023:15.4.1 forbids ("the returned value is
the same for all instances of a given function within a single execution of the runtime element so long as the
value and order of the arguments, the collating sequence, and the locale are unchanged").
`FUNCTION SQRT(0.9999999999)` into `PIC 9V9` split across a whole tenth, 0.9 against 1.0. The same hard-coding
made the ROUNDED phrase a **no-op** on the entire family — `COMPUTE S ROUNDED` and no-phrase `COMPUTE S` both
answered 1.732050808. A COMP-2 item holding the identical binary64 was already correct in all four positions,
which is what identified this as the codebase's recurring two-arm shape with one arm fixed.

**Hazard H2 is RETIRED.** `FromDouble`'s "rounding is strictly the better approximation" rationale (truncation
turns the double artifact `LOG10(1000) = 2.9999999999999996` into 2.999999999) is a statement about the returned
VALUE, which §2023:15.4.1's last paragraph does leave to the implementor. The rounding of the TRANSFER into a resultant
identifier is not left to the implementor: §2023:14.7.4.1 and §2023:14.7.4.3 fix it, and §2023:8.8.1.3's native latitude ("Native
arithmetic is an implementor-defined method of evaluating an arithmetic expression, an arithmetic statement, the
SUM clause, and all integer and numeric functions") reaches the INTERMEDIATE, not that transfer. When the two
readings collide, §2023:15.4.1's identity sentence outranks the approximation preference — and a program that wants the
rounded landing now writes ROUNDED and gets it.

**ROUNDED MODE IS PROHIBITED is the landing's own rounding decision, in every form.**
§2023:14.7.4.3 GR7 — "If the PROHIBITED phrase is specified, and the arithmetic value cannot be represented exactly
in the resultant identifier, the EC-SIZE-TRUNCATION exception condition is set to exist, the size error condition
exists, and the content of the resultant identifier is unchanged" — does not depend on checking. A final transfer
lands AT the resultant identifier's scale, so the store's rescale is the identity and only the landing's rounding
sees the discarded fraction; PROHIBITED is therefore never a rounding DIRECTION. The ONE rounding decision,
`RoundingRule`, raises `CobolSizeError.ProhibitedInexact` for it from `RoundingRule.StepOf`, which every
lane asks only once it knows the value is inexact: the scaled carrier's divide kernels (`RoundDiv`, `LandQuotient`,
through `RoundingRule.Bumps`; so `Rescale`, `Store`, `RescaleStoreCap`, `Divide`, `CobolFloat.TryExactScaled` and
`NumericResults.FromDouble` all raise), `CobolExact`'s quotient, and the SDIDI's `DecUnscaled.RoundFromRemainder`
(`ToUnscaled`, `MulAtScale`'s `TransferWide`, `CobolWide.ToUnscaled`) — and the two float resultants raise from their own outcome (`FloatResultant`'s
unchecked entries, `FloatEdit.FormatFloatStore`). A Try form (`TryStore`, `TryStoreU`, `FloatResultant.TryFrom*`,
`TryFormatFloat`) answers false instead. So one mechanism serves every receiver category, carrier and statement:
under a SIZE ERROR phrase or EC-SIZE checking the statement's own catch takes the raise and sets the flag; with
neither, `SizeErrorScope.KeepsOnProhibitedInexact` wraps a PROHIBITED receiver's compute-and-store in a try that
catches THAT condition alone, so the receiver is unchanged and the statement goes on (CONFORMANCE.md DOC-A.1-70). The
try is ONE emitted shape, `SizeErrorScope.ProhibitedInexactKeep`, and its other caller is the report's implicit
COMPUTE (§2023:13.18.53.4 GR2 / §2023:13.18.54.4 GR4): `ReportLineEmitter.FieldImage` forms a PROHIBITED printable item's image
inside it over a local holding the item's unchanged content, SPACES, because the compose runs outside every
statement's EC-SIZE checking (uncaught, the raise would end the run unit).
**No other landing carries the rule:** there is no `CobolNum.DivideOrThrow`, no `checkedLanding`-gated raise in
`FromDouble`, no `checkedTransfer` mask in `TransferWide` and no `CobolFloat.InexactAtScale` gate at the top of
`StoreArith`. A gate that tests a binary64 value before the store lands it exists only for a checked statement, and
unchecked, every one of those landings would store the value cut, while the standard-decimal lane, whose rounding table
always raised, would terminate the run unit instead. 
**The rule is of the whole value.** A value farther from zero than the resultant permits (12345 into `PIC 9(3)`) has no exact
representation in it either, so an unchecked store under PROHIBITED never keeps low-order digits: `FixedPointStore.Store` and `StoreU`
answer what `TryStore` answers or raise the same `ProhibitedInexact` (`FixedPointStore.ExactOnly`), the carrier's landings raise it for a
value past the carrier (`Int128Landing`, `CobolFloat.ToScaled`, `RescaleStoreCap`), the float resultants for their overflow
outcome, and a numeric-edited image is formed by its Try format (`NumericMove.EditedOrProhibited`). A negative value stored in an
unsigned resultant is the magnitude rule's in every mode (§2023:14.9.25.4 GR6 d 2 b), not this one's.

**No landing clamps to a function's codomain.** A clamp on this landing for the functions whose §15.x.4 rule bounds the
returned value (ACOS, ASIN, ATAN, RANDOM, FRACTION-PART), cutting a ROUNDED landing back inside the bound, would read a
rule on the RETURNED value (§2023:15.4's temporary, which the binary64 always satisfies) as a rule on the RESULTANT IDENTIFIER, whose value §2023:14.9.8.4 GR2 gives to §2023:14.6.8, §2023:14.7.4 and §2023:14.7.5:
`COMPUTE R ROUNDED = FUNCTION ACOS(-1)` into `9V9999` would store 3.1415 where §2023:14.7.4.3 GR4 gives 3.1416, while
`FUNCTION ACOS(-1) + 0` (the nested arm) and the standard-decimal arm store 3.1416, and RANDOM ROUNDED into a
`V9(4)` receiver would store a silent .9999 where the rounded 1.0000 is a §2023:14.7.5 size error. So no clamp exists: every
function of the family lands through the one `FromDouble`. The goldens are
`14.7.4-ROUNDED/pb3829_rounded_bounded_function_modes` (every rounding mode over ACOS, ASIN and ATAN into receivers
whose nearest value lies above and below the bound, and a trailing-P receiver) and
`15.10.4-Returned-value-rule/pb65_bounded_returned_value_landing` (its ROUNDED legs assert the rounded value past the bound).

Goldens: `pb647_float_landing_mode` at 2002/2014/2023; `conformance:cases/_unassigned/pb653_nested_float_operand` (the four channels agree
on one binary64); `conformance:cases/_unassigned/pb653_nested_float_rounded_mode` (the eight modes over a nested-float expression, the
exact-half tie, and PROHIBITED seeing the whole value); `conformance:cases/_unassigned/pb654_prohibited_gate_one_evaluation` (one
initial evaluation, measured through RANDOM's sequence position; the gate over an edited resultant);
`conformance:cases/_unassigned/pb653-nested-float-rounded-mode-below-2014` (COBOL0803).

## C# mapping

DATA-DIVISION → CLR storage type:
- `01 N PIC 9(5).`            → `long N;`            (unscaled; 5 digits ≤ 18)
- `01 B PIC S9(4)V99 COMP-3.` → `long B;`            (unscaled = value×100; scale=2 metadata)
- `01 W PIC S9(31).`          → `Int128 W;`          (>18 digits — legal only at `--std ≥2002`; a >18-digit picture is a compile diagnostic at `--std 85`)
- `01 H PIC 9(18) COMP-5.`    → `long H;`            (unsigned; ≤18 digits → long, >18 → Int128; width bounded by binary-wrap) ; `S9(9) COMP-5` → `long`
- `01 R PIC S9(7)V9(2).`      → `long R;`            (DISPLAY signed; SignKind=TrailingOverpunch metadata)
- `01 F COMP-1.`              → `float F;`  ; `COMP-2` → `double`
- `01 E PIC ZZ,ZZ9.99-.`      → `string E;`          (numeric-edited image)

PROFILE (compile-time emitted once per item, runtime carrier):
```csharp
public readonly record struct NumProfile {
  public required int Digits; public required int FractionDigits;
  // no separate P fields — FractionDigits IS the net signed scale (V-fraction + leading-P − trailing-P; may be NEGATIVE)
  public required bool Signed; public NumericSign SignKind;   // POSITION of the sign
  public SignEncoding SignEncoding;                  // CHARACTER SET of a fused sign (--sign-encoding, D5)
  public required NumericTruncation Truncation;      // CAPACITY: where SIZE ERROR bites
  public required NumericByteForm ByteForm;          // REPRESENTATION: what the item occupies at a byte boundary (D17)
  public int StorageLength;                          // the exact byte width Binary/Packed/PackedNoSign lay out
  public int FractionScale => FractionDigits;   // signed; CobolNum.Rescale handles a negative scale natively
}
public enum NumericSign { TrailingOverpunch, LeadingOverpunch, LeadingSeparate, TrailingSeparate, BinaryMinus }
public enum SignEncoding { Ibm = 0, Ascii }   // the two documented over-punch conventions (A.1 items 177/178)
// The PINNED byte representations (implementor-defined by §2023:13.18.60.4 GR4/GR7/GR11/GR12 — D17):
//   None         reaches no byte image at all (USAGE INDEX) — a codec handed one rejects it LOUDLY
//   Zoned        USAGE DISPLAY: one byte per digit position, sign per SignKind x SignEncoding
//   Binary       two's complement, BIG-ENDIAN, StorageLength bytes (1-2-4-8 by digit count)
//   Packed       BCD, two digits per byte, trailing sign nibble 0xC/0xD (0xF unsigned) — Digits/2+1 bytes
//   PackedNoSign the 2023 WITH NO SIGN form: digit nibbles only — ceil(Digits/2) bytes
public enum NumericByteForm { None = 0, Zoned, Binary, Packed, PackedNoSign }
```

INTERMEDIATE CARRIER + ENGINE (conceptual — realized per D1 as Int128-typed `NumX` expressions + `CobolNum` kernels):
```csharp
public readonly record struct CobolInt(Int128 Unscaled, int Scale) {
  public static CobolInt FromStorage(long v, int scale)  => new(v, scale);
  public static CobolInt FromStorage(Int128 v,int scale) => new(v, scale);
  public static (CobolInt,CobolInt) Align(CobolInt a, CobolInt b){
     int s=Math.Max(a.Scale,b.Scale);
     return (new(a.Unscaled*Pow10(s-a.Scale),s), new(b.Unscaled*Pow10(s-b.Scale),s)); }
  public static CobolInt Add(CobolInt a,CobolInt b){var(x,y)=Align(a,b);return new(x.Unscaled+y.Unscaled,x.Scale);}
  public static CobolInt Sub(CobolInt a,CobolInt b){var(x,y)=Align(a,b);return new(x.Unscaled-y.Unscaled,x.Scale);}
  public static CobolInt Mul(CobolInt a,CobolInt b)=> new(a.Unscaled*b.Unscaled, a.Scale+b.Scale);     // scale sums
  public static CobolInt Div(CobolInt a,CobolInt b,int guardScale,CobolRounding m){             // explicit guard
     int exp=b.Scale+guardScale-a.Scale; Int128 num=a.Unscaled,den=b.Unscaled;
     if(exp>=0)num*=Pow10(exp);else den*=Pow10(-exp);
     return new(RoundDiv(num,den,m), guardScale); }                                              // b==0 → caller SIZE ERROR
}
// TryStore: rescale to receiver.FractionScale (ROUNDED), capacity-check by discipline, false=ON SIZE ERROR
public static bool TryStore(CobolInt v, in NumProfile r, CobolRounding m, out Int128 stored);
```

BACKEND NOTE (dual backend, three back ends, each its own assembly (DESIGN-backend-abstraction §3)): `CobolNum`/`CobolInt`/`CobolEdit` are the backend-NEUTRAL runtime contract — the bound tree carries the structured operation (operands, scales, ROUNDED mode, receivers) and each `CodeGenBackend` (Roslyn C# primary; Cecil and SRM CIL, which print the same emit tree as IL) renders calls to the same runtime API. The snippets below are the Roslyn rendering, not the semantic definition.

GENERATED C# for `COMPUTE GROSS ROUNDED = RATE * HOURS + BONUS ON SIZE ERROR PERFORM E.` (RATE S9(3)V99, HOURS 9(3)V9, BONUS 9(5)V99, GROSS S9(7)V99):
```csharp
if (FixedPointStore.TryStore((((Int128)(RATE)) * ((Int128)(HOURS)))                          // scale 3
        + CobolNum.RescaleEscape((Int128)(BONUS), 2, 3, CobolRounding.Truncation),          // aligns to 3
        3, P_GROSS, CobolRounding.NearestAwayFromZero, out var __g)) GROSS=(long)__g;
else { /* PERFORM E */ }
```

DISPLAY of a signed item `DISPLAY R` (R = -150, PIC S9(4) trailing overpunch):
```csharp
Console.WriteLine(ZonedImage.FormatDisplaySigned(R, P_R));   // → "015}"  ({/} table, last digit overpunched)
```
NUMERIC-EDITED MOVE `MOVE AMT TO E` (E = ZZ,ZZ9.99-):
```csharp
E = CobolEdit.Format((Int128)(AMT), 2, __EditMasks.M0);   // static readonly EditMask M0 = new EditMask("…", null)
```
IS NUMERIC on a DISPLAY field (the only nontrivial class test — magnitude+sign image are validated against PIC):
```csharp
if (NumericImage.IsNumericImage(rawImage, P_X)) ...
```

## Edition gating & diagnostics (G1 — four compilers in one)

`cobol.exe` targets ISO COBOL 1985 / 2002 / 2014 / 2023 via `--std 85|2002|2014|2023`. Every edition-varying construct carries TWO co-equal obligations: (1) the complete per-edition ISO-spec behavior in every edition that HAS it; (2) the correct DIAGNOSTIC in every edition that LACKS it (not-yet-introduced or removed). Tests (NIST etc.) only VERIFY; they never SCOPE. Derive each gate from `specs/ISO_COBOL_2023.md` (Annex E) + `docs/VERSION_CHANGE_REFERENCE.md` (the 130-row edition-change checklist — 2002→2023 deltas ONLY; it has NO 85→2002 rows, so derive 85↔2002 gating from the 2002 standard / the ISO2023_CONFORMANCE_PLAN M2 catalog), and land each as (construct × edition) cases in the VERSION TEST MATRIX (`docs/VERSION_TEST_MATRIX_DESIGN.md` — the (construct × edition) matrix; Phase 0 done). Known gates in this subsystem:

- **PICTURE digit ceiling — 18 (1985) vs 31 (2002+)**: `PIC S9(31)` (the `Int128` storage tier) is legal only at `--std ≥2002`; under `--std 85` any picture >18 digits is a compile diagnostic. The long→Int128 boundary is edition-reachable only at ≥2002.
- **Composite-of-operands limit — 18 digits at 85 (§1985:VI.6.4.4 SR2), 31 from 2002 (§2023:14.7.7 SR2)**: the compile-time threshold is `EditionInfo.MaxDigits`, the same ceiling as the PICTURE digit count, and the members the composite superimposes are edition-specific too. At 85 ADD and SUBTRACT use every operand (§1985:VI.6.6.3 SR3 a, §1985:VI.6.26.3 SR3 a; format 2 less the GIVING items), MULTIPLY and DIVIDE the RECEIVING items only (§1985:VI.6.20.3 SR3, §1985:VI.6.11.3 SR3, DIVIDE except REMAINDER); `ArithmeticCompositeRule.CheckComposite` takes `CompositeMembers.ReceivingItems85` from those two binders. The earlier claim that CCVS-85 NC101A (MULTIPLY 9(3)V9(3) BY 9(18), 21 digits over all operands) refutes an 85 cap of 18 applied the 2023 composite to a 1985 statement: its 1985 composite is the one 9(18) receiver.
- **ROUNDED MODE IS / the 8 modes / DEFAULT ROUNDED (§2023:11.9.6) / INTERMEDIATE ROUNDING (§2023:11.9.11) — 2014+**: at `--std 85|2002` bare ROUNDED means the single nearest-away-from-zero rounding, and `ROUNDED MODE IS …` + those OPTIONS clauses are not-yet-introduced diagnostics. 2014→2023 behavior delta: rounding raises EC-SIZE-TRUNCATION only under PROHIBITED (`VERSION_CHANGE_REFERENCE.md` row 53).
- **ARITHMETIC clause — LIVE (P10 Step 12)**: `NATIVE`/`STANDARD` are 2002 introductions (rows `options-paragraph-2002` / `options-arithmetic-native-2002` / `arithmetic-standard-2002`; the edges quoted from the edition texts: §2002:F.2 item 4 adds the STANDARD phrase, §2014:F.2 item 2 makes it obsolete, §2023:E.2 item 21 removes it), `STANDARD-BINARY`/`STANDARD-DECIMAL` 2014+ keyword rows on the `VisitArithmeticMethod` arm; at 2023 `STANDARD` is REMOVED (row 28 — 0807, error strict / warning permissive) and it is OBSOLETE-flagged (0903) at 2014; `STANDARD-BINARY` is OBSOLETE at 2023 (row 116) and documented-unsupported everywhere (COBOL0806 — distinct from the edition gates). The 2014-only OPTIONS clauses carry their own 0900 rows (`options-default-rounded/-intermediate-rounding/-entry-convention/-float-binary/-float-decimal/-initialize-2014`). At `--std 85` the whole paragraph is not-yet-introduced (0804).
- **BINARY-CHAR/SHORT/LONG/DOUBLE usages — 2002+** (they lower to the COMP-5 binary-wrap discipline); diagnosed at `--std 85`. **LIVE:** PICTURE-less native 1/2/4/8-byte two's-complement integers (SIGNED default / UNSIGNED widens), BinaryCapacity truncation, implied DISPLAY digit width 3/5/10/19·20; introduction gate COBOL0900 below 2002, PICTURE prohibited COBOL0870 (§2023:13.16.3 SR8). COMP-5 itself is an extension — document its per-dialect availability.
- **EC-* exception conditions (EC-SIZE-*) — 2002+**: at `--std 85` only the ON SIZE ERROR phrase semantics exist; EC names/TURN must not surface.

(Verify every edition attribution above against the spec's Annex E / the edition record before wiring the gate — the spec, not this list, is authority.)

## Hard problems

### Int128 escape boundary: EVERY arithmetic operation on the intermediate, not only MULTIPLY (§2023:14.7.5 rule 5).

**The governing rule.** §2023:8.8.1.3 makes native arithmetic implementor-defined; this design defines the intermediate as unscaled `Int128` and declares its range **CHECKED**, which is precisely the precondition of §2023:14.7.5 rule 5 — *"if native arithmetic is in effect and the implementor defines that the range of values allowed for the intermediate data item is to be checked, when an arithmetic operation on the intermediate data item would cause the new value to be outside of the allowed range"*. The declaration holds where EC-SIZE-OVERFLOW is taken, by the SIZE ERROR phrase or by EC-SIZE checking: a sum, a difference, a negation or an exact function's value that leaves the carrier is then the size error condition, which lands on `ON SIZE ERROR` leaving the receiver unchanged (§2023:14.7.5 rule 1) or raises EC-SIZE-OVERFLOW. Where it is not taken, the range is not checked and the value is exact on the wide form (`NumericLanes.Additive`, `Negation`; `IntrinsicCarrierRules.ValueMayPassTheLane`; `NumericRenderer.InCheckedRange`; DOC-A.1-179). An operation whose digit bounds prove that it stays in the carrier is the bare `Int128` operator either way. **A wrap is never an answer** — §2023:15.4.1 asks at worst for "an implementor-defined approximation", and a sign-flipped value approximates nothing.

⛔ **The guard is not for MULTIPLY alone.** A guard written for products only would leave the intrinsic family's ADD and SUBTRACT unguarded: MEDIAN/MIDRANGE, SUM's `s += x` and RANGE's `max - min` would wrap — `FUNCTION SUM` would store a sign-flipped value through an `ON SIZE ERROR` phrase that was NOT taken, and `FUNCTION RANGE` would return a NEGATIVE range, a value §2023:15.76.4 RV1 cannot produce. The policy is per-OPERATION: `NumericResults.cs#SizeEscape` is the one raise site, with `ExactAdd` / `ExactSub` / `ExactMul` beside it; every exact-carrier entry point is guarded or explicitly exempted.

⚠ It is per-site `checked`, deliberately NOT `<CheckForOverflowUnderflow>` on the Runtime project: binary-field stores and truncation paths wrap MODULARLY on purpose (§2023:13.18.40, §2023:14.9.25.4 GR6) and a project-wide switch would turn every one of those conforming wraps into an exception.

Statement arithmetic (ADD/SUB/MUL/DIV with GIVING) enforces the composite-of-operands limit (31 digits; 18 at --std 85) at COMPILE time (§2023:14.7.7 rule 2) → guaranteed to fit Int128, no runtime check needed. COMPUTE expressions have NO composite-of-operands limit (§2023:8.8.1.2 rule 7 — that clause is about the composite limit and nothing else; it is **not** the escape boundary's citation, so a wrong § must not reach user-visible message text): compute in Int128; before each Mul, if both operand digit-counts sum > 38, raise EC-SIZE-OVERFLOW. A future >38-digit need is the only thing that would force a wider carrier — explicitly out of v1 scope and flagged.

### DIVIDE intermediate/quotient scale — the one scale `decimal` auto-picked that Int128 forces explicit.

Mined from legacy ArithmeticLowerer.LowerDivide: it divides into a `decimal` accumulator (28-29 sig digits) then rescales to the receiver only on the final store. Reproduce with guardScale = max(receiver scales, operand scales) + DIV_GUARD_DIGITS(=14); RoundDiv at guardScale, then TryStore rounds once to the receiver scale per the ROUNDED mode. REMAINDER (DIVIDE…REMAINDER): quotient truncated to GIVING's fraction-digits (NOT rounded), remainder = dividend − quotient×divisor at the GIVING scale (legacy ComputeCobolRemainder / IrCobolRemainder uses givingFracDigits, no rounding).

**The subsidiary quotient's sign is the edition's (`DivideRemainderEmitter.UnsignedSubsidiary`).** From 2002 it is always signed (§2002:14.8.11.3 GR6c, §2023:14.9.12.4 GR6c); at --std 85 §1985:VI.6.11.4 GR6 gives the intermediate field "the same presence or absence of a sign as the quotient (identifier-3)", so an identifier-3 with no sign (`PicInfo.HoldsSign` false: no `S`, no `+ - CR DB` in an edited mask) forms the remainder from the absolute value of the quotient, whatever lane formed it: `DIVIDE -11 BY 3 GIVING PIC 9 REMAINDER` gives -20 at 85, -2 from 2002.

**DIVIDE ... GIVING ... REMAINDER has one kernel per lane (`DivideRemainderEmitter.EmitDivideRemainder`).** §2023:14.9.12.4
GR1/GR7 define the quotient and the remainder as SDIDI expressions under standard-decimal arithmetic and GR6 c) derives the
subsidiary quotient from that quotient by truncation, so the STANDARD / STANDARD-DECIMAL lane forms the quotient
(`CobolDec.Div` over each operand's `DecOperand` lift), the subsidiary quotient (`CobolDec.SubsidiaryQuotient`: truncated
toward zero at the GIVING receiver's scale, every integer digit kept, the significand kept at the quotient's own exponent
so no 38-digit significand enters a 34-digit carrier) and the remainder entirely on `CobolDec`;
the stored quotient is the same SDIDI value, landed by the receiver's own rounding. An unsigned 16-byte dividend in
[2^127, 2^128) or a float dividend past 1.7E+38 therefore reaches the lane exactly as in `COMPUTE`/`DIVIDE GIVING`. The NATIVE lane keeps the exact
Int128 kernel (`CobolNum.Divide` at the receiver's scale) for two scaled senders: its intermediate range
is the checked Int128 (DOC-A.1-179), so an unsigned-wide dividend past 2^127 - 1 is the funnel's size error. A native
sender on the binary64 or SDIDI carrier (a FLOAT-LONG item, a float function's value, a NUMVAL value)
takes `CarriedSubsidiaryQuotient`: the quotient is the very division `DIVIDE ... GIVING` without REMAINDER performs
(`Combine(dividend, "/", divisor)` as the final transfer into identifier-3), taken at the receiver's rounding mode for
the stored quotient and at TRUNCATION for the subsidiary quotient, with no sender quantized first (
landing such a sender truncated at the float working scale would make `ROUNDED MODE AWAY-FROM-ZERO` of 0.12340000000001
store 0.1234 with REMAINDER and 0.1235 without, and 0.09 / 0.30000000000001 truncate to 0.3000 instead of 0.2999). ⛔ The subsidiary quotient has NO DIGIT CAP.
§2023:14.9.12.4 GR6c's "same number of digits ... as identifier-3" governs a quotient that raised no size error, and that
quotient fits identifier-3, so its truncation (never further from zero than the stored quotient, whatever the ROUNDED
mode) has identifier-3's digits already. When the quotient DID meet a size error and the remainder is still stored
(checking not enabled and no SIZE ERROR phrase, ON or NOT: §2023:14.6.13.1.3 GR8, CONFORMANCE.md DOC-A.1-70), the subsidiary quotient
keeps every integer digit, as GnuCOBOL 3.2's `cob_div_quotient` does: `DIVIDE 1003 BY 4 GIVING B REMAINDER R` with B
`PIC 99` stores R = 3, where a PICTURE-digit cap would give 803 (and a cap on a BINARY-CAPACITY
identifier-3 would make `DIVIDE 123456 BY 7 GIVING Q REMAINDER R` into `Q PIC 9(4) COMP-5` 70004 instead of 4).
The native lane's subsidiary quotient carries the quotient's own digit bound (`NumericLanes.QuotientDigitBound`, the
rule the nested quotient states) into the back-multiply.
⛔ **A native sender on the EXACT WIDE form (a nested product or a FUNCTION value past the Int128 carrier, `WideCarrier` /
`ExactCarrier`, no binary64) forms its subsidiary quotient from the operands' EXACT values** (
`DivideRemainderEmitter.TakesExactSubsidiary`, `NumericRenderer.ExactSubsidiaryQuotient`, `CobolExact.SubsidiaryQuotient`): the exact
quotient truncated toward zero at identifier-3's scale with every integer digit, an exact value that GR7's back-multiply and
subtraction keep exact. The stored quotient is the final transfer's, `FinalQuotient`, held to the SDIDI's 34 digits
(`CobolExact.DivToOdd`), and truncating THAT at the scale gave a subsidiary quotient of 34 digits: `DIVIDE FUNCTION ABS (A * A * A + 4321)
BY 1000 GIVING Q REMAINDER R` (A = 10^15 - 1, a 42-digit quotient, a size error at `Q PIC S9(18)` with the remainder still stored,
DOC-A.1-70), so R would not be the 320 that GnuCOBOL's exact `cob_div_remainder` and rule 7 give. The truncation is the nested
quotient's, `CobolExact.TruncatedQuotient`, at the receiver's own scale. The standard-decimal lane and an SDIDI-only native pair keep
the SDIDI's 34-digit quotient (§2023:14.9.12.4 GR1 names the SDIDI expression; DOC-A.1-82 the lane). The STORED quotient of a size error is
still the 34-digit image's low-order digits (a lead, not a rule).

**The subsidiary quotient is identifier-3's SHAPE under truncation, one arm per form (
`DivideRemainderEmitter.SubsidiaryShapeOf`, `SubsidiaryForm`).** §2023:14.9.12.4 GR6c gives it "the same number of digits and the same
decimal point location as" identifier-3, which only a fixed-point item has in the sense the old (scale, digit cap) pair
modelled. A FIXED-POINT identifier-3 keeps its decimal point location, and no digit cap (above). A FLOATING-POINT numeric-edited identifier-3 (`PIC +9.99E+99`)
has a significand of `SigDigits` digits at an exponent and no decimal point location, so its subsidiary quotient is the
quotient truncated to those digits at its own exponent: `FloatEdit.TruncateToFloatShape`, the very normalization its store
performs (`NormalizeFloat`, shared with `FormatFloatCore`, so a value past the exponent's range is the pinned saturated
content and one nearer to zero than the item holds is zero, as the store leaves them). A BINARY floating-point identifier-3
(COMP-1/2, FLOAT-SHORT/-LONG ...) has a format, and its subsidiary quotient is the quotient truncated toward zero into it:
`FloatResultant` under TRUNCATION (the item's own store landing: an SDIDI quotient exactly, a native
binary64 quotient as itself for binary64 or truncated to binary32); the remainder is then the SDIDI
expression (standard-decimal) or the binary64 one (native, DOC-A.1-123). A floating-point identifier-3 takes
`CarriedSubsidiaryQuotient` in every mode, because the Int128 kernel truncates at a scale it does not have. ⛔ The stored
quotient is `FinalQuotient`, the one former `DIVIDE ... GIVING` itself uses (§2023:14.9.12.4 5) b), 6) b)), and the subsidiary
quotient is derived FROM it, never the other way round.

### Mixed float/fixed arithmetic and the COMP-1/COMP-2 capacity bypass.

Type-classify each arithmetic sub-expression: if any operand is float-usage, the sub-expression evaluates in `double` (IEEE), and the final store to a fixed-point receiver converts double→CobolInt at the receiver scale with the ROUNDED mode (legacy StoreArithmeticResult guards `if Usage is Comp1/Comp2 skip scaling`). A pure-fixed sub-expression stays Int128. The 31-digit composite limit applies only to the non-float operands (rule 2b). COMP-5 stores in its exact native width and bounds by two's-complement (binary-wrap), not by digit count.

### MOVE numeric→numeric rescale across different scales/usages without going through arithmetic.

MOVE is value-preserving with receiver-scale alignment (ISO §2023:14.9.25): load sender as CobolInt at its scale, TryStore into the receiver (rescale to receiver FractionScale — TRUNCATION rounding for a plain MOVE, never ROUNDED; high-order truncation per receiver Digits; unsigned receiver drops sign = stores magnitude, §2023:14.9.25.4 GR6.d.2.b). A scaled→integer MOVE drops the fraction (truncate). DISPLAY↔COMP↔COMP-3 differ only in external image/capacity, not value — the same TryStore covers all, then the receiver's encoder (overpunch for signed DISPLAY, packed for COMP-3) renders the image.

### P scaling (leading and trailing) in store, divide, and edited-format paths.

MODEL: a single signed scale (rather than two P fields — this removes a derived getter and a second source of truth). `NumProfile.FractionDigits` IS the net signed scale (V-fraction + leading-P − trailing-P, may be NEGATIVE; ISO §2023:13.18.40) and `CobolNum.Rescale` handles a negative scale natively. Leading P deepens the scale (point left of every digit); trailing P makes the scale negative — stored digits are multiples of 10^|scale|, and ScaleAndRound must round to that 10^P grid (legacy clean ScaleAndRound: shift by +trailingP, round to integer units, multiply back). Port the grid-rounding into CobolInt and into CobolEdit (legacy FormatByEditPattern divides absValue by 10^trailingP before building digits). Capacity counts only the explicit '9' digits, not the P positions.

### Comparison scale-alignment (IF A = B, A > B) across operands of different scale/usage/sign.

Comparisons are on algebraic value (ISO §2023:8.8.4.2). Load both operands as CobolInt, Align to common scale, compare the Int128 unscaled values (sign included). A numeric-vs-numeric comparison NEVER goes through the receiver-truncation path (no capacity loss). A numeric-vs-alphanumeric/figurative comparison compares against the numeric value of the literal/ZERO. Equal magnitude with +0/−0 compares equal (signs of zero are the unique value 0).

### IS NUMERIC / IS NOT NUMERIC class condition on a DISPLAY field (and the sign-image validity).

For a typed numeric field the value is always a valid number, so IS NUMERIC is trivially true UNLESS the field can hold an externally-set image (REDEFINES over alphanumeric, file input, ACCEPT). For those the test validates the character image against the PIC: every position a digit, the sign position a valid sign for the SignKind — and, for a fused sign, for the program's `SignEncoding`, which is what §2023:8.8.4.4.4 GR3n.1.a's closing "Valid operational signs are defined in 13.18.52, SIGN clause" delegates (D5; the predicate asks `ZonedSign.IsSignCharacter`, never a literal character range — a literal one would be a second copy of the tables and could only answer for one convention). That image validation is `NumericImage.IsNumericImage`, used only on the byte-boundary/redefines cases.

### ON SIZE ERROR semantics across multiple receivers and the initial-evaluation step (ISO rule 4, p595).

Two-phase per the spec: (a) evaluate the expression into the intermediate CobolInt — if SIZE ERROR here (Int128 overflow / exponentiation EC), NO receiver changes and the ON SIZE ERROR imperative runs. (b) store left-to-right into each receiver via TryStore — if a single receiver overflows, only THAT receiver is left unchanged and processing continues to the next receiver; ON SIZE ERROR runs if ANY store failed. Generated C# accumulates a `bool __sizeErr` across the per-receiver TryStore calls and branches once at the end. A COBOL-85 statement without the phrase declares no flag unless a store reads it (`SizeErrorScope.EmitArith`).

## Edge cases

- Negative value MOVEd to an UNSIGNED receiver stores the magnitude (ISO §2023:14.9.25.4 GR6.d.2.b) — TryStore returns the signed value, the receiver's encoder/storage drops the sign; for the unscaled-long storage this means the stored long is Math.Abs (but watch long.MinValue: use %Pow10(digits) before abs, as the legacy FormatUnsignedDisplay does).
- +0 and −0 are the unique value 0 for sign tests and comparison (SDIDI NOTE 1); an all-zero magnitude with a negative overpunch must still test as zero and as NOT negative.
- DISPLAY of a zero value in a signed trailing-overpunch field: last digit '0' positive → '{' (e.g. PIC S9(4) value 0 → "000{"), NOT "0000" — confirmed by legacy table.
- Numeric-edited zero with floating $ or Z across the whole field and no fixed 9 → entire field blanked to spaces (or '*' under check-protect); but if any fixed 9 exists the zeros print. BLANK WHEN ZERO overrides to all-spaces regardless. ⛔ BOTH tests ask for THE VALUE BEING STORED (§2023:13.18.8.4 GR1; §2023:13.18.40.5 GR7 b "the value of the data to be stored"), i.e. the value AFTER §2023:14.6.8.2 GR5's "further alignment, zero fill or truncation" of a numeric-edited receiver — so both live after the mask rescale in `CobolEdit.Render`, and `MOVE 0.4 TO PIC ZZZ9 BLANK WHEN ZERO` blanks exactly as `COMPUTE` of the same value does.
- Asterisk check-protect (*): suppressed positions AND the comma/B insertion chars inside the floating zone become '*', but the decimal point stays '.' (legacy pass-2 logic).
- DECIMAL-POINT IS COMMA swaps the roles of '.' and ',' in both the picture interpretation and the edited output. **CURRENCY SIGN is a SET, and the currency STRING may have any length (§2023:12.3.7.3 SR21–r27 / §2023:12.3.7.4 GR13 / §2023:13.18.40.4 GR14; AR-15.68.3-3):** `SpecialNamesBinder.CurrencySigns` maps every currency PICTURE SYMBOL (uppercase-keyed, letter cases equivalent per r20) to a `CurrencyDefinition(Text, LiteralClass)` — its currency string AND the class of the literal-7 that gave it (SR28 confines an alphanumeric literal-7's symbol to usage-display numeric-edited items and a national one's to usage-national ones; the implied `'$'` clause is alphanumeric, so `PIC $9.99 USAGE NATIONAL` is COBOL2883) — a bare `CURRENCY SIGN "#"` binds '#'→"#" (r22), the 2002+ `CURRENCY SIGN "USD" WITH PICTURE SYMBOL "U"` binds 'U'→"USD" (r23: any length; at least one non-space; none of `0-9 + - , . *`), r21 refuses two clauses binding equivalent symbols to different strings, and r25 IMPLIES `'$'→"$"` unless a clause names '$' as literal-7 or literal-8 — so `PIC $$,$$9.99` stays legal beside a declared '#'. A PICTURE uses at most one symbol kind (§2023:13.18.40.3 SR24/r28); `PictureAnalyzer` finds which, CANONICALIZES the mask's symbol to `$` (`PicInfo.EditMask`), records the string on `PicInfo.CurrencyString` (null when it is "$") and the literal-7 class on `PicInfo.CurrencyClass` (null when the picture uses no currency symbol; asked by `UsagePictureScreen.ScreenUsageAgainstPicture` for the written USAGE and the GR1-inherited one alike), and adds the string's extra length to `PicInfo.Length` for the FIRST occurrence (GR14: "The first occurrence of the currency symbol adds the number of characters in the currency string to the size of the item. Each subsequent occurrence of the currency symbol adds one"). `CobolEdit.Format/TryFormat/DeEdit` take `currencyString:` per item (`EmitContext.EditCfg(pic)` — the per-unit `currency:` symbol argument is gone): the core edits the LOGICAL one-position-per-symbol image and `CobolEdit.Materialize` / `DeEdit`'s physical cursor map it to/from the physical one at the §2023:13.18.40.4 GR14 widths (there is no search-based `ExpandCurrency`/`CollapseCurrency` pair: the one mechanism serves the currency string and the PICTURE EDITING literal alike) — fixed insertion puts the string where the symbol is (`PIC U9.99` → `USD5.25`), floating insertion lands it once before the first nonzero digit (`PIC UUU9` → ` USD12` / `USD123` / `  USD0`), an all-floating zero is all spaces at the physical width, BLANK WHEN ZERO blanks the physical width, and de-editing removes the string before the digit walk. NUMVAL-C / TEST-NUMVAL-C without argument-2 take the unit's `SoleCurrencyString` (§2023:15.68.3 AR3 — "$" with no clause, the one explicitly specified string, and COBOL1644 when two or more distinct strings are specified; r25's implied '$' is the picture-symbol default, not a competing string). Covered by `pb60_currency_sign_set` / `pb60_currency_sign_bare_implied_dollar` + `CobolEditCurrencyStringTests`; negative `numval-c-ambiguous-currency`.
- COMP-3 unsigned (PIC 9 COMP-3) must store sign nibble 0x0C (positive) and never retain a negative — the legacy EncodeComp3 fix: unsigned packed wrongly kept 0x0D and decoded negative.
- COMP-5 signed negative extreme (−2^(width−1), e.g. −32768 for 2 bytes) is IN range — a naive magnitude check mis-flags it; bound the signed two's-complement value, not the magnitude (legacy clean ExceedsBinaryCapacity).
- COMP-5 unsigned 8-byte range (long.Max, ulong.Max] requires `Int128` storage — a signed-long codec cannot hold it; the monomorphic wide engine carries the full 0..2^64−1 range.
- Exponentiation: 0**0 → EC-SIZE-EXPONENTIATION; negative base with non-integer exponent → EC-SIZE-EXPONENTIATION; negative base with integer exponent → defined (real) result; a base whose both-roots are returned uses the positive root (§2023:8.8.1.2 GR6).
- Divide by zero → EC-SIZE-ZERO-DIVIDE in every lane (`CobolSizeError.ZeroDivide()`, never a .NET DivideByZeroException, a 0 or an Infinity): under SIZE ERROR the receiver is unchanged and the phrase runs; with checking off and no phrase the run unit terminates abnormally (CONFORMANCE.md DOC-A.1-70) from 2002, while at COBOL-85 the arithmetic statement ends, its resultant unchanged, and the program continues (§1985:VI.6.4.2 p3; `SizeErrorScope.EmitArith`'s two-phase shape with no condition checked and every raise caught); a size error in a COBOL-85 CONDITION's expression likewise continues, the relation or sign condition being false (`ConditionRenderer.SizeErrorGuarded`).
- ROUNDED MODE PROHIBITED: an inexact result at the receiver scale raises SIZE ERROR and leaves the receiver UNCHANGED even though no overflow occurred (ISO §2023:14.7.4.3 GR7) — TryStore checks inexactness before the capacity check.
- Trailing-P rounding grid: PIC 9(3)P value 1234 is stored as 1230 (multiple of 10^1) and capacity counts only the 3 nines; ScaleAndRound must round to the 10^P grid, not to scale 0.
- Composite-of-operands limit is a COMPILE-time diagnostic for ADD/SUBTRACT/MULTIPLY/DIVIDE (not COMPUTE); exceeding it is a compile error, not a runtime SIZE ERROR. The threshold is 18 digits at 85 (§1985:VI.6.4.4 SR2) and 31 from 2002 (§2023:14.7.7 SR2 — see the Edition gating section).
- Mixed signed/unsigned and DISPLAY/COMP operands in one COMPUTE all reduce to algebraic CobolInt values — representation differences vanish in the intermediate; only the final receiver's representation matters.

## ISO citations

- §2023:14.7.5 rule 5 — **the escape boundary's governing rule**: with native arithmetic in effect and the implementor's intermediate range declared CHECKED, an arithmetic operation that takes the intermediate outside that range IS the size error condition
- §2023:14.7.5 rule 3 — a result further from zero than the resultant data item permits is the size error condition regardless of the carrier (no implementor latitude)
- §2023:14.7.5 rule 1 — under the SIZE ERROR phrase, every resultant data item keeps the value it had at the start of the statement
- §2023:8.8.1.1 General — evaluation rules depend on the mode of arithmetic in effect
- §2023:8.8.1.2 GR7 — arithmetic expressions allow combining operations WITHOUT the composite-of-operands and receiving-item restrictions (so COMPUTE has no 31-digit limit; ADD/SUB/MUL/DIV statements do)
- §2023:8.8.1.2 GR6 — exponentiation rules (0**0 / negative base / both-roots → positive)
- §2023:8.8.1.3 Native arithmetic — implementor-defined; in effect when ARITHMETIC IS NATIVE or no ARITHMETIC clause (the corpus default); implementor specifies the techniques (= Int128 fixed-point here)
- §2023:8.8.1.5.2 Standard-decimal intermediate data item (SDIDI) — decimal128, 34 digits, exp ±6144, smallest 1.0E-6176 (the mode the lock cannot natively support)
- §2023:8.8.1.5.4 — exponentiation integer powers expand to repeated multiply (operand-2 = 1,2,3,4 → operand-1, op*op, ...)
- §2023:14.7.7 SR2 (p595) — composite of operands ≤ 31 digits for ADD/DIVIDE/MULTIPLY/SUBTRACT under native arithmetic; when a float/intrinsic operand is present the limit applies to the OTHER operands only
- §2023:14.7.7 GR4 (p595-596) — two-phase arithmetic execution: initial evaluation into an intermediate data item (SIZE ERROR here → no receiver changed), then left-to-right store into each receiver (per-receiver SIZE ERROR leaves only that receiver unchanged)
- §2023:14.7.4.3 (rules 3-10) / §2023:11.9.6 (DEFAULT ROUNDED) / §2023:11.9.11 (INTERMEDIATE ROUNDING) — the eight ROUNDED modes; ROUNDED MODE PROHIBITED (§2023:14.7.4.3 GR7) raises the size error condition (EC-SIZE-TRUNCATION) on an inexact result and leaves the receiver unchanged
- §2023:14.9.25.4 GR6.d.2.b — a negative result stored into an unsigned receiver stores the magnitude (sign dropped)
- §2023:8.3.3.3.2 — fixed-point numeric literals 1 through 31 digits (the picture digit-count ceiling driving the long→Int128 boundary)
- §2023:8.5.1.2 / §2023:13.18.60 — the three capacity disciplines (digit-count for DISPLAY/COMP/BINARY, packed 2n−1 for COMP-3, native two's-complement width for COMP-5/BINARY-*)
- §2023:8.8.4.2 — simple relation conditions compare algebraic values (comparison scale-alignment, +0=−0)

## Open questions (resolved in `DESIGN.md` §18)

- ARITHMETIC IS STANDARD-DECIMAL (full ISO §2023:8.8.1.5: decimal128, 34 sig digits, exp ±6144) is implemented as the exact Int128-significand SDIDI (`CobolDec`) — never .NET `decimal` (96-bit/28-digit), which the lock forbids. The SDIDI is used ONLY when ARITHMETIC IS STANDARD-DECIMAL is in effect; STANDARD-BINARY stays unimplemented (spec-obsolete). Per-edition: the clause gates per the Edition gating section (STANDARD-DECIMAL/-BINARY are 2014+), and STANDARD-BINARY emits a clear not-implemented diagnostic.
- DIV_GUARD_DIGITS value (14, reproducing the legacy decimal accumulator's headroom). Empirical: confirmed against the NIST division-rounding goldens (byte-identical) — a too-small guard loses rounding precision, too-large risks Int128 overflow on already-deep operands. Tunable, but locked pending any new counter-example.
- The >38-digit ceiling: COBOL-2002/2014 permit pictures up to 31 (mandatory) and some profiles to 38; arithmetic intermediates on 19+-digit operands can exceed Int128. If the conformance target ever requires guaranteed-exact arithmetic beyond 38 digits, the carrier must widen (Int256 / a fixed 128-bit decimal). Confirm 38 digits is sufficient for the 2002/2014/2023 `--std` conformance scope (per `docs/VERSION_CHANGE_REFERENCE.md` + the version test matrix), else this becomes a substrate question.
- RESOLVED: `ARCHITECTURE.md` §3's data-model table is native `long`/`Int128`-unscaled (NO `decimal`); no second SSOT remains.

### D19. NATIVE `**` of an integer exponent is EXACT, for EVERY base shape: on the 256-bit wide form (77 digits) while the value fits, on the arbitrary-precision `CobolBig` past it (|value| < 10^6145), and reduced ONCE to the SDIDI's 34 digits by round-to-odd wherever a consumer lowers it; §2023:8.8.1.2 GR6 is screened on EVERY native arm.

**Decision (⚖ OWNER;
part (a) revised by the OWNER).** Two parts, and only the first is a choice.

**(a) The technique — a choice.** §2023:8.8.1.3 makes native arithmetic implementor-defined and
requires the implementor to specify the technique, so any of exact, approximate, or exact-then-raise conforms. The owner's
first decision was **exact `Int128` repeated multiplication whenever the result fits the carrier, falling back
to the double approximation when it does not** for an INTEGER base, following IBM Enterprise COBOL and Micro Focus
(floating point past the fixed capacity) before CLAUDE.md rule 1's precedence (ISO → GnuCOBOL → IBM / Micro Focus) was set.
**The owner then answered "Yes, exact" to whether rule 1 supersedes it**: GnuCOBOL's
`cob_decimal_pow` is an exact `mpz_pow_ui`, with no boundary at all, so **a native integer power is EXACT for every base
shape while its value fits the wide form, and past 77 digits it is the exact power on the arbitrary-precision form
(`CobolBig`; the owner's decision, "Exact, lift the ban"), reduced once by round-to-odd
where it is lowered** — never a binary64 approximation, never a chain of rounded products, and never a size error merely for
outgrowing a carrier (only the SDIDI's range, |value| < 10^6145, which is §2023:14.7.5 5)'s checked intermediate range: the bound is on the
value, never on the length of its digits or on the exponent). A power whose integer would pass 2^17 bits is kept to its first 6 200 digits by
round-to-odd (`CobolBig.Pow`), so its one rounding is still the exact power's and its time is bounded; one below 10^-40000 is held there with its sign,
nonzero and no size error; and a negative exponent is the reciprocal of a power that has no range of its own (`CobolBig.ReciprocalPower`). The old
fallback landed `2 ** 130` at 16 digits where `B65 * B65` kept all 40 for the same value, so `FUNCTION ABS (2 ** 130)`,
`MOD`, `REM`, `INTEGER`, `SUM`, a relation and a subtraction that cancels the power inherited the wrong operand silently
(`MOD (2 ** 130, 1000)` answered 0 for 824). There is no `PowNativeIntDec` any more: an integer base takes (c)'s two arms.

**Rationale.** Routing an integer power through `System.Math.Pow` contradicted D3's own "exact `Int128`
fixed-point engine": `COMPUTE R = 10 ** 30` into a `PIC 9(31)` returned `1000000000000000071935427891953` where
`Int128` holds 10³⁰ exactly. ⭐ The SURVEY (`survey_compilers_on_latitude`): IBM Enterprise COBOL and Micro
Focus fall back to FLOATING POINT past the fixed capacity, and GnuCOBOL has no boundary because `cob_decimal` is GMP
arbitrary-precision. **No surveyed implementation raises a size error merely because the exact power outgrew the
carrier**, which ruled out the EC-SIZE-EXPONENTIATION alternative that `CobolDec.Pow`'s precedent would otherwise have
suggested. GnuCOBOL's own `0` for the constant `2 ** 130` is cobc folding `literal ** literal` in a wrapping signed
64-bit integer (`7 ** 45` shows 7⁴⁵ mod 2⁶⁴), a defect and not a technique.

**⚠ SCALE IS WHY A LITERAL EXPONENT'S WIDE ARM NEEDS A BOUND.** A scale-*s* base to the *n* has scale *s·n*, so
`1.5 ** 30` needs ~36 significant digits before a receiver is considered; a scale-0 base raised to an integer is scale 0
**whatever the exponent**. A literal exponent n ≥ 1 gives the compile-time scale and digit bound, so the power is a
`WideCarrier` while the bound fits 77 digits; every other integer exponent lands on the carrier that owns its scale at
run time (part (c)).
**⚠ AND A NEGATIVE EXPONENT IS THE RECIPROCAL, NOT AN INTEGER.** A first cut returned the exact integer at scale 0
unconditionally and turned `COMPUTE R = 2 ** -2` into **0.0000** instead of 0.2500 — which is why a data-item,
zero or negative exponent never takes a compile-time scale (`2 ** -2` is 0.25; the exponent's SIGN is a run-time
fact for a data-item exponent, so no compile-time scale can serve both regimes).

**(b) §2023:8.8.1.2 GR6 — NOT a choice.** Rule 6's own title is "Native, standard-binary, and standard-decimal
arithmetic", so it binds native `**` exactly as it binds the SDIDI one. **r6a** (a zero base shall have an
exponent greater than zero) and **r6c** (a negative base shall have an integer exponent) are mandatory `shall`
requirements whose violation sets EC-SIZE-EXPONENTIATION, Fatal in Table 14. `CobolDec.Pow` had enforced both
since it was written; every NATIVE arm went straight to `System.Math.Pow` with no rule-6 check, so the same
program answered differently depending only on whether an ARITHMETIC clause was present — `0 ** 0` returned
**1** (IEEE's convention, not COBOL's) and `-2 ** 0.5` returned **0** (`Math.Pow` yields NaN and the quantizer
turned it into zero), both silently. One screen, `CobolPower.ScreenRule6`, now runs on every carrier's power: the native binary64
arm (`CobolPower.Binary64`), the exact integer power (`CobolExact.Pow`) and the standard-decimal `CobolDec.Pow` (the operator lives in the value library and
`CobolDec.Pow` has no second copy of the screen).
**r6b** is a selection rule, not a screen ("if the evaluation yields both a positive and a negative real number,
the value returned is the positive number") and cannot arise here — both bodies yield a single value. Checked in
the same pass rather than left to be discovered as a fourth leg.

**(b′) r6c is the rule FROM COBOL-2002; COBOL-85 asks whether a real result exists.** §1985:VI.6.2.3 GR5c
raises the size error condition only "If no real number exists as the result of the evaluation"; §2002:8.8.1.1 introduced the
integer-exponent rule (§2002:F.1 item 14). So at `--std 85` `(-32) ** 0.2` is −2 and `(-4) ** 0.5` is the size error. The edition
is `DialectBehavior.NegativeBaseRequiresIntegerExponent` (VCR row 7.67), read once by `ArithmeticExpressionBinder.BindPower` into
`BoundPower.NegativeBaseRealRoots`. Whether a real result exists is a property of the exponent's EXACT value, which its binary64
cannot carry (0.2 is not 1/5), so at 85 `NumericRenderer.Power` hands the exponent to the runtime as a `CobolExact`
(`CobolPower.Binary64(double, CobolExact)` and its checked twin, and `CobolExact.PowReal`'s `negativeBaseRealRoots`
arm for an exact operand): the exponent `U × 10^−s` is p/q in lowest terms with q odd exactly when 2^s divides U
(`CobolExact.HasOddDenominator`), and the power is then `±|b|^(p/q)`, negative when p is odd. The zero-base rule is the same in
every edition and stays `CobolPower.ScreenRule6`'s; the standard-arithmetic `CobolDec.Pow` is unreachable at 85 (no ARITHMETIC clause).

**⛔ THE VALUE PAST THE CARRIER IS ONE EXACT VALUE, AND THERE IS ONE ARM FAMILY.**
`PowNativeInt` — the Int128-returning literal-exponent twin — is deleted. A past-the-carrier fallback that SATURATES to
`Int128.MaxValue`, which is safe above a STORE's capacity check and poison at every value-semantics consumer:
`FUNCTION MOD(A ** 3, B)` would answer from the sentinel (the same number for A³ and A⁴), `A ** 4 > A ** 3` would be FALSE and
`A ** 3 = A ** 4` TRUE, `A ** 3 / A ** 2` would be 1.7e8, and `A ** X` (the Dec arm) would give a third number. Every
integer power is ONE exact value, with no double approximation: the power is `CobolWide.Pow` as a
`WideCarrier` for a literal exponent whose bound fits 77 digits, and otherwise `CobolExact.Pow` — exact on the wide form
while the VALUE fits it (`2 ** 130`, bound 130, is 40 digits), `CobolBig` past it (the reciprocal of §2023:8.8.1.5.4 GR3, the
rule-6 screen) — so `MOD (A ** 3, B)` is the true 980012199, not the double's residue 1012193,
and `A ** 3 / A ** 2 * 1` is A. The consumers follow: a relation compares the exact values
(`CobolWide.Compare`, `CobolExact.Compare`); a NATIVE arithmetic operation with an exact operand stays exact
(`CombineCore`'s exact arm — and with an SDIDI-carried one it evaluates on the SDIDI; the float lane keeps precedence when a
float operand or receiver is present); an intrinsic takes the exact argument (`DecimalFunctionRenderer.RenderWide`, the
`…Exact` and `…Whole` bodies); an integer argument lands at scale 0 directly (`IntArg` reads the RAW
operand — the working-scale landing ate the headroom of a 33-digit power); and every landing of a value into the Int128
carrier that cannot hold it — an argument, an aligned operand, a subscript — raises **EC-SIZE-OVERFLOW**
(`CobolDec.ToUnscaledIntermediate`, `CobolExact.ToUnscaled`; §2023:14.7.5 case 5, A.1 item 179 "checked") instead of
returning modular low-order digits. The receiver-independent value is therefore exact when it fits 77 digits and the
34-digit round-to-odd value past it, and a size error only where an Int128 slot cannot represent it. A final-transfer
quotient over a wide dividend still takes the dividend as its 34-digit SDIDI image (the lane determination recorded in D2),
so `COMPUTE R = A ** 3 / A ** 2` stores 999999999999998 where the nested `A ** 3 / A ** 2 * 1` is A. **A.1 item 179's
"checked" now names three places** (CONFORMANCE.md).

**⛔ THE CONSUMERS OF A RENDERED INTERMEDIATE HAVE ONE LANDING AND ONE STORE.** A sign condition that reads the rendered
`NumX` as a native carrier (`{v.Expr} > 0`) fails to compile for `IF 9 ** TWO + (180 - 90) IS NOT POSITIVE` (`CS0019`),
and so do SET pointer UP/DOWN BY and ALLOCATE … CHARACTERS (`(long)({x.Expr})`), CALL … BY VALUE
arithmetic-expression, and INVOKE … BY CONTENT arithmetic-expression (`FixedPointStore.Store(ex.Expr, ex.Scale, …)`), for
every arithmetic expression under STANDARD-DECIMAL. The relation renderer, the arithmetic store and the MOVE store each
have the `Dec` arm, so these must too. The rule is written once:
`NumericRenderer.Landed(x, rcv)` is THE landing of an intermediate into the Int128 lane at the receiver's working
scale (`WorkingScale(SdidiLandingScaleFloor)`, checked; `FunctionNumericArguments.Landed` asks it; the
constant is not named for NUMVAL, because §2023:15.67 prescribes no
working scale, so the floor is an implementor choice for THIS landing and nothing else); a SET-family amount (SET index / pointer / capacity, START … WITH LENGTH) does NOT take this landing: it needs the value's
fraction and its full magnitude, so `NumericRenderer.LandedAmount` leaves an SDIDI value an SDIDI and each consumer dispatches on
`NumX.Carrier` into the runtime's `SetAmount.Land(CobolDec, …)` overload (at scale 6 a 1E-20 fraction vanished and
`10 ** 40` ended the run with EC-SIZE-OVERFLOW instead of the format's range condition); the NATIVE DIVIDE … REMAINDER
lane, which once landed a float sender truncated at `FloatWorkingScale` through a `FixedLane` of its own, now
divides such a sender as it is (`DivideRemainderEmitter.CarriedSubsidiaryQuotient`); the sign condition
tests `Int128.Sign(dec.Sig)` (`ConditionNodes.SignOf` — exact at every exponent, never a landing);
`NumericRenderer.StoreNode` is THE carrier switch at a fixed-point store, spelled once for the
arithmetic store, the numeric MOVE and INVOKE BY CONTENT; `NumericRenderer.EditedLandingNode` is its sibling at a
fixed-scale numeric-EDITED receiver (the mask's or the LOCALE picture's scale, `PicInfo.ReceiverScale`), spelled once
for the masked and LOCALE arms of `NumericStoreEmitter.StoreArith` and for the MOVE's non-native carriers ,
a total `switch` over `NumX.Carrier` — the unsigned-wide carrier lands through
`CobolNum.RescaleCheckedU` / `RescaleStoreCapU` at every scale; and `NumericMove.FloatEditedEntry.Of` is the same total
switch for a floating-point edited receiver (`FloatEdit.FormatFloatStoreU` / `TryFormatFloatU` on that lane).
**A new consumer of a `NumX` funnels through one of these or it is wrong for some of the carriers.** Goldens `pb84_sdidi_intermediate_consumers` and
`pb84_standard_decimal_intermediate_consumers`.

**⛔ EVERY CARRIER'S LANDING PAST THE Int128 CARRIER HAS TWO FORMS, CHOSEN BY THE LANDING — NEVER BY THE VALUE
.** The CHECKED landing — an arithmetic store under ON SIZE ERROR / EC-SIZE checking, and
every intermediate consumer with no capacity check downstream (`Align`, an argument) — SATURATES so the receiver's
capacity check raises the size error (the invariant: `ReceiverContext.WorkingScale`'s cap keeping the sentinel
above the receiver). The UNCHECKED landing — a MOVE (§2023:14.6.8.2 GR4 "truncation on either end"; there is no size
error in a MOVE), the no-phrase arithmetic store (§2023:14.6.13.1.3 GR8 — CONFORMANCE.md item 70: the resultant takes
the LOW-ORDER digits), INVOKE BY CONTENT — keeps the low-order digits, because it has no check to see a sentinel and
truncating a sentinel stores garbage: a saturated value moved to `PIC V9(9)` would store 884105727 and
`COMPUTE X5 = <COMP-2 1.0E+40>` would store 03715, the low digits of `Int128.MaxValue`. The SDIDI carrier has the two
forms (`CobolDec.ToUnscaledChecked` / `ToUnscaled`); the pair exists for the native exact family
(checked at the scale of the receiver — the unchecked arm is `CobolNum.RescaleStoreCap`, digits a ≤38-digit
store could never use dropped BEFORE the multiply) and the float family (`CobolFloat.ToScaled` checked /
`ToScaledUnchecked` unchecked — inside the carrier ONE function, `CobolFloat.TryExactScaled`; past it
`CobolBig.LowOrderDigitsOfBinary64`, the SAME exact expansion taken modulo 10^38, rounded by the ONE `CobolNum.RoundDiv`
kernel; `NumericResults.FromDouble(…, checkedLanding)` likewise). ⛔ THE CHECKED FORM RAISES, IT NEVER SATURATES:
past the carrier `ToScaled`, the checked `FromDouble` and the checked `Rescaled` throw
`CobolSizeError` EC-SIZE-TRUNCATION — the twin of `CobolDec.ToUnscaledChecked` — because the saturated
`Int128.MaxValue` a saturating return would be a LEGAL value in a 16-byte COMP-5 receiver (its capacity is the whole
carrier), which would store it and take NOT ON SIZE ERROR. An INTERMEDIATE consumer (no store: `NumericRenderer.Align` /
`AlignRoundedUp`, which feed alignments, argument lists, subscripts, counts and the DIVIDE ... REMAINDER kernel) takes the
third form, `CobolFloat.ToScaledIntermediate`, through `NumNodes.FloatToScaledIntermediate`, and ⛔ IT RAISES TOO:
EC-SIZE-OVERFLOW, §2023:14.7.5 5), the twin of `CobolDec.ToUnscaledIntermediate`. A saturating form would be wrong
("no store follows to be fooled by the sentinel"), but an intermediate that compares or selects loses the order of two
values past the carrier through a sentinel (1E300 and 1E301 would both land as `Int128.MaxValue`) while the SDIDI lane raises
for the same pair, so the lane in force would decide the answer. The one consumer that wants a membership answer, the
formatted-time seconds (`DateTimeFunctions.SecondsOfReal`, "out of the standard numeric time form"), states its own screen
(a magnitude of 10^19 or more saturates by sign, the bound `SecondsOfDec` uses) and lands the rest through the
intermediate form. The lowering NAMES the landing at every site —
`NumNodes.FloatToScaled(…, bool checkedLanding)` has no
default; `NumericRenderer.StoreNode(…, checkedLanding)` takes it from `ecState.SizeErrVar` (arithmetic) or `false`
(`StoreNode`: MOVE, INVOKE); the quantizer / NUMVAL-family renders carry the ONE `NumericRenderer.CheckedFlag`
(`, checkedLanding: true` where the render takes EC-SIZE-TRUNCATION, `ReceiverContext.Checks`). Golden `pb77_move_past_the_carrier` exercises sixteen
spec-derived rows.

**A BINARY64 HAS ONE VALUE AT A LANDING, WHICH ITS KIND DECIDES** (`FloatKind`, D-FLOAT-TO-FIXED). A native expression, and a FLOAT-LONG, FLOAT-EXTENDED or
COMP-2 item (`Long`), and a FLOAT-SHORT or COMP-1 item (`Short`) give the exact value of a whole number, and otherwise the shortest decimal that reads back
in the format that holds the value. The receiver has no part in the choice. A FLOAT-BINARY item, and an operation with one as an
operand (`Standard`), give the exact value always (§2023:14.6.8.2 GR1). A function's approximation (`Approximation`) gives its shortest decimal always.
`Binary64Carrier.Kind`, `ExactCarrier.Kind`, `CobolExact.Kind`, `NumProfile.StandardFloat`, `CobolArg.ExpressionKind` and `MoveSending.Kind` carry the kind to the landing, and
`FloatKinds.OfOperation` gives an operation's. A selection (MAX, MIN, an odd MEDIAN), ABS and a negation keep the kind of the content
(`IntakeCarrier.Kind` at bind time, `FunctionCarrierLaw`'s `OnBinary64.Kind`): arguments of one kind are selected in binary64, and a selection among several kinds is
held on the exact lane, where the value selected states its own. An exact value that may have come from a FLOAT-BINARY item is marked `Standard` (`ExactCarrier.Kind`), so a sum
or an operation of it with a FLOAT-LONG operand is of that kind. The value is chosen once, by the kind alone, and then every rounding mode, PROHIBITED included, asks about that value.
**A SUM IS FORMED FOR EACH FAMILY OF RESULTANTS** (`SumResultants`, `ArithmeticEmitter.InitialSum`): a function's binary64 enters an ADD or SUBTRACT as its decimal value for the
fixed-point resultants, exactly for the floating-point edited ones and as itself for the binary floating-point ones. The operands are evaluated once and every sum is held before the
first store, so under native arithmetic what a resultant takes does not depend on the others (D-FLOAT-TO-FIXED states what a resultant of a native usage changes under ARITHMETIC IS STANDARD).

**AN EXPRESSION IS FORMED FOR EACH KIND OF RESULTANT** (`ArithmeticEmitter.FormedByKind`): COMPUTE, and MULTIPLY and DIVIDE with GIVING, render the expression, or the two operands of its root product
or quotient, once for each kind of resultant they have (`SumResultants`, and the scale of a fixed-point one where a nested quotient reads it), and only where a part of it depends on
the kind (`NumericRenderer.DependsOnResultant`: an operation, or a function of one). `NumericRenderer.EvaluateOperandsOnce` makes the renders share their operands: each item reference, each function of items and literals and
FUNCTION RANDOM is evaluated into a local by the first render and read by the others, and a function of an operation is formed for each kind from such operands. A statement whose
resultants are of one kind, or whose expression is one operand or one product or quotient of two, renders its operands once for the set.

**THE CARRIER DECIDES ONLY THE FORM.** `CobolFloat.TryExactScaled(v, scale, mode, out landed)` is
the ONE definition of the exact value at a scale: a finite double is ±man·2^exp exactly, so v·10^scale = ±man·5^scale·2^(exp+scale) — one
`Int128` multiply (`Pow10.FiveAsWide`, 10^n's odd cofactor) and one shift or one `RoundDiv`, allocation-free and
PROVABLY exact for every scale ≤ 31 (man < 2^53 and 5^31 < 2^72 put the product below 2^125), with the same
expansion over `BigInteger` for a wider scale, a negative one (a trailing-P receiver, whose 5^|scale| is a divisor)
or a magnitude past the carrier — the runtime's second and last cold `BigInteger` path. `ExactRatio` is the one
place a double's exact value at a decimal scale is written down, and ROUNDED MODE PROHIBITED (§2023:14.7.4.3 GR7) is
the landing's own `RoundDiv` over THAT ratio, raising when it does not divide, rather than a test of a product.
A product `v * 10^scale` formed in binary64 is no landing: past 2^53 it is itself rounded, so it answers with a value the sender never held, and a landing at the RECEIVER's
scale and one at a WORKING scale would store two values of one function reference, which §2023:15.4.1's "the
returned value is the same for all instances of a given function within a single execution of the runtime element"
does not permit. `Pow10` therefore has no `double` view.
The shortest decimal is the digits of .NET's round-trip formatting. Forming them costs several times the rest of a store, so `CobolFloat.TryLandShortest`
answers first for the common value: the residue of v × 10^scale is known through `FusedMultiplyAdd`, and where it is farther from every rounding boundary of the mode than
the shortest decimal can be from v, or where the integer nearest it reads back to v, the answer needs no digits; every other value
takes the digits. `CarrierLandingFormTests` holds the paths to one answer.

**⛔ THE NATIVE `Int128` LANE'S THIRD FORM IS THE RECEIVER-BOUND ALIGNMENT, AND ITS UNCHECKED ARM IS SPLIT BY THE
RECEIVER'S CAPACITY DISCIPLINE.** The SDIDI, exact-family and float carriers have
their two landings; the plain scaled-`Int128` lane — the one every fixed-point arithmetic store and numeric MOVE
actually rides — keeps a low-order form (`RescaleStoreCap`) and a loud one (`RescaleEscape`) but its CHECKED form
was the wrapping `Rescale` with only a PROHIBITED test bolted on. Three consequences, all measured:
(1) `FixedPointStore.Store` aligned through `Rescale` and only THEN took the decimal capacity mod, composing a BINARY
wrap with a DECIMAL truncation — `COMPUTE WC = 1000000000000000000000000000000` into `PIC S9(9)V9(9)` stored
−123822295.304634368 where DOC-A.1-70 promises 10^39's low-order 18 digits, all zero; `CobolEdit.Format` had the
same composition for an edited receiver, and the MOVE rides both.
(2) `FixedPointStore.TryStore` and `CobolEdit.TryFormat` capacity-checked the WRAPPED alignment, so a wrap that landed
back inside the picture read as fitting: `COMPUTE WS = 340282366920938463463374607432 ON SIZE ERROR` — a legal
30-digit literal (§2023:8.3.3.3.2) that is ceil(2^128 / 10^9) — ran NOT ON SIZE ERROR and stored +0.231788544, where
§2023:14.7.5 storing rule 2 requires the receiver unchanged; under `>>TURN EC-SIZE CHECKING ON` it raised nothing.
(3) The rule "does the exact widening fit the carrier" was written three times.

The shape now: **`CobolNum.WideningFits(value, up)` is the one predicate**, asked BEFORE any multiply by
`RescaleEscape` (which throws the case-5 EC-SIZE-OVERFLOW), `RescaleChecked` (which throws the case-3
EC-SIZE-TRUNCATION so storing rule 2 can leave the receiver unchanged), `TryStore` (which returns false) and
`CobolEdit.TryFormat` (which returns false) — a value the carrier cannot align at the receiver's scale is further
from zero than ANY fixed-point receiver permits, because the widest decimal capacity is 10^38 − 1 and the widest
binary container is `Int128` itself. It is MinValue-safe by construction (the bound is written on the signed
value, never through `Int128.Abs`, which throws on `Int128.MinValue` — reachable through the R10 bits contract).
**The magnitude has one spelling too: `DecUnscaled.UAbs(Int128) → UInt128`**, which holds 2^127
exactly, so an unsigned receiver's absolute value (§2023:14.9.25.4 GR6b, every digit-capacity test (`FixedPointStore.Fits`, which the class test `IsNumericImage` asks too,
`CobolEdit.TryFormat`, `CobolLocaleEdit`) and `InBinaryRange`/`WrapBinary` read the same MinValue-safe form; a signed
16-byte COMP-5 holding −2^127 stored into an unsigned one is 2^127 and no size error.
**The UNCHECKED store then splits on the receiver's capacity discipline, because "the low-order digits" means two
different things:** a DISPLAY / COMP / PACKED receiver takes the DECIMAL low-order digits, so the widening is
`RescaleStoreCap` (the ≤38-digit cap applied BEFORE the multiply — exact, since 10^D divides 10^38 for every
D ≤ 38, hence (v·10^s mod 10^38) mod 10^D = v·10^s mod 10^D); a BinaryCapacity receiver (COMP-5 / the BINARY-CHAR
family, §2023:13.18.60.4 GR12 for the BINARY-CHAR family, DOC-A.1-208 for COMP-5) takes the CONTAINER's two's-complement residue, and there the carrier's own wrap IS
modulo 2^128, which 2^bits divides — so that arm keeps `Rescale` and is exact as it stands. A value already past the carrier (a wide sum or
product, a power, a binary64) lands in such a receiver by its low-order bits (`ReceiverContext.LowOrderBits`, `CobolExact.ToUnscaledBits`),
because the low-order 38 digits the other landings keep do not determine them. `StoreU` has had this
split since R10 (its cap argument is the binary modulus or the decimal one); `Store` was the unfixed arm — the
[[two_arm_dispatch]] shape again. The lowering names this landing too: `NumNodes.RescaleStore(…, bool
checkedPath)` has NO default, and no plain-rescale helper carries one. Goldens
`pb639_store_landing_low_order_digits` at 2002 / 2014 / 2023 (eight rows; six are red on the pre-fix compiler and
the two that are not are the COMP-5 pin and the in-capacity control).

**A size error that ESCAPES an arithmetic statement is a fatal exception condition, not a crash**
Every `CobolSizeError` raise site — the SDIDI decimal128 range check (`CobolDec.Clamp`, §2023:8.8.1.5.2
r2), `CobolDec.Pow`'s bounds, the PROHIBITED-inexact intermediate, `CobolNum.RescaleEscape`'s Int128 escape
boundary, the zero divisors — can fire OUTSIDE an arithmetic statement (a
condition, a DISPLAY / function argument, a subscript, an INVOKE argument, or a no-phrase statement whose checking
is off), where nothing caught it: `IF 10 ** 100000 > 5` under STANDARD-DECIMAL was an unhandled stack trace, exit
127. `CobolSizeError` now derives from `CobolFatalException`; the EC design's D9–D12 machinery gives a checked
non-arithmetic statement the USE / PERFORM-WHEN dispatch (§2023:14.7.5 no-phrase rules → §2023:14.6.13.1.3 #4/#5) and the
run-unit boundary terminates the rest loudly (#7 / #8) — the disposition table in CONDITIONS_EXCEPTIONS
_DESIGN.md. Arithmetic statements' own `catch (CobolSizeError)` (the phrase; `EmitArith`) is unchanged and takes
precedence (#1).

**Rejected alternatives.** (a) Raise EC-SIZE-EXPONENTIATION when the exact result does not fit — REJECTED by the
owner on the survey: principled, and matched by no shipping COBOL, so `1.5 ** 30` would start raising where every
other compiler approximates. (b) Keep `Math.Pow` everywhere and reword D3 — REJECTED: it leaves `10 ** 30` wrong
against a carrier that holds it exactly, and it leaves the receiver-shape defect with no route to a fix, since
that closes only when `**` gains an exact integer arm.

**What this closes beyond itself.** `Power` must not return `Real: true` in a receiver-less
context, so `A ** 2` was exact under `COMPUTE` and binary64 under `DISPLAY`/an `IF` subject — which routed
`FUNCTION MOD` to a DIFFERENT BODY and produced 930000008 against 930000007, making
`IF FUNCTION MOD(A ** 2, B) = 930000007` evaluate FALSE. Testing the OPERANDS before the receiver restores §2023:15.4's
rule that a function's value must not depend on the shape of its receiver. Covered by
`conformance:cases/8.8.1.2-Native-standard-binary-and-standard-decimal/pb18_native_power_exact_and_rule6`.

**(c) An INTEGER, scaled or SDIDI base to an INTEGER exponent is exact.** Part (a) was
written for an integer base; a FRACTIONAL base (`A PIC 9V9(10)`) still took the binary64 approximation, so
`COMPUTE R = A ** 2` stored 1.26215515697488189772 where `A * A` stores the exact 1.26215515697488187881, and `A ** 2`,
`A ** N` and `A * A` disagreed; the integer base's last approximation (the double past `Int128`) is out the
same way, and all three base shapes are one rule. §2023:8.8.1.3 leaves the method to the implementor and the precedence
follows GnuCOBOL, whose `cob_decimal_pow` raises a decimal to an integer exponent by an exact `mpz_pow_ui` and adds
`scale × n`; binary64 is the approximation of a NON-integer exponent only. `NumericRenderer.Power` therefore decides by
the operands' CARRIERS: an exponent that is an integer by construction (scale 0, neither Dec nor Real) over any
non-binary64 base takes (1) for a literal exponent n ≥ 1 whose digit bound (`base digits × n`) fits the exact wide lane,
`CobolWide.Pow` as a `WideCarrier` of scale `base scale × n` — settled once at the public entry like a nested product, so
`A ** 2` IS `A * A` — and (2) for every other integer exponent (a data item, zero or a negative literal, a bound past 77
digits though the value may fit, as `2 ** 130`): for an integer or exact base (`WideCarrier`, `ExactCarrier`, scale 0)
`CobolExact.Pow`, an `ExactCarrier` — exact on the wide form at the base's scale times the exponent while the VALUE fits,
`CobolBig` past it — and the same `CobolExact.Pow` for a scaled or SDIDI base. `CobolExact.Pow` owns its scale at run time: the exact power (the wide lane, then
`CobolBig.Pow`, `mpz_pow_ui` with scale × n), the reciprocal `1 / (b ** |e|)` of §2023:8.8.1.5.4 GR3 for a negative exponent (one
rounding of the exact quotient), and `CobolPower.ScreenRule6`'s §2023:8.8.1.2 rule-6 screen. A power past 77 digits is therefore ONE rounding
of the exact power, round-to-odd, which is what every receiver of at most 32 digit positions sees as the exact value
(`2.5 ** 100` is …0125, not the chain's …0127; `1.01 ** 119` is …851, not …852). Under
STANDARD-DECIMAL the power is `CobolDec.Pow` (§2023:8.8.1.5.4 2) e), 34 digits, unchanged: `2 ** 130` is 1.361129467683753853853498429727073E+39.

### D25. The ALPHANUMERIC SENDING OPERAND has THREE methods, one per rule — a SIZE rule (`FromAlphanumeric`), an EXCEPTION rule (`FromAlphanumericSending`) and a rule-free digit decode (`DigitMagnitude`) — and the emit side asks which of them applies through `SendingRefRules`, never at the call site.

**Decision.** ISO §2023:14.9.25.4 GR6d states three separate things about an alphanumeric or national
operand moving to a numeric or numeric-edited receiver, and each now has exactly one implementation:

| rule | question | method |
|---|---|---|
| GR6 d) 3 a) / c) | how BIG is the operand — "the rightmost 31 character positions" | `NumericText.FromAlphanumeric` |
| GR6 d) 1 (closing sentence) | is its content VALID — EC-DATA-INCOMPATIBLE | `NumericText.FromAlphanumericSending` |
| §2023:14.6.13.2 | what the digits decode to, no size rule | `NumericText.DigitMagnitude` |

**Rationale.** All three as ONE method that implements only the third give a silent wrong
answer on ordinary source at every edition: with no cap the accumulator consumed every character position of the
sending operand, so a 39-or-more-digit operand WRAPPED the signed `Int128` and `MOVE A40 TO PIC 9(9)` stored
838277934 where the rule gives 234567890. **The standard's cap is not a convenience — it is what makes the
implementation carrier unreachable by construction** (31 digits < 10³¹ < `Int128.MaxValue`), which is why the
repair belongs in the decode and not in a guard at the two MOVE call sites: the other channels
(reference modification, the group image, UNSTRING INTO, the numeric-edited arm, the current-record read) each
had their own copy of the hole.

**Why three methods and not two.** The size rule is a rule about *an alphanumeric sending operand*, and several
callers decode a character image that is **not** one: the NON-numeric `--permissive` position operand
(`CobolPosition.Digits(string)`) and INSPECT's re-store of a replaced numeric image all decode a character item's own
image, whose size its own PICTURE already fixes, and GR6 d) 3 b)'s figurative leg replicates across the
RECEIVER's digit positions. Those take `DigitMagnitude`. ⚠ MEASURED, so the next reader need not re-derive it:
pointing those sites at the capped entry changed no answer on any shape probed (a group-aliased
`PIC S9(31) SIGN TRAILING SEPARATE` leaf does image as 32 characters, but the position the window would drop is a
leading zero in every reachable case). The split is therefore not a second bug fix; it is what stops the next
change to the alphanumeric sending rule from silently becoming a change to five callers that never asked for it.

**Why the EXCEPTION is a separate method, and why the emit side decides.** §2023:14.6.13.2 cannot state §2023:14.9.25.4 GR6d 1's
rule, because content like `"Q"` in a `PIC X` item is perfectly valid for the SENDER's own data description — it
is the MOVE into a numeric receiver that asks a numeric question of it. So the checked read is the exact twin of
`ParseImageSending` (§2023:14.6.13.2 GR2): raw decode + a checking-gated wrapper, with the predicate
delegated to the ONE class-condition implementation `CobolClass.IsNumeric` (§2023:8.8.4.4.4 GR3n 2, including its
zero-length answer). Which reference gets the wrapper is `SendingRef`'s answer, through a new reading
`AlphanumericChecked` and a new context `SendingRef.MoveToNumeric` — set by MOVE and by every statement whose own
rules transfer "according to the rules for the MOVE statement" into such a receiver (§2023:14.9.48.4 GR11c,
UNSTRING INTO). It is the one reading in that class stated as an opt-IN, because GR6 d)'s own scope is a single
context; every other reading there is now written as the standard's EXCLUSION list rather than as `r is Normal`,
so a context added to the enum defaults to CHECKED.

**Covered by** `conformance:wiseowl/cases/14.9.25-MOVE/pb426_alnum_sender_31_character_cap`, `conformance:cases/14.9.25-MOVE/pb426_alnum_sender_31_digit_receiver`,
`conformance:cases/14.9.25-MOVE/pb426_alnum_sender_data_incompatible`, `conformance:cases/14.9.25-MOVE/pb844-ec-data-incompatible-turn-below-2002`,
and `MoveAlphanumericSenderTests`.

### D26. The native lane is chosen from FACTS about the operands — their DIGIT BOUNDS and whether a float ITEM owns the expression — never from the carrier's width or from where a binary64 came from. (rule 5 — the stated scope of each was "one clause", and the mechanism they share is this.)

**The three questions the renderer answers from facts.**

1. *Can this operation leave the `Int128` carrier?* `NumX.Digits` is an UPPER BOUND on the decimal digits of an exact
   operand's unscaled value (0 = unknown): a field read states `PicInfo.UnscaledDigitBound` (the PICTURE's digits; a
   COMP-5 / BINARY-CHAR… item owns its whole container range, §2023:13.18.60.4 GR12 for the BINARY-CHAR family, DOC-A.1-208 for COMP-5), a literal its own digit count, and the
   exact sum, difference, negation and product derive theirs. A product of N- and M-digit unscaled values is below
   10^(N+M), so `NumericRenderer.Multiply` decides at COMPILE time: N+M ≤ 38 — a bare multiply (no check needed, none
   emitted); N+M > 38 — the exact 256-bit product, which is (i) when it IS the final transfer to a resultant (the
   renderer's `_outermost`: a single-receiver COMPUTE, MULTIPLY BY / GIVING, and each receiver of a several-receiver
   MULTIPLY GIVING or product-rooted COMPUTE, which render per receiver like DIVIDE) rounded ONCE at the resultant's scale
   with its mode (`CobolDec.MulAtScale` — exact for EVERY receiver width: a 16-byte COMP-5 item owns a 38-digit
   container, where an SDIDI product keeps 34 and the receiver's ROUNDED phrase would never see the tail, the review
   finding N1), and (ii) when it is NESTED (a compound expression's operand, a relation operand) kept EXACT as a `WideCarrier` value
   (`CobolWide`: a signed 256-bit integer at the compile-time scale, selected only where the digit bounds prove the exact
   value fits `CobolWide.MaxDigits` = 77 digits). The implementor's intermediate (§2023:8.8.1.3) follows
   GnuCOBOL, whose `cob_decimal_mul` / `_add` / `_sub` are exact, so `A * B - C * D` over PIC 9(21) operands is exactly 1
   where the 34-digit SDIDI it replaced stored 10000000. The sums, differences and negations above it stay on the wide
   form, and it is SETTLED once, at the renderer's public entry (`NumericRenderer.Settle`, the only way it leaves): into
   the receiver's scale and mode at the final transfer (`CobolWide.ToUnscaled`, the `DecUnscaled.TransferWide` kernel
   `MulAtScale` shares — ROUNDED sees every digit whatever the receiver's width) when the resultant rounds at its own
   scale (`ReceiverContext.RoundsAtItsScale`: not receiver-less, not floating-point, and not a FLOATING-POINT
   numeric-edited item, whose scale is only the mask's hint and whose value normalizes into the mask, §2023:14.6.8.4; the
   outermost quotient and the MAX/MIN selection ask the same predicate), else lowered to the SDIDI by
   ROUND-TO-ODD (`CobolWide.ToDec`; an inexact value keeps an odd last digit, so a later rounding in any mode equals
   rounding the exact value for a receiver of ≤ 32 digit positions). The consumers that take it EXACT through `keepWide`
   are a closed list: a several-receiver COMPUTE's one initial evaluation (snapshotted as a
   `CobolWide`, settled per receiver), a relation (`CobolWide.Compare`), an intrinsic function's argument
   (`FunctionNumericArguments.RawWideArg`: the exact family evaluates on the wide form, `DecimalFunctionRenderer.RenderWide` over
   the `…Wide` bodies, and returns a wide value settled like a nested product, INTRINSICS_DESIGN), the
   temporary DISPLAY shows (`FunctionValueField.OfWide`), a MOVE's store of a function whose value is wide
   (`NumericRenderer.TransferWide`, the final transfer `Settle` itself takes, unchecked as a MOVE is), and that value's text
   image (`OperandText`, `NumericText.FormatWideFunctionText`). ⛔ **Beside an SDIDI-carried operand** (a power, a
   NUMVAL or function value) the wide value keeps every digit too: the wide form's scale is the
   compiler's and the SDIDI value's a run-time fact, so `NumericRenderer.CombineCore` forms the sum, difference, product or
   NESTED quotient as a run-time-scaled exact value (`ExactCarrier`, typed `CobolExact`: exact on the wide form at the scale the
   run time aligns, and past 256 bits exact on the arbitrary-precision form, `CobolBig` — no image, no residue). Every +, −, × and nested quotient over one stays on it (a quotient is
   `CobolExact.DivTruncated`, truncated at the working scale of the precision the value CARRIES, D2, so a nested quotient's
   guard digits never compound), and it settles exactly where a wide value does — `Settle` (`CobolExact.ToUnscaled` at the
   final transfer, `CobolExact.Image`'s round-to-odd lowering otherwise, with `ImageWithPrecision` for a nested quotient
   above), a relation (`CobolExact.Compare`, which also compares a wide value beside an SDIDI or an unsigned 16-byte value:
   the round-to-odd image of a 39-digit P equals a 34-digit literal P lies below, so the images compared it equal), the
   several-receiver snapshot, an intrinsic argument (`RawWideArg`, whose §2023:15.3 type-6 intake is
   `NumericArguments.IntegerArgExact`; `RenderWide` declines it, so the call takes `RenderDec`'s exact intake) and the
   temporary DISPLAY shows (`FunctionValueField.OfExact`). ABS, SIGN, INTEGER, INTEGER-PART and FRACTION-PART of one return
   their value on the same carrier (`DecimalFunctionRenderer.RenderExactUnary`, `NumericFunctions.AbsExact` and its siblings; every
   other function takes it through `RenderDec`'s exact intake, and the two lists equal
   `RenderWide`'s), shown whole by DISPLAY and sent whole as text (`NumericText.FormatExactFunctionText`). An exact BASE — a wide
   value or one of these — raised to an INTEGER exponent keeps every digit (`NumericRenderer.Power`: a literal exponent whose
   bound fits the wide form is `CobolWide.Pow`, any other `CobolExact.Pow`, exact on the wide form and on `CobolBig` past it), so `(P) ** N - P` is 0 (the base and the function argument
   entered as the image, and the exact expression around them exposed the image's residue). A final-transfer quotient takes the SDIDI as above a wide value,
   and a binary64 operation the value's image. A scaled `Int128` operand beside an SDIDI one keeps the SDIDI lane (its digit
   bound is within the lane's 38-digit exact operand; the 34-digit result is CONFORMANCE.md A.1 item 82's lane
   determination). So `(P + FUNCTION NUMVAL ("2")) - P` of a 39-digit P is 2 and `IF P - 1 < FUNCTION NUMVAL ("2") + P` is true, where the 34-digit images
   answered 0 and false (`pb4575_wide_beside_sdidi_operand`). ⛔ **A digit BOUND past 77 is not a VALUE past 77**: `NumericRenderer.Multiply`, the
   nested quotient and the additive arm hand a bound past the form to `CobolExact`, which tries the value on the wide form and falls to `CobolBig`
   only when the value leaves it (`A*A*A*A + 1 - A*A*A*A` of a 20-digit A, 77 digits, is 1). A FINAL-TRANSFER quotient above an exact value
   lands from the EXACT quotient rounded once at the receiver (`CobolExact.QuotientAtScale`: a size error stores the exact quotient's own low-order digits) — GnuCOBOL's `cob_decimal_div`
   then `cob_decimal_get_field`, a NESTED one is `CobolWide.DivTruncated` or `CobolBig.DivTruncated`, D2. An exponentiation whose base is not exact or whose exponent is not an integer
   takes the SDIDI or binary64 as before; an unknown bound is the `Int128` carrier's own, 39 digits (the checked multiply at
   the summed scale raised the size error when the SCALE left the carrier), so a native product never wraps, and a sum, a difference and a negation follow the same rule (`NumericLanes.Additive`, `Negation`). The old emitter
   multiplied unchecked and `PIC 9V9(30)` × `PIC 9V9(30)` — a legal statement, §2023:14.7.7 SR2a caps the COMPOSITE — stored a
   wrapped product. The same bound drives `IntrinsicCarrierRules.AlignmentMayLeaveCarrier` (the one reader, in `compiler.bound`; the renderer and the bind-time lane prediction both ask it): SUM / RANGE / MEDIAN /
   MIDRANGE align every argument to the list's maximum scale, and when the SUM of the magnitudes the function adds (each
   bounded by its aligned digits: every argument for SUM, the two largest for RANGE, ×10 for MEDIAN / MIDRANGE)
   passes `Int128.MaxValue` the call is evaluated on the exact family's WHOLE value under native arithmetic (`SumWhole` …: the arguments' exact values, the value
   returned unrounded for the receiver to round ONCE — `SUM (A B) ROUNDED` of a 26-digit `A` and `.004999999` stores `.00` as `A + B` does, where
   the SDIDI body's 34 digits stored `.01`), and on its SDIDI body (`SumDec` …) under a standard mode, where the 34-digit SDIDI value IS the value (§2023:15.4.1 1)),
   instead of raising for a value the receiver holds
   (`9(29)` beside `V9(9)` sums to 1.0000000010e38, which the carrier holds, and is NOT routed). An argument of UNKNOWN bound (an
   intrinsic's value) beside an argument the alignment shifts is bounded by its carrier's 39 digits, past the `Int128`'s 38, so
   the list is routed too, as `CombineAdditive`'s exact additive takes the same operands; with no shift
   the alignment is the identity and the native arm keeps the list; a WHOLE-VALUE argument (a nested call of this family, `ExactCarrier`) is such an operand of unknown bound
   and run-time scale, read unlowered by `IntrinsicRenderer.Rendered` (`AlignedOperand.RunTimeScaled`) so `SUM (SUM (A B) Z) ROUNDED` stores `.00` too, where the lowered 34-digit image
   read as an SDIDI operand and stored `.01`; an even MEDIAN with a binary64 MIDDLE value is the binary64 mean on every channel, DISPLAY included, decided at run time from each middle value's own binary64 mark (`CobolExact.TryBinary64`, carried whole through a nested selection and a negation; `StatisticalFunctions.MedianExact`; SUM, MEAN, MIDRANGE and RANGE read the same mark (`StatisticalFunctions.TryBinary64Args`) and return `CobolExact`, as do VARIANCE, STANDARD-DEVIATION, PRESENT-VALUE and ANNUITY (`VarianceExact`, `StdDevExact`, `PresentValueExact`, `AnnuityExact`: the binary64 body when an argument is binary64, always an approximation, else the exact value rounded once; the subsidiary quotient of a native `DIVIDE ... REMAINDER` reads it in `CobolExact.SubsidiaryQuotient`), and the exact operations `Add`, `Sub`, `Mul`, `DivTruncated`, `DivToOdd`, `QuotientAtScale` and `Pow` evaluate in binary64 when an operand is a float item's content (`CobolExact.TryBinary64Operands`)) (MOD / REM and MAX / MIN are routed by the same rule, `IntrinsicCarrierRules.ValueStandsAtTheCommonScale`: a
   remainder is a difference of nearly equal magnitudes — REM(9E30 + 1, 1.00000001) needs 39 digits of the dividend — so it is
   formed on the exact values, `ModWhole` / `RemWhole`, never on the 34-digit SDIDI, and a selection returns the selected
   exact value, `MaxExact` / `MinExact`; REM, MAX and MIN add nothing, so a list whose arguments all have one scale stays
   on the Int128 arm). ⚠ The note's first proposal — align to the RECEIVER's scale, as MAX/MIN do — is unsound for arithmetic
   (RANGE(0.6, −0.5) into a scale-0 receiver is 1.1 → 1, but arguments cut to scale 0 first give 0 − 0): the arguments keep
   their own digits and the CARRIER is what changes. The DIVIDE kernel's radix alignment (`CobolNum.Divide`) never wraps for the
   same reason: a dividend that scales up past the carrier is the exact 256-bit numerator, divided by the 128-bit divisor
   with its true remainder and rounded once at the result scale (`DecUnscaled.QuotientAtScale` — a 38-digit quotient reaches a
   16-byte COMP-5 receiver whole); only a divisor scaled past the carrier takes the SDIDI (`CobolDec.DivToOdd`,
   round-to-odd); a quotient past the carrier is EC-SIZE-OVERFLOW. The rounding decision is ONE type for every lane
   (`RoundingRule`: `StepOf` restates the mode on the magnitude as a `MagnitudeStep`; `Bumps` takes that step,
   the parity of the truncated magnitude and where the dropped part lies against the half-way point, and answers "move the
   magnitude one unit?"; `BumpsOnDigit` is the same question for a dropped decimal digit run). The divide kernels ask it over
   any integer carrier, the generic `RoundDiv` and `CobolNum.LandQuotient`, which rounds a quotient formed on UNSIGNED magnitudes and signs it afterwards
   — so a signed 16-byte minimum `Int128.MinValue` (magnitude 2^127, no signed twin) divides like any other operand. Its NEAREST arms
   compare `|rem|` with the complement `divisor − |rem|`, never `2·|rem|` with the divisor (the doubling wrapped negative past
   2^126).
2. *Does a float operand own this lane?* D16 evaluates an expression in binary64 when an operand is "described with usage
   float-…" (§2023:14.9.2.4 GR4 and §2023:14.9.44.4 GR4 — ADD and SUBTRACT, the other statements' native rule being the implementor's,
   §2023:8.8.1.3; §2023:14.7.7 SR2 lists an intrinsic function and the float / binary usages in separate bullets). A floating-math function's returned value, a function of approximations only (ABS (FUNCTION EXP10 (-6))) and a non-integer native power are engine-produced approximations,
   flagged `Binary64Carrier.Approximate` (a value a function derives from a float ITEM's content is not: it lands by its `FloatKind`); `CombineCore` lifts such an operand to the SDIDI (its shortest-round-trip decimal — the same
   VALUE) unless a float ITEM, a float literal carrier or a float receiver is present (`NumericLanes.Combine` answers `Binary64`). That is an expression's operation; the sum of an ADD or SUBTRACT statement takes `NumericLanes.Sum` (D16). One value
   across every channel, exact decimal arithmetic beside decimal operands: `13.2 + FUNCTION SQRT(16)` is 17.2, and the
   receiver-less `0.1 + FUNCTION SQRT(0.04) = 0.3` is TRUE.
3. *Whose sign is the dropped tail?* `CobolDec.AddSigned` shifts the smaller operand down; truncation toward zero makes the
   shifted operand closer to zero than the exact one, so the dropped tail has the LOW OPERAND's sign. An opposite-sign tail
   is one unit below `near` plus a positive remainder (`near − sign`, sticky), a same-sign tail is `near` plus a positive
   remainder, and a cancellation down to the tail's own digits (only a 38-digit `CobolDec.From` operand can) is computed
   exactly. §2023:11.9.11.2 GR3e: TRUNCATION delivers "the nearest value … nearer to zero".

**Report SUM.** §2023:13.18.54.4 GR3 is literal: a term's addition is the ADD statement's — `Sum` of the addends, `SumInto`
the counter's content at the wider scale, `StoreNode(raiseOnSizeError)` once through the counter's profile
(`ReportWriterEmitter`; `ReportWriter.SumTerm` is `Func<Int128, Int128>`). **Integer arguments.** §2023:15.3
type 6 is a rule about the VALUE: `NumericArguments.IntegerArg*` ask `CobolNum.HasFraction` / `CobolDec.HasFraction` / the
binary64 truncation test on EVERY carrier (narrow and wide, `FunctionIntegerIntake.IntegerIntake`) and raise EC-ARGUMENT-FUNCTION; the
unsigned-wide carrier funnels through `DeU` first (`IntegerIntake` is total over `NumCarrier`).
**Time form.** The seconds argument lands rounding toward NEGATIVE infinity (`DateTimeFunctions.SecondsOfReal` / `SecondsOfDec`)
so the §2023:7.3.17.4 floor sees a negative value as negative; `NumericTimeForm.TimeOfDay` is the one hh:mm:ss reading (86 400 under
ON is 23:59:60 in FORMATTED-TIME, FORMATTED-DATETIME and LOCALE-TIME-FROM-SECONDS alike).

**Covered by** `conformance:cases/14.9.26-MULTIPLY/pb1143_native_product_beyond_scaled_int128`, `conformance:cases/_unassigned/pb621_statistics_beyond_the_aligned_carrier`,
`conformance:cases/15.76.4-Returned-value-rule/pb252_native_carrier_boundary` (case 2 is now the VALUE), `conformance:cases/_unassigned/pb1641_function_result_beside_decimal_operands`,
`conformance:cases/11.9.11-INTERMEDIATE-ROUNDING/pb1510_intermediate_rounding_*`, `conformance:cases/_unassigned/pb1686_sum_counter_adds_like_add`,
`conformance:cases/_unassigned/pb638_unsigned_wide_item_as_integer_argument`, `conformance:cases/7.3.17-LEAP-SECOND/pb1379_time_form_floor_float_carriers_*`, `CobolDecSignedTailTests`,
`CobolNumDivideAlignmentTests` and `CobolDateSecondsLandingTests`.


**The lane of an operation is ONE function, and the lane of a node is ONE function of the bound node **
`NumericLanes.LaneOf(BoundExpr, LaneContext)` (`Binding/Bound/NumericLaneOf.cs`, the compiler.bound layer) states every numeric node's possible carriers and,
where its facts decide them, its scale and digit bound, by the rules below; `NumericRenderer.AssertLane` holds every rendered binary,
negation and power node that is not a final transfer to it (an internal compiler error otherwise), and the type 6 classifier reads it.
**The exact-lane digit law is written once:** which exact carrier a sum, a product, a nested quotient or a power by a
literal integer takes (the Int128 lane, the wide form or the run-time-scaled exact form) and the scale, digit bound and precision of its
value are `NumericLanes.Additive`, `Product`, `NestedQuotient` and `LiteralPower` over `ExactFacts` (with `DigitBound` and
`QuotientDigitBound`). `LaneOf` reads them over bound nodes and `NumericRenderer.CombineAdditive`, `Multiply`, `Divide` and `Power`
read them over the operands they rendered and only spell the answer, so the two agree on every binary node by construction;
`AssertLane` still checks what the two derive separately (the lanes of leaves, function values and powers).
**One walk of the numeric leaves, one carrier vocabulary.** `LaneOf`'s walk (`NumericLanes.LaneWalk`, a visitor
over the expression and operand interfaces, so a new bound node is a compile error) also states each node's `NodeLane.Intake`: the
carrier an intrinsic function's argument intake reads the value on (`IntakeCarrier`: a `NumericLane` of Int128, SDIDI, binary64 or an
engine's approximation, the value's integrality, the digit bound a cross-aligning function reads, and the Significance and Approximation
marks). It is the lane law (`Combine`, `Power`) over the operands' intake carriers, lowered as `FunctionNumericArguments.RawArg` lowers a
run-time exact value to its SDIDI image, and tracks no digits (an Int128 product is read as exact however wide: the renderer's wide arm
precedes its SDIDI-argument arm), so it is not the lowered value lane; and a floating-point numeric-edited item's intake reads the
storage decision the lanes do not. `FunctionValueLane.Of` computes a call's intake from its arguments' and the walk records it on the
call node, so `IsBinary64`, `ReturnsApproximation` and `DeliversByNearest` read one memoized answer.
An intrinsic function's argument, at every position, renders without the resultant's floating-point facts, at the receiver's
scale (`NumericRenderer.ArgumentReceiver`): its evaluation technique is its own operands', and a
floating-point receiver takes the function's value by the ordinary rules; under a floating-point receiver
(`ReceiverContext.IsFloatingPoint`) an argument at a numeric position keeps significance: a quotient in it that may not terminate is the
SDIDI's final quotient (`NumericLanes.QuotientIsFinal`, read by `LaneOf` and `NestedQuotient`). A read of an item stored as an image states the description's digit bound as a field read does (`NumericRenderer.WindowedNum`), so no lane depends on a storage decision made after binding. `NumericLanes.Combine` (`Binding/Bound/NumericLanes.cs`) states
which carrier a binary operation takes, from the lanes of its operands (`NumericLane`: Int128, wide or exact, SDIDI, binary64, an
engine's binary64 approximation), a floating-point receiver and the arithmetic mode; `NumericLanes.Power` the same for `**`, which
`NumericRenderer.Power` dispatches on: its exact arm takes an exponent that is an integer BY VALUE (`NumericLanes.IsIntegerByValue`, the
Int128 lane at scale 0 or below, the value-not-spelling rule), so `3 ** U` over `U PIC 99P VALUE 40` is 12157665459056928801, where
a scale-0 test would take the binary64 approximation.
`NumericRenderer.CombineCore` dispatches on `Combine`'s answer (`NumericRenderer.LaneOf` reads a rendered value's lane), the bind-time
carrier prediction `FunctionValueLane` folds through it, and the type 6 classifier bounds an intermediate's exactness by the precision
of the same answer (`NumericLanes.SignificantDigits`; docs/INTRINSICS_DESIGN.md, the type-6 intake, rule 4).
### D27. A fixed-point operand enters the SDIDI through ONE lift, and that lift ROUNDS to the intermediate's 34 digits (§2023:8.8.1.5.2 GR1).
`NumericRenderer.DecOperand` is the only operand lift: an operand whose `NumX.Digits` bound is within 34 lifts exactly
(`CobolDec.From`, no rounding needed); one that may hold more — a 16-byte binary container owns 39 digits, and an operand
of unknown bound may be anything — goes through `CobolDec.FromParsed(unscaled, -scale, mode)`, which rounds ONCE under the
INTERMEDIATE ROUNDING mode (§2023:8.8.1.5.2 GR1: "If the operand value cannot be expressed exactly in an SDIDI, the value is
rounded according to the rules in 11.9.11"; PROHIBITED ⇒ EC-SIZE-TRUNCATION, §2023:11.9.11.2 GR3d) and is `Int128.MinValue`-safe
(the magnitude is `DecUnscaled.UAbs`). An unsigned-wide operand takes `CobolDec.FromUnsigned` (its range [0, 2^128) is past the
Int128 the arithmetic funnel admits, but a relation's operand and a function argument are VALUES). The rule holds in every
mode, with the bound the lane can carry exactly (`NumericRenderer.ExactLiftDigits`): 34 under STANDARD-DECIMAL; 38 in a
NATIVE statement with a Dec operand (a NUMVAL value, an approximation; CONFORMANCE.md DOC-A.1-82), whose operations carry
an exact operand of up to 38 digits (`CobolDec.AddSigned`'s wide scratch) and reduce it once at the
result, and whose relations compare such a value exactly (DOC-A.1-179 (3)) — so a native 36-digit product is not
pre-rounded (that would round it twice), while a 16-byte
container's 39th digit or an unknown bound is. The ROUND-TO-ODD consumer (`DecDivTruncatedToOdd`, via `DecOperandExact`) keep the
exact lift on purpose: they reduce the exact value once, and a pre-rounded operand would be rounded twice.
Before, `From` put a 39-digit significand into the intermediate unrounded, past the 34-digit invariant `CobolDec.Add` and
the other operations assume, and `COMPUTE R = S + 1` with S = −2^127 took ON SIZE ERROR for a result R holds (and the
native `S + S * 0.5E0`, whose result no container holds, stored a wrapped value with NOT ON SIZE ERROR).
The landing is the same rule's other half: `CobolDec.ToUnscaledCore` asks `CobolNum.WideningFits` (the carrier's own fit
test, MinValue-safe), where counting digits (`> 38`) would refuse every 39-digit value Int128 holds.
No emit site spells the exact lift outside `DecOperandExact`, and
`DecOperandExact` has only the two round-to-odd consumers.
**The unsigned-wide arm is the same rule on both ends.** The native Widen funnel `DeU` (loud above
2^127 − 1, CONFORMANCE.md DOC-A.1-123) belongs to the native `Int128` lanes only. `CombineCore` and `Power` decide the SDIDI / Dec
lane FIRST and hand it the unsigned-wide operand as it is, so `DecOperand` rounds it (`CobolDec.FromUnsigned`) like every
other operand, and a unary minus lifts it under a standard mode; the funnel runs only on the paths that remain native.
The result lands the same way: an unsigned 16-byte BinaryCapacity receiver's container is [0, 2^128) (DOC-A.1-208),
which `ToUnscaled` / `ToUnscaledChecked` (an `Int128` each) cannot carry, so `FixedPointStore.Store` / `TryStore(CobolDec, …)` take
`CobolDec.ToUnscaledMagnitude` for it (a `UInt128`, the container's bits in the `Int128` the emitted store reads back), and
only a magnitude past 2^128 is the §2023:14.7.5 case 3 size error (the signed twin's disposition). The Dec lane returns before the funnel.
**Covered by** `conformance:cases/_unassigned/pb2918_sdidi_lift_of_wide_binary_container`, `conformance:cases/_unassigned/pb2918_sdidi_lift_prohibited`,
`conformance:cases/_unassigned/pb2918_native_dec_lane_wide_binary_operand`, `conformance:cases/_unassigned/pb2966_sdidi_unsigned_wide_operand_and_landing`.

**The same question decides which function bodies a fixed-point-only call may use.** Whether a lift rounds
is `NumericRenderer.LiftRounds`, the one predicate `DecOperand` acts on. Under STANDARD-DECIMAL a function whose returned
value has an EQUIVALENT ARITHMETIC EXPRESSION — ABS (§2023:15.7.4 RV1), SIGN (§2023:15.81.4 RV1), INTEGER-PART (§2023:15.49.4 RV1),
FRACTION-PART (§2023:15.42.4 RV1), one of the shapes of `ValueShapes.ConvertsTheArgument` — equals that expression evaluated in the
SDIDI (§2023:15.4.1 r1), so its argument is an operand the expression lifts, and D3's "the exact Int128 body is digit-identical to
the SDIDI evaluation" holds only while the lift is exact. `FunctionCarrierLaw` therefore sends such a call to the SDIDI body when
`LiftRounds` is true for its argument (a 16-byte container, an unknown bound) and leaves it on the Int128 body otherwise:
`FUNCTION ABS(S)` with S = −2^127 in `PIC S9(19) COMP-5` is the rounded 170141183460469231731687303715884100000, a value its
receiver holds, where the Int128 body answered the size error of |−2^127|, and `FUNCTION FRACTION-PART` of a
`PIC S9(22)V9(9) COMP-5` holding −2^127 is −0.8841, the SDIDI's −170141183460469231731687303715.8841 less its integer part,
where the exact body answered −0.884105728.

**THE RETURNED VALUE IS HELD IN THE MODE'S INTERMEDIATE, WHATEVER READS IT.** Under a standard mode "the returned value for numeric and
integer functions is contained in a temporary standard data item in the intermediate form defined for the arithmetic mode in effect"
(§2023:15.4.1, §2014:15.4.1, §2002:15.3.1), so the value is rounded where the function returns it and a MOVE, a DISPLAY, an expression and a
relation read one value. **INTEGER (`Floor`)** has no equivalent arithmetic expression (§2023:15.44.4 RV1), so its argument is taken whole and
the integer it gives is lifted. **MAX, MIN, ORD-MAX and ORD-MIN** compare "according to the rules for simple conditions" (§2023:15.59.4 RV1),
which convert each operand into the intermediate (§2023:8.8.4.2.4), so `ArgumentCarrier.LiftRounds` sends a list with such an argument to the
SDIDI body, and two arguments that differ only past the 34th digit are equal. **HIGHEST-, LOWEST- and SMALLEST-ALGEBRAIC** are folded at bind
time, and `ArithmeticModes.ReturnedValueText` rounds the folded text (the NOTE of §2023:15.43.1 sends a program that wants the exact extreme to
SET). The intrinsic renderer asks `LiftRounds` and never restates 34. Under native arithmetic the value is whole on every channel:
`FunctionValueField.OfWideItem` copies an item of 39 digits.
**Covered by** `conformance:cases/_unassigned/pb2965_sdidi_equivalent_expression_functions_round_wide_argument`, `pb7753_returned_value_held_in_sdidi`,
`pb7753_returned_value_held_in_sidi`, `pb7753_returned_value_native_whole`.
