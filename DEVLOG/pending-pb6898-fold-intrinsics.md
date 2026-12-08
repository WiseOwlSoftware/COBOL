## Every intrinsic function call with constant arguments is folded at compile time, by the runtime's own body

Owner direction 2026-12-07: "for efficiency, the compiler should fold anything it can at compile time, rather than do it at runtime." Until now the binder folded
only the ALGEBRAIC family and LENGTH/BYTE-LENGTH (from PICTURE metadata); `FUNCTION ABS(-5)`, `FUNCTION UPPER-CASE("abc")` and `FUNCTION MOD(17, 5)` ran at run time
(re-probed on the base commit 0eb651803b: the generated C# held `CobolIntrinsics.AbsScaled(-5L)`, `UpperCase("abc")`, `ModScaled(17L, 5L)`).

**The mechanism (kb/Work PB6898).** `src/WiseOwl.Cobol.Lowering/Roslyn/ConstantFold.cs`, with `ConstantExpression.cs` (the parser of the call text) and `ConstantEvaluator.cs`
(overload resolution and the call). The renderer has already chosen the body, carrier and arguments of every call, and writes it through `RuntimeApi.Intrinsic` / `DateFn`
and, for DISPLAY, `FunctionDeviceTextScaled/Dec`, `FunctionFieldText`, `FunctionFieldLength`. Those builders now pass the text through `ConstantFold.Call`: when it is made only
of literals, runtime enum values and calls into the runtime's numeric and text carriers, it is parsed and EVALUATED BY CALLING THE RUNTIME CODE ITSELF (reflection; a
`ReadOnlySpan<T>` parameter through a dynamic method), and replaced by the literal of the same declared C# type (`long`, `int`, `bool`, `string`, `Int128`, `CobolDec`). A nested
call folds first, so `FUNCTION LENGTH(FUNCTION UPPER-CASE("abcd"))` is the literal `4L` and `FUNCTION REVERSE(FUNCTION LOWER-CASE("ABC"))` is `"cba"`. One mechanism: a function
added to the runtime folds with no edit here. No second implementation exists in the compiler and no project edge was added (`architecture-edges.json` unchanged).

**Exceptions keep their run-time behaviour by construction.** The body runs with no ambient run unit (`RunUnit.TryRunAmbientFree`, the one runtime addition). Every argument breach
reads the run unit (`ExceptionState.ArgumentError`: the activation's edition and the statement's checking flag, which are run-time facts of §2023:15.3 AR14), and a size error
throws; so a body that touches the run unit or throws is declined and its call stays. Measured at all four editions: SQRT(-1), LOG(0), ACOS(2), FACTORIAL(-1) and (34), MOD(5, 0),
REM(5, 0), NUMVAL("abc"), CHAR(0) and (257), DATE-OF-INTEGER(0), INTEGER-OF-DATE(20230229) are not folded and terminate (COBOL-85) or answer the default (2002 on) exactly as before.
CURRENT-DATE, RANDOM, EXCEPTION-*, YEAR-TO-YYYY without argument-3 reach the run unit and stay. A binary64 body folds only when it carries `[CorrectlyRounded]` (review rounds 1 and 2): IEC 60559 fixes the bits of its basic operations, so SQRT, PI, E, ABS, INTEGER, INTEGER-PART,
FRACTION-PART, REM, MAX, MIN, SUM, MEAN, MEDIAN, MIDRANGE, RANGE, ORD-MAX, ORD-MIN, VARIANCE, STANDARD-DEVIATION fold under NATIVE as a `D` literal read back by bits, while SIN, COS,
TAN, ASIN, ACOS, ATAN, LOG, LOG10, EXP, EXP10, ANNUITY and PRESENT-VALUE (platform math library) keep the call; the same functions are software decimal under a STANDARD arithmetic
and fold there. `CorrectlyRoundedDriftTests` derives the mark from the IL by a structural rule (review rounds 3 to 5; tracing which delegate or override runs was beaten by a new shape every round): a marked body and what it reaches may call only non-virtual runtime methods and non-virtual BCL members that are a line of `correctly-rounded-bcl-members.tsv`; every delegate member, `ldftn`, `calli`, virtual, abstract or interface call and unresolved token is a finding, and a constrained call is resolved from a closed value type (the one narrow departure, recorded in the note) or is a finding. Round 6 adds two rules: a static field is read only when `initonly` with its type initializer walked by the same rule (a mutable static is a finding), and a listed `IFormatProvider` member passes only with the provider loaded directly from `CultureInfo.InvariantCulture` or `NumberFormatInfo.InvariantInfo` (three unused provider members left the list). To pass, `CobolDec`'s ln 10 cache became holder classes instead of `Lazy` delegates, `CobolBig.SmallPowers` a loop instead of LINQ, and `CobolDec.E`/`Pi` parse under the invariant culture; no body stopped folding. Twenty-four planted shapes must be found. The exact-argument statistics call their binary64 body directly (`TryBinary64Args`, `Binary64Result`) instead of through a delegate, `CobolWide.MagnitudeDigits` formats into a stack buffer, and nothing stopped folding. RANDOM, PRESENT-VALUE and ANNUITY keep the call. LOCALE bodies are out of scope; a program with a non-identity collating sequence passes a `__COLLATE` field and keeps the call. Each fold
also runs under three cultures and is declined if the value differs. `WISEOWL_COBOL_FOLD=off|trace` is the switch.

**Round 1 (R1-2).** `AFoldedCall_StandsInEveryConsumerOfTheCall` runs a folded call in IF conditions, a reference modification, MOVEs to alphanumeric, national and truncating numeric items and a ROUNDED COMPUTE, both ways, byte for byte.

**Proof.** `ConstantFoldDifferentialTests` (new; 40 cases): the corpus `TestData/intrinsic-fold-corpus.tsv` (every catalogued function with a constant call, boundaries and
argument errors among them, 125 calls plus 3 added later) compiled with and without the fold (`ConstantFold.Disabled()`), run both ways, stdout and exit code compared byte for
byte, at 85, 2002, 2014, 2023 and under STANDARD and STANDARD-DECIMAL; each raising call a program of its own at 85 and 2023; seventeen calls checked to leave no
`CobolIntrinsics.`/`CobolDate.`/`FunctionValueField.` in the generated C#; ten checked to keep theirs; and a drift test holding the corpus to the catalog (a new function fails until
it has a call or an exemption that says why). `compare_oracle.py` (default mode, base 0eb651803b): 525 of 24436 cases differ in C#, tree and IL, and every one of the 525
removed a runtime function-body call from its generated C# (517 changed only such lines; 8 also moved a `#line` sequence-point directive that the removed call carried).
Whole-gate and snapshot results are in the report.

Self-review (four lenses). Architecture: one mechanism at the one place the call text is written; no C# text in the bound tree; no new edge. Code: the overload rule is the C#
essentials (identical, widening, user-defined implicit, expanded params the worse), a tie or no match declines, and the differential runs every function both ways, so a wrong
resolution is a red test, not a silent value. Performance: a parse per call at compile time, one dynamic method per span-taking body (cached), nothing at run time. Duplication:
none; the literal spelling lives in `ConstantFold.Render` beside the parser that reads it back.
