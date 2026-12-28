# Wise Owl COBOL — Intrinsics, Special Registers & Misc (deep-dive design)

> **Status: LIVE / authoritative subsystem design** for the Wise Owl COBOL rewrite (COBOL -> idiomatic
> typed-native C# via Roslyn; no byte substrate). The condensed cross-referenced view is
> `docs/DESIGN.md` §12; THIS is the full design (decisions + rationale + C# mapping + hard
> problems + edge cases). The locked invariants and cross-cutting consistency live in the SSOT.
>
> **SPINE 1 — IMPLEMENTED (every ISO §15 function LIVE — PHASE-11 drove the `Deferred` backlog to ZERO).**
> `IntrinsicCatalog` (the complete §15 2023 table with D8 windows; every row now binds `Runtime` [a runtime
> body] or `Fold` [a compile-time fold — LENGTH/BYTE-LENGTH/the ALGEBRAIC family/WHEN-COMPILED; every other constant call folds in the lowering, kb/Work PB6898] — the former
> `Unsupported` case (the A.4.9 non-support era) is DELETED with the module's claim T6; the `Deferred` enum case remains
> only as the renderer's never-hit backstop), `BoundIntrinsicCall`,
> `Binding/Procedure/Verbs/IntrinsicBinder.cs` and the binders beside it (`DESIGN-architecture-review.md` §8.3 (5); P7 Step 12: FUNCTION arguments are REAL parse trees —
> `functionCall : FUNCTION functionName (LPAREN functionArgList? RPAREN)?`, each argument a §2023:8.4.3.2.3 SR8 shape
> bound through the ONE `ArithmeticExpressionBinder.BindExpr`; the keyword-omitted form binds the `functionArgument` items its
> reference's parsed `subscriptPart` already holds (`IntrinsicBinder.ArgumentsOf`); table(ALL) expansion, MAX/MIN resolution, LENGTH
> fold, the §2023:15.68.3 AR3 currency injection), `IntrinsicRenderer` (the ONE dispatch of a call, numeric and string, to the renderer of its recipe; arguments render through the ONE `NumericRenderer`, `ReceiverContext.None` in the
> string channel), the runtime's function families (`Intrinsics/*Functions.cs`). The 1989 Intrinsic Function Module (42
> functions) is fully implemented — all 42 NIST IF programs byte-match. **Two design points worth flagging:**
> (1) `BoundIntrinsicCall.Args` is `IReadOnlyList<BoundOperand>`, NOT `BoundExpr` — the string-argument
> functions (NUMVAL, ORD, LOWER-CASE …) take alphanumeric operands the numeric expression tree cannot represent;
> numeric argument expressions wrap as `BoundComputedOperand`. (2) The node carries a binder-set `Collate` flag
> for CHAR/ORD under a NON-identity PROGRAM COLLATING SEQUENCE (§2023:15.15.4 RV2/§2023:15.70.4) so the backend passes its
> `__COLLATE` weights only when the field exists (hazard H5) — backend-neutral semantics, not a rendered
> fragment. Under an identity sequence over fewer characters than the native set (STANDARD-1 / STANDARD-2, the ASCII
> code-name) CHAR carries `CharPositions` instead, and the backend passes that count to `TextFunctions.Char(long, int)`. WHEN-COMPILED is realized as the spec-correct COMPILE-TIME constant (§2023:15.99.3 RV2) baked into the
> generated source via the injectable `CompilationInputs.CompileClock` (D6).

## Summary

DESIGN FOR THE Wise Owl COBOL (greenfield COBOL→idiomatic-C#/Roslyn) target. The subsystem has TWO graded spines plus several smaller surfaces; everything is designed to fit the backend-neutral bound-tree pipeline (SSOT §1.1: ANTLR parse tree → binder → ONE bound tree → `CodeGenBackend`, three back ends, each its own assembly (DESIGN-backend-abstraction §3); the lowering builds ONE structured emit tree every back end prints (kb/Work PB6838); Roslyn C#-source is the primary backend, the Cecil/CIL back ends lower structure to branches privately — NO shared branch-level IR). The binder resolves every FUNCTION call to a structured `BoundIntrinsicCall` (the resolved `IntrinsicSig` + typed bound arguments — never a pre-rendered C# fragment); backends only RENDER it, routing through the singular `FixedPointStore.Store(value,scale,profile)` and `CobolString.Store(value,width)` paths and the native substrate (fixed-point = `long` holding the UNSCALED value; float = `double`; alphanumeric = UTF-16 `string`; bool = `bool`; no byte[], no software `decimal`/`BigInteger` by default).

SPINE 1 — INTRINSIC CATALOG (the graded deliverable). Reject porting the legacy `decimal`-typed signatures. Instead build ONE declarative table `IntrinsicCatalog`: name → {ISO §2023:15.2 function-type, result category, arity model (fixed N / optional trailing / variadic), per-arg category, binding = compile-time-fold | runtime-method}. §2023:15.2 gives exactly six types — alphanumeric / boolean / national / numeric / INTEGER / index — and THAT classification IS the return-type column, mapped to the native substrate: integer-function→`long` (`Int128` past 18 digits, e.g. FACTORIAL); floating-point math (SQRT, SIN/COS/TAN/ASIN/ACOS/ATAN, LOG/LOG10/EXP/EXP10, PI, STANDARD-DEVIATION, VARIANCE, ANNUITY, PRESENT-VALUE, RANDOM)→`double`; exact numeric (SUM, MEAN, MEDIAN, MIDRANGE, RANGE, MAX/MIN-numeric, MOD, REM, INTEGER, INTEGER-PART, FRACTION-PART, ABS, SIGN, NUMVAL, NUMVAL-C, NUMVAL-F)→`NumX` (unscaled `long`+scale) so it flows straight into `FixedPointStore.Store` with the receiver's ROUNDED; alphanumeric/national (UPPER-CASE, LOWER-CASE, REVERSE, TRIM, CONCAT [§2023:15.18, 2023 — CONCATENATE is NOT an ISO function at any edition and is intentionally absent, PHASE-11 Step 7], SUBSTITUTE, CHAR, CHAR-NATIONAL, NATIONAL-OF, DISPLAY-OF, the date-string functions)→`string`; boolean→`bool` (BOOLEAN-OF-INTEGER on the D-B1 '0'/'1' substrate, PHASE-11 Step 2). Runtime home = one type per family (`NumericFunctions`, `StatisticalFunctions`, `FinancialFunctions`, `TrigonometricFunctions`, `SelectionFunctions`, `NumvalFunctions`, `TextFunctions`, `ConversionFunctions`) + `DateTimeFunctions` (date/time). Mine the legacy `IntrinsicFunctions.cs` for BEHAVIOR only (NaN/out-of-domain→EC-ARGUMENT-FUNCTION default result; ORD-MAX/ORD-MIN tie = first; date algorithms; NUMVAL parsing), not for types. The catalog is consulted in the BINDER at the function-call operand cell (`IntrinsicBinder`, the `BindPrimary` hook) and at the DISPLAY/MOVE-source/condition-operand binding paths — it is the single source of result-category truth, replacing the legacy ad-hoc `AlphanumericFunctions` HashSet + special-cases. MAX/MIN are category-polymorphic (resolve by arg category at the call site); `table(ALL)` expansion and variadic `params` port from legacy; FUNCTION LENGTH folds at compile time from PIC metadata.

SPINE 2 — SPECIAL-REGISTER REGISTRY (the other graded deliverable). Model every special register as a SYNTHESIZED `DataItem` (with a NumProfile-or-string type, a storage class, read-only/compile-time-fold flags, and a D8 edition-availability window from `docs/VERSION_CHANGE_REFERENCE.md`) registered in `the symbol table's data-name table`, so a register read/store reuses the EXACT SAME `CobolNum`/`CobolString` paths as any data item — zero special-case in the verb emitters. RETURN-CODE/TALLY/SORT-RETURN→static `long`; WHEN-COMPILED→compile-time constant string (timestamp captured at compile, injectable for determinism); LENGTH OF/BYTE-LENGTH→folded `long` byte-size from PIC+USAGE; ADDRESS OF→`ManagedPointer`; LINAGE-COUNTER/LINE-COUNTER/PAGE-COUNTER and XML-*/JSON-* register NAMES are reserved by the registry but attach to their (scope-flagged) subsystems.

SMALLER SURFACES (one approach each, dependency named): figurative constants modeled as a context-materialized sentinel resolved at each use site against the receiver category+width per §2023:8.3.3.6 (ZERO→`0L` or `'0'`-fill; SPACE→space-fill; QUOTE→`'"'`; ALL lit + symbolic-char→repeat-to-width); HIGH/LOW-VALUE on a UTF-16 string = U+00FF/U+0000 (alphanumeric) and U+FFFF/U+0000 (national), which preserves ordinal ordering through `CobolString.Compare` for the corpus (full ALPHABET/CODE-SET fidelity sits on the G6 char↔byte boundary — G6-core is implemented; the custom-ALPHABET/CODE-SET collating tail is still open). INITIALIZE = compile-time tree-walk to per-elementary typed stores (default/VALUE/REPLACING; FILLER skipped). SET = dispatch by target kind (index→long, pointer→ManagedPointer/NULL, switch→bool, cond-name TO TRUE→store the 88's first VALUE) — the 88-level binding (`Condition88`/`BoundSetConditions`) and OCCURS INDEXED BY index fields are bound in DataBinder; only level-66 and the pointer/switch arms remain open. ACCEPT/DISPLAY system sources = a `CobolSystem` runtime with an INJECTABLE clock (DATE/DAY/TIME/DAY-OF-WEEK/YYYYMMDD/YYYYDDD) + console UPON SYSOUT/SYSERR/mnemonic. ALPHABET/CLASS/CURRENCY/DECIMAL-POINT IS COMMA = a SPECIAL-NAMES config object threaded into emit (mostly compile-time). SCREEN SECTION, REPORT WRITER, JSON/XML GENERATE/PARSE are scope-flagged big subsystems — designed only to the seam (reserve their register names, one-paragraph deferral each).

## Decisions

### D1. Do NOT port the legacy decimal-typed intrinsic signatures; type every intrinsic by its ISO §2023:15.2 declared function-type mapped to the native substrate (integer→long/Int128, floating-point math→double, exact numeric→NumX, alphanumeric/national→string, boolean→bool).

**Rationale.** The owner-locked model bans the software decimal substrate; §2023:15.2 is the spec-authoritative classification and it maps cleanly onto the four native types WiseOwl.Cobol already speaks. Exact-numeric→NumX lets intrinsic results flow through the SINGLE FixedPointStore.Store(value,scale,profile) path with the receiver's ROUNDED, matching the singular-pattern doctrine.

**Rejected alternatives.** (a) Reuse legacy decimal bodies as-is — reintroduces banned software-decimal, less spec-faithful, and forces a decimal↔long boundary at every call site. (b) Make every intrinsic return double — loses base-10 exactness for SUM/MOD/INTEGER-PART and breaks ROUNDED determinism.

### D2. One declarative IntrinsicCatalog table (name → §2023:15.2 type, RESULT-TYPE RULE, arity, arg categories, runtime-method-or-fold) is the single source of result-category truth, consulted during emission.

**Rationale.** Replaces the legacy ad-hoc AlphanumericFunctions HashSet + scattered special-cases with one table that the NumPrimary, DISPLAY, MOVE-source, and condition-operand paths all consult. Decades-sustainable: adding a function is one row. Fits the bound-tree pipeline (the binder consults the catalog once and produces a structured bound node; no shared branch-level IR; back ends only print the emit tree lowered from it — the dual-backend discipline, SSOT §1.1/§18 #23).

**⛔ THE TYPE COLUMN IS A RULE, NOT A SCALAR — and this decision was silently false for a year.** Twenty §15 functions do not have a constant type: their own §15.x.1 clause carries a table whose left column is an ARGUMENT property and whose right column is the function type ("The type of this function depends on the type of argument-1 as follows"). A scalar column cannot express that, so each such function needed a hand-written exception in the binder — and only five ever got one, in **two separate name lists** (CA25's `RuntimeMethod is "UpperCase" or "LowerCase" or "Reverse"`, V54's `Name is "MAX" or "MIN"`). The other ten stayed mislabelled, every one a silent under-rejection: a national result labelled alphanumeric passes the §2023:14.9.25.3 Table-16 MOVE guard instead of being rejected by it. **Three mechanisms decided one property, so "the single source of result-category truth" named a file that was not one.**

The row now carries `IntrinsicResultRule` — seven spec-derived shapes covering all twenty functions (`FollowsArgument1` alone covers ten) — and `IntrinsicResultType.Resolve` is the ONE reader, called from the generic bind path **and from every bespoke one**, and its answer is stored on the node (`BoundIntrinsicCall.ResultType`, asked once when the call is built from its arguments as written) — every later reader reads the node, because `OperandOrder.Window.Settle` swaps a frozen argument for its compiler temporary (§2023:8.4.3.2.4 GR2) and a type re-resolved from the swapped arguments differed from the call as written. That last clause is load-bearing: TRIM and SUBSTITUTE parse phrase keywords and build their own bound node, so a correct catalog row left them wrong until their construction sites read the rule too — the two-arm dispatch in its silent form, with the fix present and every test green.

**The resolved type is also the function's §2023:14.9.25.3 Table-16 ROW as a MOVE sender (kb/Work PB73, adjudicated).** §2023:15.2 GR5 gives an INTEGER function "no digits to the right of the decimal point" and item 4 gives a NUMERIC function only "an operational sign"; §2023:8.4.3.2.3 SR11 says a numeric function is never an integer operand "even though a particular reference … might yield an integer value". So `MoveBinder` builds the intrinsic sender's `Table16Operand` with `IsNonInteger = ResultCategory is Numeric && !OperandClass.IsIntegerOperand(call)` — the ONE integer classifier, resolved per call, so `MAX(3 -14 8)` is the Integer row and `MAX(1.5 2)` the Noninteger one — and Table 16 refuses a NUMERIC function into an alphanumeric / national / boolean / alphabetic receiver (COBOL0819) exactly as it refuses a noninteger literal or item. `--permissive` keeps the earlier admission with a warning (the CONFORMANCE.md item-92 text form). Before this the computed-sender arm carried `IsNonInteger: false` for every function, an under-rejection.

**Resolve returns the §2023:15.2 TYPE, not the category.** `ResultCategory` folds INTEGER, NUMERIC and INDEX into `PicCategory.Numeric` — correct for every consumer that exists today, and precisely why resolving to a category would have made the four integer-following rules unrepresentable, i.e. dead members reading as coverage. Resolving the type keeps D1's §2023:15.2 classification intact and leaves the answer already correct for the first consumer of integer-ness that arrives.

**Rejected alternatives.** Per-call-site if/else chains (the legacy ad-hoc approach) — violates the refactor-first/canonical-dispatch doctrine and drifts out of sync, which is what the two name lists did. A class-per-function hierarchy — over-engineered for a static catalog.

### D3. Model every special register as a synthesized DataItem registered in the symbol table's data-name table (DataNames.cs) (with type, storage class, read-only/fold flags).

**Rationale.** A register read/store then reuses the EXACT CobolNum/CobolString paths every data item uses — zero special-case in the verb emitters. RETURN-CODE/TALLY are static long fields; WHEN-COMPILED/LENGTH OF fold to constants; ADDRESS OF→ManagedPointer.

**Rejected alternatives.** A parallel special-register subsystem with its own read/emit logic — duplicates the data path (two mechanisms for one job, the banned anti-pattern).

### D4. Figurative constants are context-materialized sentinels resolved at the use site against the receiver's category+width (§2023:8.3.3.6), never fixed strings/values of their own.

**Rationale.** A figurative has no intrinsic length/type; ZERO is 0L to a numeric receiver but '0'-fill to alphanumeric; ALL lit + symbolic-char repeat-to-width. Materializing at the site is the only spec-correct model.

**Rejected alternatives.** Pre-expanding a figurative to a fixed-width string at parse time — wrong, since width is only known at the receiver, and numeric vs alphanumeric meaning diverges.

### D5. HIGH-VALUE/LOW-VALUE on the UTF-16 string substrate = U+FFFF/U+0000 for BOTH classes (owner decision kb/Work R52).

**Rationale.** §2023:8.3.3.6.4 GR6/GR7 define them as the characters with the highest/lowest ordinal position in the collating sequence, and the native alphanumeric and national sequences are both the 65,536 UTF-16 code units in code-unit order (DOC-A.1-31/-188), so `FUNCTION ORD(HIGH-VALUE)` is 65536 and no character compares above HIGH-VALUE. One member answers it everywhere: `WiseOwl.Cobol.Runtime.Values.Text.NativeCollatingSequence`. On a one-byte medium, and in a byte-form leaf's image, HIGH-VALUE is the byte 0xFF by the storage-byte law (`StorageByte`, design WISEOWL_COBOL_FILES D29).

**Rejected alternatives.** U+00FF for alphanumeric HIGH-VALUE (the former pin) — left U+0100..U+FFFF ordered above "the highest character". Storing a byte sentinel — reintroduces the byte substrate.

### D6. Date/time/WHEN-COMPILED nondeterminism handled by an injectable clock (CobolSystem.Clock) in the runtime.

**Rationale.** CURRENT-DATE, ACCEPT FROM DATE/TIME, and WHEN-COMPILED are nondeterministic; an injectable clock makes conformance .out comparison reproducible (the legacy already needs this) and keeps the generated C# testable.

**Rejected alternatives.** Direct DateTime.Now calls — untestable, breaks golden-output conformance.

### D7. Compute LENGTH OF / FUNCTION BYTE-LENGTH from compile-time PIC+USAGE byte-size metadata kept in PicInfo; keep FUNCTION LENGTH (character positions, §2023:15.50) separate from LENGTH OF/BYTE-LENGTH (byte size).

**Rationale.** The byteless data model stores no byte count, but byte-size is a pure function of PIC+USAGE known at compile time, so it folds to a constant. FUNCTION LENGTH counts character positions (already folded in legacy BindLength); LENGTH OF/BYTE-LENGTH count bytes — for COMP/COMP-3 these differ and must not be conflated.

**Rejected alternatives.** Treating LENGTH OF == FUNCTION LENGTH — wrong for COMP/COMP-3/national where byte size != char positions. Storing a runtime byte length — reintroduces byte bookkeeping.

### D8. Per-edition gating (G1): availability is an edition window (IntroducedIn/RemovedIn from `docs/VERSION_CHANGE_REFERENCE.md`), enforced by the binder against `--std` with a specific diagnostic — the co-equal obligation to implementing the behavior. An intrinsic function's window is `IntrinsicFunctionNames`' (`WiseOwl.Cobol.Editions`), the one list of the function names by edition: the catalog's `Window` is read from it, and so is the COPY REPLACING operand screen of the front end, which cannot see the catalog. Its introductions are held to `tests/version-matrix/intrinsic-introductions.json` — each edition's own new-function list, committed with its source passage (the 2014 list is §2014:E.2 item 13, re-read from the text on every run) — by `IntrinsicIntroductionDriftTests` (ABS is a 2002 function, not 2014); and each edition's whole list to that edition's §8.11. A new function adds its name to both lists of the edition whose standard introduces it; a catalog row without a name there fails at start.

**Rationale.** The intrinsic library is one of the most edition-varying surfaces in the standard: the FUNCTION facility postdates base COBOL-85, and 2002/2014/2023 each add (and occasionally remove or alter) functions, special registers, and figuratives (e.g. NULL). The mission is four compilers in one executable (ISO COBOL 1985 / 2002 / 2014 / 2023). Every edition-varying construct carries TWO co-equal obligations: (1) the complete per-edition ISO-spec behavior in every edition that HAS it; (2) the correct DIAGNOSTIC in every edition that LACKS it (not-yet-introduced or removed) — "FUNCTION X requires COBOL-yyyy; current --std is yyyy". Tests (NIST etc.) only VERIFY; they never SCOPE. Window data comes from `docs/VERSION_CHANGE_REFERENCE.md`, the 130-row edition-change checklist (2002→2023 deltas ONLY — it has NO 85→2002 rows; derive 85↔2002 gating from the 2002 standard / the ISO2023_CONFORMANCE_PLAN M2 catalog). The version test matrix (`docs/VERSION_TEST_MATRIX_DESIGN.md`, the (construct × edition) matrix; Phase 0 done) gains a (function × edition) row per catalog entry: compiles+behaves inside the window, rejected-with-diagnostic outside it.

**Rejected alternatives.** Per-edition grammar gating — availability is a binding-time property of an identical token stream, and the diagnostic must NAME the function and editions. A separate per-edition allowlist file — duplicates the catalog (two mechanisms for one job, the banned anti-pattern).

## C# mapping (the RoslynBackend rendering; the CIL back ends print the same emit tree as IL, calling the same runtime entry points)

RETURN-TYPE DISCIPLINE (§2023:15.2) — the spine, with examples:

  COBOL: COMPUTE R = FUNCTION SQRT(N)            [N is PIC 9(4), R is PIC 9(4)V99]
  C#:    R = FixedPointStore.Store((long)(System.Math.Sqrt((double)N) * 100m_pow), 2, _P_R);
         // SQRT is a floating-point function → double; result re-scaled into R's NumX at scale 2, stored via the
         // singular FixedPointStore.Store path. (The emitter wraps the double result back to NumX at the receiver scale.)

  COBOL: COMPUTE T = FUNCTION SUM(A B C)         [exact numeric function → NumX]
  C#:    T = FixedPointStore.Store(StatisticalFunctions.SumScaled(new[]{(A,0),(B,0),(C,0)}), 0, _P_T);
         // SUM is an EXACT numeric function: arguments flow as (unscaledLong, scale) pairs; result is NumX → Store.
         // NOT decimal. Scale alignment uses the same Align/Combine machinery the arithmetic verbs already use.

  COBOL: MOVE FUNCTION UPPER-CASE(NM) TO OUT     [alphanumeric function → string]
  C#:    OUT = CobolString.Store(TextFunctions.UpperCase(NM), 10);

  COBOL: COMPUTE F = FUNCTION FACTORIAL(20)      [integer function, overflows long]
  C#:    F = FixedPointStore.Store((long)NumericFunctions.Factorial(20), 0, _P_F);
         // integer functions → long; FACTORIAL past 20 computes in Int128, past 33 on the exact form (CobolExact).

THE CATALOG (declarative, in WiseOwl.Cobol.Compiler.Binding):

  enum IntrinsicType { Alphanumeric, Boolean, National, Numeric, Integer, Index }  // ISO §2023:15.2
  enum ArgArity     { Fixed, OptionalTrailing, Variadic }                          // §2023:15.3
  enum IntrinsicBind { Fold, Runtime }                                             // compile-time vs runtime call
  readonly record struct IntrinsicSig(string Name, IntrinsicType Type, PicCategory ResultCategory,
      ArgArity Arity, int MinArgs, int? MaxArgs, IntrinsicBind Bind);
      // Window: the edition window (85/2002/2014/2023) of IntrinsicFunctionNames; the binder rejects a FUNCTION outside it
      // for the year of Options.Edition with a per-edition diagnostic (D8)
      // ⛔ The row names NO runtime member: Name is the function's identity and every consumer keys on it —
      // the bound layer's carrier rules and the lowering's arms, which name each body they emit through a nameof-anchored
      // IntrinsicBody constant (IntrinsicBody.Factorial, Lowering/Emit/IntrinsicBodies.cs).
  static class IntrinsicCatalog {
      static readonly Dictionary<string,IntrinsicSig> _t = new(StringComparer.OrdinalIgnoreCase){ ... ~95 rows ... };
      public static bool TryGet(string name, out IntrinsicSig sig) => _t.TryGetValue(name, out sig);
      // category-polymorphic resolution for MAX/MIN at the call site:
      public static IntrinsicSig Resolve(string name, IReadOnlyList<PicCategory> argCats) { ... }
  }

BINDER HOOK — the function-call operand cell binds to a structured node the
backends render (ALL semantics — availability per D8, arity/category checks, table(ALL) expansion, MAX/MIN resolution —
happen in the binder; the sketch below is the RoslynBackend RENDERING; the CIL back ends print the SAME emit-tree node as a
direct call to the same `WiseOwl.Cobol.Runtime` method):

  // Args are BoundOperand (not BoundExpr — string-argument functions take alphanumeric operands, see the status
  // banner) and the binder sets Collate for CHAR/ORD under a non-identity PCS:
  sealed record BoundIntrinsicCall(IntrinsicSig Sig, IReadOnlyList<BoundOperand> Args, PicCategory ResultCategory, bool Collate = false) : BoundExpr;
  // RoslynBackend, numeric result — the function-call operand cell returns:
  if (pe.functionCall() is { } fc) return EmitIntrinsicNum(fc);   // → NumX (numeric/integer/exact)
  // in ReadAsString / SendAsString / OperandAsString: if functionCall && result is alphanumeric → EmitIntrinsicStr(fc)

  private NumX EmitIntrinsicNum(Core.FunctionCallContext fc){
     string name = fc.functionName().GetText();
     if (name.Equals("LENGTH",IC)) return new NumX($"{FoldLength(arg0)}L", 0);     // §2023:15.50 compile-time fold
     var sig = IntrinsicCatalog.Get(name);
     var args = BindIntrinsicArgs(fc, sig);                                         // table(ALL) expanded, typed per sig
     return sig.Name switch {                        // the arm is the FUNCTION's; the body it emits is an IntrinsicBody constant
        "FACTORIAL" => new NumX(Body(IntrinsicBody.Factorial, IntArg(ic, 0)), 0),   // a call node of the family
        _ when sig.Float => RenderFloat(ic, Binary64Body(sig)),   // the one function → binary64-body table
        ...                                          /* exact: a body of the family at a known scale */
        _ => Loud(...) };
  }

SPECIAL REGISTERS — synthesized DataItems (in DataBinder bootstrap), reusing the normal read/store paths:

  // RETURN-CODE: a real static long field + a synthesized numeric DataItem in ByName, NumProfile S9(4).
  private static long RETURN_CODE = 0L;        // also written by GOBACK/STOP RUN and read as $? exit code (cross-dep: control-flow/CALL)
  // WHEN-COMPILED: compile-time-folded constant string item (§2023:15.99.3 RV1 — the 21-char YYYYMMDDHHMMSShh±hhmm
  // form, same structure as CURRENT-DATE, rendered by the ONE DateTimeFunctions.Format21 formatter).
  private const string WHEN_COMPILED = "2026060812000000+0000";  // captured at compile (injectable for determinism)
  // LENGTH OF X / FUNCTION BYTE-LENGTH(X): folded long from PicByteSize(item):
  long _len_of_X = 18;   // PIC byte-size computed from PIC+USAGE metadata (NOT stored anywhere at runtime)
  // ADDRESS OF X → ManagedPointer; LINAGE-COUNTER/LINE-COUNTER/PAGE-COUNTER → owned by file/RW subsystem.

FIGURATIVE CONSTANTS — context-materialized at the use site (WiseOwl.Cobol.Compiler.Binding.Figurative):

  enum Fig { None, Zero, Space, HighValue, LowValue, Quote, Null, AllLiteral }
  // MOVE ZERO TO X → CobolString.Store(new string('0', width), width)  [alphanumeric receiver]
  // MOVE ZERO TO N → FixedPointStore.Store(0L, 0, _P_N)                        [numeric receiver]
  // MOVE SPACES TO X → CobolString.Store(new string(' ', width), width)
  // MOVE HIGH-VALUES TO X → CobolString.Store(new string('ÿ', width), width)   [alphanumeric]
  // MOVE LOW-VALUES  TO X → CobolString.Store(new string('\0', width), width)
  // MOVE ALL "AB" TO X(5) → CobolString.Store("ABABA", 5)              [§2023:8.3.3.6 repeat-to-width-then-trim]

INITIALIZE — compile-time walk → typed stores (WiseOwl.Cobol.Backend.CSharp):
  // INITIALIZE REC → for each elementary leaf: numeric→Store(0L,...); alphanumeric→Store(spaces,...)
  // INITIALIZE REC REPLACING NUMERIC BY 1 / TO VALUE → per-leaf override; OCCURS → emitted as a for-loop over the array.

SET — dispatch by target kind (WiseOwl.Cobol.Backend.CSharp.EmitSet):
  // SET IDX TO 3            → IDX = 3;                       (index = long)
  // SET P TO ADDRESS OF X   → P = ManagedPointer.Of(ref X);
  // SET SW TO ON/OFF        → SW = true/false;              (mnemonic switch = bool)
  // SET FLAG-IS-OK TO TRUE  → FLAG = <the 88's first VALUE>; (cond-name; depends on G2-cont 88-level support)

ACCEPT/DISPLAY SYSTEM SOURCES — WiseOwl.Cobol.Runtime.CobolSystem with an injectable clock:
  static class CobolSystem { public static IClock Clock = SystemClock.Instance;
     public static string DateYYMMDD()  => Clock.Now.ToString("yyMMdd");
     public static string TimeHHMMSScc()=> Clock.Now.ToString("HHmmss") + Cs(Clock.Now);
     public static long DayOfWeek()     => ((long)Clock.Now.DayOfWeek + 6) % 7 + 1;  // 1=Mon..7=Sun
     /* DAY (yyDDD), DateYYYYMMDD, DayYYYYDDD likewise */ }
  // ACCEPT X FROM DATE  → X = CobolString.Store(<image of AcceptSource.Date()>, width)  (or numeric Store if X is numeric)
  // DISPLAY A B UPON SYSERR → System.Console.Error.WriteLine(imageA + imageB)

THE RECIPE TABLE. How each of the 94 functions is lowered is one table, `Lowering/Emit/FunctionRecipes.cs`: a total switch from
`IntrinsicFunction` to a `FunctionRecipe`. A `NumericRecipe` has one body per carrier the function has: the scaled Int128 body
(`Scaled`, in `ScaledFunctionRenderer.cs`, whose methods each take their arguments their own way), the body over the exact wide
intermediate (`Wide`, `RenderWide`), the native cross-aligning list's whole value (`WholeAligned`, `RenderWholeAligned`), the body over a
run-time-scaled exact argument (`ExactUnary`, `RenderExactUnary`), the SDIDI body per arithmetic mode (`NativeSdidi`, `StandardSdidi`,
`RenderDec`), the standard-mode expression and the binary64 body. An SDIDI or binary64 body names its INTAKE (how its argument list is
built: `SdidiIntake`, `Binary64Intake`); how the exact bodies take their arguments' scale and state their value's follows from the function's
`ValueShape`. The renderer holds one arm per intake or shape, never one per function. A `CharacterRecipe` is a function of characters or bits.
Which column a call takes is `FunctionCarrierLaw.Decide`'s answer, not the table's: one pure function of the function's `NumericProfile` (the
shape of its value, its columns, its family), its arguments' carriers, the arithmetic mode and the receiver, asked by the bind-time lane walk
(`FunctionValueLane`) and by the renderer (`IntrinsicRenderer.CarrierOf`); `docs/rearchitecture/DESIGN-intrinsic-functions.md` §5.4 and §5.6.
The table is refused when it is built if a recipe's bodies are not the columns the profile declares (`FunctionRecipe.Checked`).

## Hard problems

### Intrinsic return type vs the native scaled-long substrate: SUM/INTEGER-PART must stay exact base-10, SQRT/trig are inherently floating, FACTORIAL overflows long.

Three-way split by §2023:15.2 type: exact-numeric intrinsics return NumX (unscaled long + scale) and route through FixedPointStore.Store with the receiver's scale+ROUNDED; floating-point-math intrinsics compute in double then the emitter rescales the double result back into the receiver's NumX scale; integer intrinsics return long, escalating to Int128 and then, where the arguments' descriptions do not keep the value on it (`IntrinsicCarrierFacts.ValueMayLeaveCarrier`: INTEGER-OF-BOOLEAN of more than 127 positions, FACTORIAL past 33), to the exact `CobolExact`.

### HIGH-VALUE/LOW-VALUE/custom ALPHABET on a UTF-16 string substrate — the spec defines them by collating-sequence ordinal, but there is no byte image.

Map HIGH/LOW-VALUE to U+FFFF/U+0000 in both classes (D5; owner decision kb/Work R52), the extremes of the 65,536-character native sequence. Custom ALPHABET/collating, CODE-SET round-trip, and REDEFINES-over-bytes are explicitly the char↔byte boundary deferred to G6; SPECIAL-NAMES ALPHABET config is threaded into a collating table that feeds Compare/CHAR/ORD/figuratives when G6 lands.

### LENGTH OF / BYTE-LENGTH want a byte count that the byteless model never stores.

Keep a compile-time PicByteSize derived from PIC+USAGE in PicInfo (DISPLAY=char count; COMP=1/2/4/8 by digits; COMP-3=digits/2+1; national=2×chars) and fold LENGTH OF/BYTE-LENGTH to that constant. Keep it strictly separate from FUNCTION LENGTH (§2023:15.50 character positions).

### RETURN-CODE has a triple role: a readable/writable special register, the process exit code, and the conduit for CALL RETURNING / GOBACK.

Model RETURN-CODE as a synthesized static long DataItem (normal read/store), have GOBACK/STOP RUN read it for the process exit code, and document the cross-dependency with the control-flow/CALL subsystem so they wire writes into the same field (one canonical location, no second mechanism).

### SET cond-name TO TRUE, SET index, and class/condition-name conditions depend on data-division features (88-level binding + OCCURS INDEXED BY are bound in DataBinder; level 66 is still skipped).

The SET dispatch slots (index→long, cond-name→store the 88's first VALUE into its parent, switch→bool, pointer→ManagedPointer) rely on the 88-level binding and INDEXED BY dependencies (`Condition88`, DataBinder index-name registration), so the cond-name/index arms are implemented directly; only the level-66 and switch-mnemonic dependencies remain stubbed — the catalog/registry spines do not depend on this.

### TWENTY functions are category-polymorphic — the result TYPE follows the arguments, per the §15.x.1 result-type table each one carries.

⚠ **The rule is §15-wide, never a MAX/MIN quirk**: treating it as a two-function quirk produces a two-function fix. The catalog row carries `IntrinsicResultRule` and `IntrinsicResultType.Resolve` reads it at bind time; the population is the set of §15.x.1 clauses that carry a result-type table, so this list is documentation, never the register.

The seven shapes, and the functions each covers:

| Rule | Functions | The table it implements |
|---|---|---|
| `FollowsArgument1` | BASECONVERT §2023:15.12 · FORMATTED-CURRENT-DATE §2023:15.38 · FORMATTED-DATE §2023:15.39 · FORMATTED-DATETIME §2023:15.40 · FORMATTED-TIME §2023:15.41 · LOWER-CASE §2023:15.57 · REVERSE §2023:15.78 · SUBSTITUTE §2023:15.87 · TRIM §2023:15.96 · UPPER-CASE §2023:15.97 | Alphabetic→Alphanumeric · Alphanumeric→Alphanumeric · National→National |
| `IntegerFollowsArgument1` | ABS §2023:15.7 · HIGHEST-ALGEBRAIC §2023:15.43 · LOWEST-ALGEBRAIC §2023:15.58 · SMALLEST-ALGEBRAIC §2023:15.83 | Integer→Integer, every other admitted row→Numeric |
| `IntegerFollowsAllArguments` | RANGE §2023:15.76 · SUM §2023:15.88 | All arguments integer→Integer · otherwise Numeric |
| `FollowsUniformArguments` | MAX §2023:15.59 · MIN §2023:15.63 | the six-row table below |
| `FollowsConcatArguments` | CONCAT §2023:15.18 | keyed on class AND usage |
| `FollowsDestinationFormat` | CONVERT §2023:15.19 | keyed on the destination KEYWORDS, not an argument |
| `Fixed` | everything else | §15.x.1 states one type, or §2023:15.2/§2023:15.6 does |

**WHAT "INTEGER ARGUMENT" MEANS to those rows.** `IntrinsicResultType.IsIntegerArgument` reads §2023:15.3 AR6 (at COBOL-85 §1989:A.2.2 AR4): an argument is Integer when it is an integer item, an integer literal, an integer-type function, or "an arithmetic expression that will always result in an integer value" - and the last is decided by `TypeSixClassifier.IsAlwaysIntegral`, the SAME classifier the §2023:15.3 type-6 refusal screen asks: there is one answer to "is this expression an integer". It decides by the VALUE of the expression, normalised to a polynomial in its terms (the type-6 intake section below states the classifier). So `ABS(I2 + 1)`, `ABS(- I2)`, `ABS((I2))`, `MAX(I2 + 1 1)`, `ABS(FUNCTION INTEGER(S) + 1)`, `ABS(LINAGE-COUNTER OF F + 1)`, `MAX(WN / 2 * 2)` and `MAX(S * 10)` are INTEGER functions (and `FACTORIAL(ABS(I2 + 1))`, `FACTORIAL(MAX(S * 10) - 12)` compile), while `ABS(S2 + 1)` over a scaled item and `ABS(I2 / 2)` stay Numeric. The VALUE is read, not the form, and it is the value the ARITHMETIC stores: a literal-only subtree holding a quotient whose exact value is a non-terminating decimal (`1 / 3 * 3`, exactly 1, stored as 0.99999999 by the arithmetic), or a terminating one longer than the 14 fraction digits a nested quotient is certain to keep (`1 / 1048576 * 1048576`), is not proof, so `ABS(1 / 3 * 3)` stays Numeric and returns what `COMPUTE` stores (`IntegralExpression.QuotientsAreExact`, reading `CobolNum.NestedQuotientScale`). A call is a term, never read as the expression it stands for: `SQRT(N) - SQRT(N) + 5` is 5 (the same pure term cancels), while `S2 - FUNCTION MAX(S2)` over a scaled S2 is not proven (MAX(S2) and S2 are different terms), so it is an undecided argument, accepted and checked at run time (kb/Work PB5889), and a Numeric one for the type tables. The value-not-form reading: `ABS(I2 + 1.0)`, `ABS(1.5 + 0.5)` and `ABS(4 / 2)` are Integer too, while a LONE literal, bare or parenthesized, keeps the FORM reading of §2023:8.3.3.3.2 (`ABS(1.0)` and `ABS((1.0))` are Numeric, and a floating-point literal keeps its established device image). An integer function has "no digits to the right of the decimal point" (§2023:15.2), and ABS, MAX, MIN, RANGE and SUM return their argument at the argument's own scale, so the binder hands a call that RESOLVED to the Integer row its arguments in scale-0 form (`IntrinsicResultType.IntegerRowArguments`, rewriting through `IntegralExpression.IntegralForm`): a literal written with fraction digits becomes its integer literal (`MOVE FUNCTION ABS(I2 + 1.0) TO A10` stores `4`, as `ABS(I2 + 1)` does), and an argument still computed above scale 0 (`S * 10`, `WN / 2 * 2`) is wrapped in `FUNCTION INTEGER-PART` (§2023:15.49.1), which keeps its exact integral value. A row DECLARED Integer (FACTORIAL, MOD) takes type-6 arguments that the renderer's intake already reads as integers. The statement positions that read `OperandClass.IsIntegerOperand` (PERFORM ... TIMES, the §2023:8.8.4.2.5 relation screen) still want an integer ITEM, literal (by FORM, §2023:8.3.3.3.2) or integer function.

**MAX/MIN in full** (§2023:15.59.1/§2023:15.63.1, over the uniform §2023:15.59.3/§2023:15.63.3 AR2 argument list): alphabetic or alphanumeric → an ALPHANUMERIC result (the selected string); NATIONAL → a NATIONAL result (the selected national string — NOT alphanumeric); INDEX → an INDEX result; all-integer → an INTEGER result; otherwise → NUMERIC. The size of an alphanumeric or national result is the size of the selected argument-1 (§2023:15.59.4/§2023:15.63.4 RV3). ⚠ The rows are CLASSES (§2023:8.5.2.1 Table 2), **not** `PicCategory` values, so `UniformArgumentType` asks the one class reader, `OperandClass.ClassOf`, projected by `TableTwoClass`. A category cannot tell two of the rows: an index data item and an INDEX FUNCTION (§2023:8.5.2.8) are both carried with category Numeric, and a numeric-edited item of usage national is class national while its category is NumericEdited. A category-keyed test gives such a list a plausible wrong type rather than a visible failure. The collating sequence MAX, MIN, ORD-MAX and ORD-MIN compare by, and the character classification of UPPER-CASE and LOWER-CASE, are chosen by class too (`CollatingSelection.OperandCategory`). `IntrinsicResultTypeTableTests` binds every argument-typed function over every kind of argument, and MAX and MIN over every ordered pair of kinds, against the tables.

**ORD-MAX §2023:15.71 / ORD-MIN §2023:15.72 are `Fixed` and share none of this.** They always return an integer ordinal — their §2023:15.71.1/§2023:15.72.1 clauses carry no result-type table at all — but they DO dispatch their comparison to the string body by the same argument category. That choice is a fact the binder records on the call, `BoundIntrinsicCall.ComparesStrings`, deliberately kept separate from the result-type resolution: folding the two together is what made the old code read as if MAX's type and MAX's comparison body were one decision.

**The FORMATTED-\* family is the row most easily read backwards.** Their type follows argument-1 — the FORMAT literal (§2023:15.38.3 AR1 and siblings admit "a national or alphanumeric literal") — so `FUNCTION FORMATTED-DATE(N"YYYYMMDD" D)` is a NATIONAL function even though what it renders is an integer date.

**A FORMAT literal is parsed once per run unit.** §2023:15.38.3 AR1, §2023:15.39.3 AR1, §2023:15.40.3 AR1,
§2023:15.41.3 AR1, §2023:15.48.3 AR1, §2023:15.79.3 AR1 and §2023:15.92.3 AR1 make argument-1 a literal, so its segments are a
compile-time constant. `DateTimeFormat.FormatOf` holds each format's `DateTimeFormat` (the segment array of the one tokenizer,
`DateTimeFormat.Tokenize`, and the facts read off it: UTC, date, time, week, ordinal and calendar fields, the fraction's digit count,
the image's length), parsed on the first call that names the literal; `EmitFormatted` writes the image into one
`string.Create` buffer, `Analyze` reads the same segments, and the compile-time `FormatFractionDigits` reads the same parse.
The binder's `DateTimeFormatGrammar` is still a separate recognizer; one parse for both waits on the DateTimeFunctions
extraction (DESIGN-architecture-review §8.3 (3)).

### FUNCTION argument shapes: table(ALL) expansion, optional trailing args (e.g. RANDOM seed), and variadic statistical functions — REAL argument parse trees (P7 Step 12).

FUNCTION arguments parse through the grammar (`functionArgList` — the lexer suppresses the SUBSCRIPT push after
`FUNCTION functionName`, reads the §2023:8.3.5 comma/semicolon separator as the space it stands for (a `LIST_SEPARATOR` token before a sign alone), and lexes
sign-adjacent-after-separator literals as `SIGNED_*` per §2023:8.7.1/§2023:8.3.3.3.2, so `MAX(A -4)` is two arguments and
`MAX(A - 4)` one). Each argument binds via `BindArgOperand` — non-numeric literals stay categorized literal
operands, a sole data reference stays a `BoundFieldOperand`, anything arithmetic goes through the ONE
`ArithmeticExpressionBinder.BindExpr` and wraps as `BoundComputedOperand` — with a `table(… ALL …)` argument bound by
`TryBindAllArgument` as ONE enumerating operand (below), driven by the catalog's arity model
(Fixed/OptionalTrailing/Variadic). The five phrase-keyword functions
(TRIM/FIND-STRING/SUBSTITUTE/CONVERT/MODULE-NAME) classify bare-word arguments by name (`KeywordWordOf`) and each
walks its §15.x.2 general format BY POSITION, never as an order-free keyword harvest — CONVERT's slot 0 is ALWAYS
argument-1 and binds as an operand, so a data item named one of the §2023:8.10 context-sensitive words (NAT/ANUM/HEX/
BYTE, reserved only where CONVERT's format permits them) stays a legal argument-1, and an operand after the format
words is rejected (FMT-15.19.2); the §2023:8.9
reserved-word funnel skips a BARE argument word (a §15 phrase-word position is not a provable user-word slot).
The keyword-omitted reference form (D2 — no grammar alternative of its own) parses its arguments as its reference's
`subscriptPart`, whose items are the SAME `functionArgument` rule (`IntrinsicBinder.ArgumentsOf`; there is no
`FunctionArgFragment` text re-parse and no lexer `PrimeFunctionArgs`), and
`UdfBinder.UdfBindCall` binds its arguments through the same `BindArgOperand` — ONE argument pipeline; the former
hand-rolled per-segment recursive-descent parser is deleted. That pipeline is also where §2023:8.4.3.2.4 GR2's LEFT-TO-RIGHT
argument order is settled for every function: `BindArgOperand` records each bound operand into the
`OperandOrder` window `BindIntrinsicCore` opened, and `Settle` stores an earlier argument into an intermediate result
item when a later argument's user-function activation would otherwise be evaluated first (see
INTERPROGRAM_DESIGN.md).

**The §2023:15.3 argument-rule SCREEN (`IntrinsicArgumentRules`, driven from `IntrinsicCallTail.CheckArgumentClasses` after
arity and before every per-function arm) is a per-position SCHEMA, not a class column**: each catalogued function has an `ArgSchema` — per-position `ArgRule`s plus a variadic tail — whose
class KIND (`'n'` numeric, `'i'` §2023:15.3 type-6 integer, `'s'` the string family — class alphabetic, alphanumeric or
national, `'a'` class alphanumeric or national (alphabetic out), `'b'` boolean, `'c'` CONCAT's
all-but-index/object/pointer, `'p'` the MAX/MIN-family negative list, `' '` no arguments) is one predicate among
several: the position may also carry `ArgPredicate`s — `MinWidth`/`ExactWidth` in character positions (§2023:15.57.3 /
§2023:15.97.3 / §2023:15.78.3 AR1's "at least one character position", §2023:15.70.3 AR1's and §2023:15.96.3 AR2's "one character",
decided only on a STATIC width), `IntegerDataItemOrLiteralOnly` (§2023:15.37.3 AR3's "an integer data item or integer literal", which §2023:15.12.3 AR1's bases echo: the shape below plus the literal's FORM, so `2.0`, integral in value but no integer literal by §2023:8.3.3.3.2, is refused), `DataItemOrLiteralOnly` (the SHAPE of §2023:15.18.3 AR1's "data items or literals" (the CONCAT tail) and §2023:15.12.3 AR1's argument-1; narrower than type 6 — an
arithmetic expression, a parenthesized item or literal included, is barred outright; a nested function-identifier is a
data item and stays legal when its function is an integer function; `IsCoercible` says `--permissive` coerces the violation at an integer
position only), `DataItemOnly` (§2023:15.48.3 AR3's "shall be a data item": a literal,
a figurative constant or an expression is refused, a data reference or a function-identifier admitted), both asking the
ONE `IntrinsicArgumentRules.IsDataItem` — §2023:8.4.3.2.4 GR1 makes a function-identifier "a temporary data item",
`NotStrongGroup` (§2023:15.59.3 /
§2023:15.63.3 / §2023:15.71.3 / §2023:15.72.3 AR1's "nor shall it be a strongly-typed group item"), `CharacterCategory` (the
CATEGORY-worded rows — NUMVAL §2023:15.67.3, NUMVAL-F §2023:15.69.3, NUMVAL-C §2023:15.68.3 and TEST-NUMVAL-C §2023:15.94.3 AR1, ORD
§2023:15.70.3 AR1 — bar the three EDITED categories, which Table 2 folds into the class the kind admits; the CLASS-worded
TEST-NUMVAL, TEST-NUMVAL-F, LOCALE-DATE and LOCALE-TIME carry none — each clause's own wording decides), and the zero-length-LITERAL
clause — and the schema a `CrossArgRule` (`AllSameClass` for MAX/MIN/ORD-MAX/ORD-MIN r2/r3, `MatchArgument1` for
FIND-STRING, NUMVAL-C/TEST-NUMVAL-C, INTEGER-OF-FORMATTED-DATE, SECONDS-FROM-FORMATTED-TIME, TEST-FORMATTED-DATETIME,
TRIM, SUBSTITUTE).

**The class lattice is FINER than §2023:8.5.2.1 Table 2's class column, and the difference is projected in exactly one
place**. `Table2Class` carries one member finer than the class it belongs to —
`NumericEditedDeEditing`, category numeric-edited, whose CLASS is alphanumeric — kept apart so a CATEGORY-worded
rule can see the category Table 2 folds away. §2023:15.68.3 is why both readings are needed of one operand: r1 is
category-worded ("Argument-1 shall be of category alphanumeric or national") and r2 is class-worded ("shall be of
the same class as argument-1"), and §2023:8.5.2.1's closing sentence ("refers to the category unless class is
specifically indicated") is what keeps them apart. `ItemClass.TableTwoClass` is the ONE reader of
"what class is this operand, for a rule that says CLASS"; `ByClass(...)` derives every CLASS-worded `Admissible`
arm from it (`'n'`, `'i'`, `'b'`, `'s'`, `'a'`, `'c'` — so a refined member is admitted by its class, never by
being remembered in the list). There is NO category-worded kind: the hand-listed category set `'t'`
admitted the edited items its own clauses exclude while a bespoke binder arm rejected them for NUMVAL-C alone, so a
category-worded position is the derived class set plus the `CharacterCategory` predicate, screened in one place.
**Integer positions are derived from §2023:15.6 Table 21**: every operand position the table types `Int`, and
nothing else, has kind `'i'`, which is what makes §2023:8.4.3.2.3
SR11 complete (it found RANDOM's seed and COMBINED-DATETIME's argument-1). **SR12** — an integer function other than
the integer form of ABS shall not stand where an unsigned integer is required — is
`IntegerArgumentRules.UnsignedIntegerViolation`, asked at the two intrinsic positions that say "unsigned integer":
CONCAT §2023:15.18.3 AR3 and BASECONVERT §2023:15.12.3 AR1 below base 11; the legal ABS form renders through the numeric-
admitting string-argument visitor as its digits. BASECONVERT's whole below-11 condition, "an unsigned integer data item or
literal", is `IntegerArgumentRules.UnsignedIntegerItemOrLiteralViolation`: the rule names a kind of operand (an integer
literal is a numeric literal, §2023:8.3.3.3.2), so an alphanumeric or national literal or item is refused whatever it holds.
`CheckBaseConvertArgs` asks it under a literal base; under a data-item base the call carries the answer
(`BoundIntrinsicCall.BaseConvertIntegerSource`) and `ConversionFunctions.BaseConvert` raises EC-ARGUMENT-FUNCTION when the base's
value is below 11. §2023:15.12.3 AR2's digit rule is one method, `ConversionFunctions.BaseConvertDigitViolation`, asked by the
binder of a literal argument-1 under a literal base and by the run time of the value. **A strongly-typed group is an alphanumeric argument** (§2023:15.3 item
2: "treated as though they were of class and category alphanumeric, unless they are prohibited") — `ClassOfItem`
answers Alphanumeric for it on purpose — and its pointer leaves read as their DOC-A.1-216 storage image and its object leaves as the D-SLOT placeholder image through
`OperandText.AsTransferString` (the one-way reader DISPLAY and a MOVE sender also use). `CrossBlock` composes the projection with the cross rules'
own alphabetic|alphanumeric merge — **projecting FIRST and merging SECOND**, because the projection is a class
fact and the merge is a rule-level exception §2023:15.59.3 AR2 states outright ("with the exception that mixing of
arguments of alphabetic and alphanumeric classes is allowed"). ⚠ EVERY cross clause in the catalogue is
class-worded, which is why `CrossViolation` needs no per-rule axis flag. The order was the defect: a one-case fold
(Alphabetic → Alphanumeric) applied to the UNPROJECTED member left numeric-edited in a block of its own, and all
twelve cross-rule functions rejected `FUNCTION MAX(<PIC ZZ9 item> "A")` and its siblings — legal source, on rules
eleven of whose inventory rows read CONFORMS. Both halves hold: no cross screen
SPLITS a Table-2 class, and every class-worded kind's admissible set is closed under its class.
`ClassOfCategory` maps category numeric-edited to the refined member unconditionally; §2023:8.4.3.3.4 GR6c's national
half is unreachable while `PIC ZZ9 USAGE NATIONAL` is refused at COBOL0899, whose landing owns
the usage-keyed arm in `ClassOfItem` beside `Usage.Index`'s.

`IntegerViolation` decides §2023:15.3 type 6 — "an arithmetic expression that will always result in an
integer value **or** an integer data item" — for four operand shapes: a DATA ITEM, a nested numeric function
(§2023:8.4.3.2.3 SR11), a numeric LITERAL, and an arithmetic EXPRESSION, which the screen refuses only when it names a value of the
operands at which it is not an integer (kb/Work PB5889; the section on the type-6 intake below states the three outcomes). "Always results
in an integer value" is not generally decidable, and the requirement is on the program (§2023:15.3 AR6 "shall be specified", §1989:A.2.2
AR4 "must be specified"), so an expression the compiler can neither prove nor refute is accepted and its value checked at run time. The item test is `PicInfo.IsIntegerDescription` — **the ONE primitive**, and both of
type 6's disqualifying shapes live in it: a declared SCALE > 0, and a FLOATING-POINT usage (a float
item is PICTURE-less, so it carries scale 0 and a scale-only test admitted it; §2023:14.6.8.3 sets its content to "the
algebraic value of the sending operand", so its declared value set contains non-integers and no reference to it is
provably integral). `OperandClass.IsIntegerOperand`, the §2023:15.2 type-5 classifier that also answers every
statement rule saying "shall be an integer" (§2023:14.9.28.3 SR2), reads the SAME primitive as its complement over the
scale, so neither screen can grow an arm the other lacks. The literal test is on the literal's VALUE, through
`NumericLiteral.TryParseExact` — the one exact parser — so the fixed-point form (§2023:8.3.3.3.2) and the floating form
(§2023:8.3.3.3.3, whose GR5 value is the significand times ten to the exponent) are judged alike: `1.0` and `1.0E2` are
admitted, `1.5` and `2.02402299E7` are not. ⚠ A floating-point operand at an integer position is REJECTED under
strict and accepted with a COBOL1627 WARNING under `--permissive` (the documented coercion extension,
`FloatIntegerArgumentPermissiveTests`). Rules a class kind cannot
carry at all live beside the schema on the same axis (`StaticUsageOf` — CONCAT's §2023:15.18.3 AR2/r3 usage halves in
`CheckConcatArgs`, BASECONVERT's argument-1 and CONVERT's usage screens) or in the function's own binder (SUBSTITUTE's per-pair
§2023:15.87.3 AR3 widths — ONE method, `CheckSubstituteZeroLengthArgument2`, called from BOTH of `BindSubstitute`'s
exits and advancing a pair-SLOT counter by each operand's STATIC element count, so an enumeration in the list
stops the walk only where the run-time count genuinely makes the pair role unknowable rather than switching the
whole rule off —, INTEGER-OF-FORMATTED-DATE's "shall be a DATA ITEM" half of §2023:15.48.3 AR3, the date/time FORMAT
literal arm — which admits `ALL "…"` per §2023:8.3.3.6.3 SR1). A schema may DECLARE a position whose rule is not a class
(`ArgClass.Unscreened`, answered by no `Admissible` set) so the positions after it keep their
ordinals: BASECONVERT is `[Unscreened, Integer, Integer]` — argument-1's usage rule is `CheckBaseConvertArgs`', while
argument-2/-3 ("positive nonzero numeric integer literals or data items", Table 21 `Int2`, `Int3`) ride the ONE class
screen plus the data-item-or-literal-only predicate, so an alphanumeric item, a USAGE POINTER item and an ADDRESS OF
base are COBOL1627. The `--permissive` coercion in that screen reaches only an operand that holds
characters to coerce (`IsDigitDecodable`): a pointer or object-reference operand stays an error under it, since the
coercion has nothing to render or decode. Every catalogued function has a row in `Verified` or a
cited reason in `DeliberatelyUnscreened`, so no
function is silently unscreened; the CLASS screen is fail-open by construction (an operand whose class is
undecidable is never rejected) and its leniency is `--permissive`'s. The type-6 EXPRESSION arm refuses only on a counterexample and checks the rest at run time
 (kb/Work PB5889). Witnessed by `pb58_argument_predicates_legal` (the shapes that
must NOT be rejected) and the `pb58-*` negatives (one per rule instance).

### FUNCTION LENGTH (§2023:15.50) and BYTE-LENGTH (§2023:15.14): one fold per function, its arms enumerated from the RULE BRANCHES, and ONE builder for a group whose length is a runtime value.

`LengthBinder.BindLengthFamily` serves BOTH functions (`argument-1 [PHYSICAL]` — §2023:15.50.2 / §2023:15.14.2 — the
keyword consumed by name; a bare word that names a level-1 TYPEDEF is a type-name argument, §2023:15.50.3 AR1 /
§2023:15.14.3 AR1, resolved by `SymbolTable.Identify(word, NameClass.TypeName, report)` because a typedef lives off the data-name namespace) and hands the
operand to `BindLengthFold` (ONE fold for both functions, its unit positions or bytes), whose arms are the returned-value rules in order, never a list of
shapes that happened to be met: a LITERAL folds to its own length (a zero-length literal is ZERO — §2023:8.5.4 — no
`Math.Max(1, …)`; national is 2 bytes/position under BYTE-LENGTH; the literal-class rules DIFFER — §2023:15.50.3 AR1
admits a boolean literal, §2023:15.14.3 AR1 does not); a REF-MOD view rides the runtime string/storage channel (§2023:8.4.3.3.4
GR6 makes it a data item); a group whose length is a RUNTIME value — `HasRuntimeLength`: an OCCURS DEPENDING table
(§2023:15.50.4 RV4b / §2023:15.14.4 RV2b), a dynamic-length elementary item or dynamic-capacity table (r7 / r6, the §2023:8.5.1.12.1
variable-length group) anywhere beneath it, in ANY combination — goes to the ONE `VariableLengthGroupSum`; an ANY
LENGTH or DYNAMIC LENGTH elementary item is its current length (r6 makes it a BYTE count, so a national
dynamic-length item reads the storage channel — `BoundIntrinsicCall.LengthInBytes`); an elementary BOOLEAN item is
its boolean positions (r1 — a USAGE BIT item OCCUPIES ceil(n/8) bytes, D19); and every FIXED item is
`ItemLength.Positions` — the ONE fixed-item fold, which §2023:13.10.4 GR6 `CONSTANT AS LENGTH OF` also reads — (r2 national positions for an elementary usage-national item; r3 "alphanumeric character
positions" for everything else — an alphanumeric group, a DISPLAY/COMP/PACKED leaf, an INDEX/POINTER/COMP-1/COMP-2
carrier — which under the 1-byte-per-position model IS `DataItem.ByteWidth`, the BYTE-LENGTH authority; the pinned
per-usage widths are on `ByteWidth`'s doc and CONFORMANCE.md). A type-name argument with an ODO subordinate takes
"the rules of the OCCURS clause for a receiving data item" (r4a → §2023:13.18.38.4 GR8b, the MAXIMUM — the width the
template already holds); a bit group / national group (GROUP-USAGE, §2023:13.18.29) is not yet modelled,
so every group is r3's alphanumeric group here. A FUNCTION-IDENTIFIER argument (`BoundComputedOperand.FunctionValue`) is the temporary its function returns, whatever tree the binder lowered the call to: a variable-length group's own `LENGTH` is the `BoundBinary` sum, and `LENGTH (FUNCTION LENGTH (VG))` measures it as GnuCOBOL's 4-byte binary run-time LENGTH item the value describes (`FunctionDeviceText.IsNumericFunctionResult`; 4 for every current length).

**A FUNCTION-IDENTIFIER argument is ONE arm for both folds, keyed on the function's §2023:15.2 type (`FunctionResultLength`).** §2023:8.4.3.2.1 — "A function-identifier references the unique data item that results from the
evaluation of a function" — makes every function result "a data item of any class or category" (§2023:15.50.3 AR1 / §2023:15.14.3
r1), so the arm is the item the TYPE describes, never a list of the three string types the LENGTH twin once matched
(and BYTE-LENGTH did not match at all, so every function argument was refused as "a numeric literal"): an alphanumeric,
national or boolean result keeps a RUNTIME length over its string image (BYTE-LENGTH: 1 byte per alphanumeric position,
2 per national position — D-N1 — and ceil(positions / 8) per boolean, §2023:15.14.4 RV4, the renderer's `ByteLength` arm over
`ByteLengthNational` / `ByteLengthBoolean`); an integer or numeric result is the §2023:15.4 temporary DISPLAY shows:
the renderer's first `Length` / `ByteLength` arm reads `FunctionValueField.Length` (LENGTH) or `.ByteLength` (BYTE-LENGTH) of the field `FunctionDeviceText.Field` builds
(`FunctionDeviceText.IsNumericFunctionResult` is the one predicate the binder and the renderer share), so the size follows
the function's `DeviceForm` row and its value exactly as the DISPLAY text does — the bytes of a copied argument (ABS, MAX, MIN, odd MEDIAN,
single MEAN), 8 and 7 for DATE-OF-INTEGER and DAY-OF-INTEGER, otherwise the 4-byte, 8-byte or DISPLAY item the value describes
(`DeviceNumber.ReturnedValueProfile`), 8 for a binary64; the call is evaluated at run time and the next function needs no edit
(DOC-A.1-92; the nominal S9(30) / S9(21)V9(9) `AlgebraicRanges.FunctionValuePic` now serves IN-ARITHMETIC-RANGE alone);
a statement that holds the value for later reads keeps it
in no item (`BoundHeldValue`); an index result is the index carrier, 8. A result the binder FOLDED to a literal (`FUNCTION
LENGTH(FUNCTION LENGTH(X))`) is not a literal the source wrote: `BoundNumLiteral.FunctionValue` /
`BoundNumericLiteral.FunctionValue` carry that origin from the ONE point every bound function result passes
(`BindIntrinsicCore`) to every syntax rule that asks "is this operand a literal". What the catch-all
refuses is named for what was WRITTEN — `WrittenForm`: a numeric literal, an arithmetic expression, or a boolean expression. The arm is keyed on
the BINDER'S statement that the source wrote the function-identifier (`BoundComputedOperand.FunctionValue`), never on the tree's shape: a
parenthesized function, `LENGTH((FUNCTION ABS(N)))`, binds to the same call, is "an arithmetic expression enclosed in parentheses" (§2023:8.8.1.1; a
boolean function, "a boolean expression enclosed in parentheses", §2023:8.8.2) and no data item, so it takes the catch-all. The counter registers (LINAGE-/LINE-/PAGE-COUNTER) are data items by the same rule and the same statement: `BoundComputedOperand.CounterRegisterValue`, set by `BindArgOperandCore` for a register written bare, is what `IsDataItem`, the LENGTH / BYTE-LENGTH folds and the ALGEBRAIC folds ask, so `(LINAGE-COUNTER)` is the arithmetic expression it is written as.

**`VariableLengthGroupSum` is one expression, in BYTES (positions for a bit or national GROUP), from ONE width walk corrected for what it cannot know:**
`ByteWidth` counts an ODO table at its MAXIMUM, a dynamic-capacity table as ONE occurrence and a dynamic-length leaf
as zero, so the builder subtracts the first two and adds the runtime term for each — the ODO table's current extent
as a `BoundOdoExtent` (data-name-1's value clamped to [integer-1, integer-2] with EC-BOUND-ODO outside, §2023:13.18.38.4
GR7 — the SAME `CobolTable.OdoExtent` the group's sending image slices with, so the two extents cannot disagree),
each dynamic-length leaf's current byte length, and each dynamic-capacity table's `Capacity × element bytes` read
through a `CapacityRegisterPlace` (the register is now minted for EVERY dynamic table and NAMED only under
`CAPACITY IN` — `DynamicResolvePass`). Every subordinate's place is DERIVED from the group's own access path
(a `MemberSegment` per level), so a subscripted or nested group sums correctly; a CELL-BACKED group (an EXTERNAL record, a
BASED or ADDRESS-OF-taken one, whose members have no member path) is walked by the group cursor every other group walker
takes (`ViewCursor.Over` / `Child` / `Indexed`), so a dynamic-capacity table's cell segment and a
dynamic-length member's slot are numbered by the one component-ordinal law (`WindowScope.OrdinalOf`). The one shape it will not sum is
NAMED, never miscounted: a runtime-length item INSIDE a table element (a per-occurrence loop; §2023:15.50.4 RV7c's "based
on their current capacity" defines only the fixed-element case; the group's current image states it when the
current-extent composer takes the group), a loud stage with the shape in the message. **A group that holds USAGE BIT
items takes the same walk:** `ByteWidth` is the §2023:8.5.1.6.3 layout extent, and the dynamic
leaves and dynamic-capacity tables it holds are whole-byte items on byte boundaries (`BitLayout.SharesByteWith`), so
the subtraction leaves the fixed part exactly; a dynamic-capacity table of bit elements counts capacity × the
ceil(n / 8) element length (CONFORMANCE.md DOC-A.1-61). An ODO table in such a group is counted in BIT positions —
`BitLayout.StartBitOf` + `StrideBits`, the unit `OdoModel.WrapGroup` counts the group's image in — and
`BoundOdoExtent.PositionsPerCharacter` rounds it up to whole characters (8; §2023:15.50.4 RV9 / §2023:15.14.4 RV4) or leaves it
as the answer (1; a bit GROUP's LENGTH is its boolean positions, r1). **An ALIGNED table's occurrences are a stride
apart (§2023:13.18.1.4 GR2) and the LAST one's padding is no part of the extent** (§2023:8.5.1.6.3 generates filler "as needed to
advance alignment to a required natural boundary for the next item"; a table that has no occurrence at all contributes
nothing, while the filler in front of it is an item of its own and stays): the extent at `c` occurrences is
`BitLayout.TableBits(table, c)` = `stride × (c − 1) + width`, the number the same table fixed at `c` occurrences has,
so `BoundOdoExtent.TrailingWidth` gives the padding back once an occurrence exists (`CobolTable.OdoExtentTrimmed`). The bit group's `AsBits` / `FromBits` and the image seed place the occurrences by the same stride
(`CobolBits.Strided`). A national GROUP's LENGTH is its national
positions (r2), built the same way. An ODO group inside a BASED entry
or a REDEFINES-class record is never wrapped as an `OdoGroupPlace` by the resolver, so its r4 extent (and its GR8
sending slice) is not applied. PHYSICAL (§2023:15.50.4 RV8 / §2023:15.14.4 RV7) is accepted on both functions
and transparent under Wise Owl COBOL's determination that a group is physically located where it is defined, whatever its
subordinate dynamic tables' arrays do (CONFORMANCE.md). Witnessed by `pb61_length_byte_length_rule_branches` (one probe per rule branch, values derived in
its header), `pb24_length_*`, `v59_length_agrees`, and the `pb61-*` negatives.

**§2023:8.4.3.2.3 SR6 is decided ONCE, from the function's DEFINITION, and BEFORE any argument binds** (`IntrinsicBinder.
DefinitionPermitsArguments` / `Sr6ArgumentListError`, row SR-8.4.3.2.3-6): "if a function's definition permits
arguments and a left parenthesis immediately follows … the left parenthesis is always treated as the left
parenthesis of that function's arguments" — so `NAME (start:length)` on an argument-permitting intrinsic OR a
REPOSITORY user function with USING formals (SR6 names function-prototype-name-1 too; §2023:12.3.8.4 GR12 gives the user
function precedence) is an ARGUMENT LIST holding a non-argument (SR8), reported COBOL1543 on every route: the
FUNCTION-keyword form (`FUNCTION UPPER-CASE (1:4)` — the FNARG_LPAREN belongs to the refModPart, so the argument list
is EMPTY and binding first reported the §2023:15.3 arity error), the reserved-name keyword-omitted form (RANDOM/SIGN/SUM),
and `KeywordOmittedFunction` (`UPPER-CASE (1:4)` under FUNCTION ALL INTRINSIC — it fell through the MinArgs guard to
the data path and died "not defined"). `ResultRefMod` carries no SR6 arm — a ref-mod that reaches it
FOLLOWS an argument list or sits on a zero-argument function (`CURRENT-DATE (1:8)`, the standard's own D.14.3.6
shape), and it applies §2023:8.4.3.3.3 SR2 (class) only. `FunctionRefModSr6SweepTests` sweeps the CATALOG: every
argument-permitting row in both forms draws 1543 (never 1504/1639), every zero-argument row does not.

**The other side of SR6: a function whose definition permits no arguments does not take the parenthesis.** The lexer types the
parenthesis before the definition is known, so `IntrinsicBinder.ReadListsByDefinition` runs over each sentence before it binds: where a
parenthesis without a colon follows such a function (the catalogue's signature at the edition, or a prototype without formals), `ListReading`
parses the nearest list around the function again with the parenthesis as the start of the next item, and puts the new list in the tree.
`FUNCTION MAX (FUNCTION PI (A) B)` has three arguments. Where no list can take it (`COMPUTE N = FUNCTION PI (A)`), the function's
binding refuses it with SR6 (`FunctionParenthesisTests`).

### The class of a function's RESULT is asked of ONE classifier — `OperandClass.OperandCategory`.

§2023:15.2 gives every function a type (alphanumeric / boolean / integer / national / numeric), and a function-identifier
references a temporary data item of that class and category (§2023:8.4.3.2.4 GR1) — so a `BoundComputedOperand` wrapping
a `BoundIntrinsicCall` carries the call's `ResultCategory`, and `OperandClass.OperandCategory` is TOTAL over
the operand kinds (literals, fields, ref-mod views per §2023:8.4.3.3.4 GR6, groups, ALL literals, boolean expressions,
computed operands). **Every checkpoint that needs an operand's class asks it; none re-derives** — four sites that each kept a local class switch would each miss the computed boolean operand: the relation
checkpoint (`RelationConditionRules.CheckRelationalOperands` — `IF FUNCTION BOOLEAN-OF-INTEGER(544, 6) = B"100000"`
was rejected as a class mix while the illegal alphanumeric mirror was accepted), the boolean-expression operand
(`BooleanExpressionBinder.BindBoolOperandValue` — §2023:8.8.2's "an identifier referencing a boolean data item" now binds a
`BoundBoolCall`, rendered through the string channel), the LENGTH fold and `IsStringOperand` (a boolean function's
'0'/'1' image is a string operand), the condition renderer's `StringCategoryOf` (two boolean function
results compared each other take §2023:8.8.4.2.8's right-zero-extension), and §2023:8.8.1.1's arithmetic screen, which now
fires at BIND for a string-class function operand (`ArithmeticExpressionBinder.BindIdentifierOperand` — it compiled clean and
threw at run time; `--permissive` decodes the digits exactly as for a data item, the DA6 gate). That entry is the ONE
path for both non-data-name identifier formats of §2023:8.4.3.1.2 — the function-identifier (Format 1) and
its Format-4 twin, the inline method invocation — from BOTH the expression spine (`BindPrimary`) and the operand-wrapper walk (`BindOperandExprCore`), so every arithmetic
verb's written operand — not only COMPUTE's — is screened; its screening half
(`ScreenIdentifierOperand`) also serves the keyword-omitted spelling (§2023:8.4.3.2.3 SR2), which parses as a data
reference and reaches it from `RefExpr`. A SOLE function or invocation stays a
legal relation / EVALUATE comparand through the comparand binders' short-circuits. Witnessed by
`pb68_boolean_function_operand_contexts`, the `pb68-*` negatives, `pb1142-multiply-alphanumeric-function` and
`ArithmeticIdentifierOperandTests`.

### The ALL subscript in an argument (§2023:15.3): ONE enumerating operand, three ranges, admissible only where the format repeats an argument.

§2023:15.3: "When the definition of a function permits an argument to be repeated a variable number of times, a table
may be referenced by … subscripting where one or more of the subscripts is the word ALL … the effect is as if
each table element associated with that subscript position were specified", left to right, the rightmost ALL
varying fastest — and the range of an ALL is a fixed OCCURS count, "the object of the OCCURS DEPENDING ON clause",
or "from 1 to the current capacity of the table" for a dynamic-capacity table. Two of the three ranges are RUNTIME
values, so the former bind-time expansion (N `BoundFieldOperand`s by the OCCURS count; an ODO table staged loud, a
dynamic table not even a level) was the wrong model. **`IntrinsicArgumentBinder.TryBindAllArgument` binds the argument as
one `BoundFieldOperand` whose place is a `TableAllPlace(Element, Indices, Counts)`** — a `PlaceDecorator` over
the ELEMENT place (its ALL subscripts the elements `__allN[k]` of the index vector `Indices`, a `LocalVector` over a
`TableAllIndices` `StatementLocal` that the Roslyn backend spells `__allN`; its fixed
subscripts their own typed positions) carrying one
`AllCount` per ALL level (`Fixed(occurs)` / `Odo(depending, min, max)` / `Capacity(register)` — a nested dynamic
table's register path carries the outer index variables, so each outer occurrence's own capacity is read). Being a
decorator, every static classifier (class, category, usage, width, the §2023:15.3 screen, MAX/MIN's type resolution)
sees the element as it would a single subscripted reference; only the intrinsic ARGUMENT-LIST renderers expand it
— `FunctionArgumentLists.ArgArray` turns any list holding an ALL into ONE `T[]` expression (runs of written operands as
array literals, each ALL a `IntrinsicArguments.AllArgs<T>(counts, __allN => element)` enumeration, joined by
`IntrinsicArguments.ArgConcat`), which every `params ReadOnlySpan<T>` body takes by the array's implicit conversion; `AlignedArgs`/`RawArgPairs`/`DecArgList`/
`StrArgList` and `RenderFloat`'s list ride it, PRESENT-VALUE's leading rate goes through `LeadThenTail` (a leading
argument with its OWN intake — PRESENT-VALUE's screened discount base — is rendered, when that argument is itself an
ALL, by `AllArgs`'s optional `lead` lambda for the FIRST element the walk enumerates, which is argument-1 by §2023:15.3
rule 14's left-to-right order and which only the walk can name, since an inner ALL level may range over nothing
for the first outer occurrence; the screen reads the enumerated list, never the binary64 `[0]`), and MEAN's
divisor becomes the enumerated list's `.Length` under a `IntrinsicArguments.With` binding when a range is a runtime value.

**No argument list is a heap array.** Every variadic runtime body takes `params ReadOnlySpan<T>` (the selection
bodies `MaxAt`/`MinAt`/`OrdMaxAt`/`OrdMinAt` their parallel values and scales as two `ReadOnlySpan`s), and the selection
orders (`ValueOrder`, `ScaledOrder`, `DecOrder`, `StringOrder`, `ExactOrder`, `WideOrder`) are `ref struct`s over the span. A written
list renders as the expanded argument list or a collection expression (`MaxAt(0, true, [WS_A, WS_B], [0, 0])`), which Roslyn
lowers to a stack inline array, and a constant scale list to static data; only a list holding a table(ALL) is a run-time
array (the enumeration), and `LeadThenTail` passes its tail as `xs.AsSpan(1)`, never a copied `xs[1..]`. MEDIAN sorts one copy
of the span.
A single-value read of a `TableAllPlace` (`PlaceTree.Read`) is an internal error by construction. **The
capacity register is minted for every dynamic table** (named only under `CAPACITY IN`) so an unnamed table's
range is readable (LENGTH r7c needs it). **Admissibility is decided FIRST, from the
DEFINITION:** `IntrinsicSig.RepeatsAnArgument` (`MaxArgs` unbounded — exactly the functions whose §15.x.2 general format
repeats an argument with an ellipsis; CONVERT/FIND-STRING are Variadic through phrase
words and repeat nothing) — on any other function the ALL is COBOL1645 at any cardinality (`MOD(E(ALL) B)`
bound over a one-occurrence table before), and the arity gate counts the arguments as WRITTEN, an ALL as its
elements when its ranges are fixed; a list with a run-time range has no count to refuse, so the function's minimum is asked
of the enumerated list at run time: CONCAT, PRESENT-VALUE and SUBSTITUTE pass the number of arguments after argument-1 to
`IntrinsicArguments.RequireArguments` (docs/conformance/3/D-ALL-SUBSCRIPT-ARGUMENTS.md). "The evaluation of an ALL
subscript shall result in at least one argument, otherwise the result … is undefined" — Wise Owl COBOL defines the
undefined case as EC-ARGUMENT-FUNCTION (set when checking is on) and terminates the reference with that name
either way (`IntrinsicArguments.AllArgs`), never handing an empty list to a body. ⛔ **AND EVERY VARIADIC NUMERIC BODY
ASSERTS THAT INVARIANT AT ITS OWN ENTRY, through the one `IntrinsicArguments.RequireArguments`,
delegating bodies included.** Depending on `AllArgs` alone is what let the three carriers DISAGREE about the
case — `StatisticalFunctions.Variance` answered a silent `0` where the standard defines no value, `VarianceDec` had
no guard and indexed `xs[0]`, and the Int128 exact carrier's `MaxScaled`/`OrdMax`/`MedianScaled` did the same —
for the same ten statistical functions, three times over, while the arity gate that was cited as making it
unreachable does NOT hold it (`TableAllPlace.StaticCount` is null for an ODO or DYNAMIC ALL level, so
`FUNCTION VARIANCE(TBL(ALL))` passes arity whatever the run-time count is). The rule is
UNIFORM with no exemption list — a forwarding exemption is a list, and the assertion is one integer compare.
Of the variadic STRING lists, CONCAT and SUBSTITUTE ask it of the arguments after argument-1; §2023:15.96 TRIM's argument-2
is optional, and the string extremes reach the invariant through their
one selection helper `ExtremeIndex`. TRIM's repeated argument-2 binds through
its own per-function binder (not `BindIntrinsicArgs`), so an ALL there is today the ordinary subscript path's
verdict — recorded, not hidden. **TRIM's argument-2 also carries a SCHEMA TAIL:** §2023:15.96.2
repeats argument-2 and §2023:15.96.3 AR2 is one sentence about "argument-2", so the `Verified` row declares
`tail: 's'` with the same `ExactWidth(1)` the declared position has, and the cross-argument agreement reaches
the repeats through `ArgSchema.MatchedPositions`' tail arm. Where the width is a run-time fact (an ANY LENGTH
or DYNAMIC LENGTH item, a computed-length ref-mod) the predicate fails open by design and r2 becomes a VALUE
constraint answered at the body under §2023:15.3 AR14 — which is also where r3's *syntactic* antecedent ("when no
argument-2 is specified") is decided, on the emptiness of the emitted `chars` array and on nothing else.
**SUBSTITUTE takes the ALL in every position,** argument-1's included (§2023:15.3 asks whether the function repeats an
argument, not which argument the table stands at): an
enumeration makes the pairing a RUN-TIME fact, so `BindSubstitute` switches to the FLAT form —
`Args` = [part₀, part₁, …] where a part is a written operand or a `TableAllPlace` and the first element of all is
argument-1, `SubstituteModes`
one flag PER PART (the keywords that preceded it, which attach to the pair the part's FIRST element opens — the
keywords precede argument-2), `SubstituteFlat = true` — and `TextFunctionRenderer.RenderSubstitute` emits
`TextFunctions.SubstituteFlat(string[][] parts, int[] partFlags)`, each part its singleton or its
`AllArgs` enumeration. The runtime takes argument-1, pairs the other elements in order, takes each pair's mode from its argument-2
element, and decides the §2023:15.87.2 shapes only a count can decide (an odd element count, a keyword on an
argument-3 element, FIRST with LAST) as EC-ARGUMENT-FUNCTION with the zero-length default, then runs the ONE
`Substitute` kernel. Written-only calls keep the bind-time pairing byte-for-byte (`SubstituteModes` per pair).
TRIM's keyword follows argument-1, so after a table(ALL) in that place it is right only when one element is in the range:
a fixed table of several is refused (COBOL1504), and `TextFunctions.TrimEnumerated` asks it of a run-time range.
The staged `substitute-all-subscript-argument` descriptor is retired. Golden `pb81_substitute_table_all`. ### Under a STANDARD arithmetic mode, EVERY CROSS-ALIGNING ARM evaluates on the SDIDI — and that set is DERIVED.

§2023:15.4.1 r1 leaves no latitude under STANDARD-DECIMAL / STANDARD-BINARY ("the returned value shall equal the value of the equivalent arithmetic expression") and §2023:8.8.1.5.2 GR1 converts **each operand** to the SDIDI individually, so a standard mode never forms a common scale at all. The NATIVE arms align first, on the Int128 carrier, and **alignment multiplies**: a 31-digit integer beside a scale-18 operand needs 49 digits, so `NumericRenderer.Align`'s per-argument escape raises EC-SIZE-OVERFLOW where the SDIDI holds the answer exactly (`MEAN(10³⁰, 2.0)` = 500000000000000000000000000001; `REM(10³¹−2, 1.5)` = 0.5). **"Does this arm cross-align?" is therefore the exact test for "must it be on the Dec lane under a standard mode"** — the routing is a property of the switch, not a taste.

⛔ It was nevertheless built one arm at a time, and the one mechanism is swept across every arm (SUM/RANGE/MEDIAN/MIDRANGE, and **MOD and REM** on the Int128 lane under the same clause). It is a function of the function's `ValueShape` (`NumericProfile`), whose switches name every shape: `ValueShapes.StandardValueIsTheSdidiBodys` holds the shapes that cross-align (MOD · REM · SUM · RANGE · MEDIAN · MIDRANGE — the structural half; in `compiler.bound`, because the bind-time lane prediction `FunctionValueLane` reads it too) and `ValueShape.Other` (SQRT · FACTORIAL · the four inexact-EAE financial/statistical functions · COMBINED-DATETIME, whose expression divides — each for its own cited reason; the NUMVAL family is `ValueShape.Parse`; in `compiler.bound` too, a function classification a second backend asks rather than copies). The native arms that call `AlignedArgs` or `NumericRenderer.Align(x, s)` are exactly the runtime bodies the catalog rows of the set's functions name. MAX/MIN/ORD-MAX/ORD-MIN stay OUT by the complementary test: `RawArgPairs` rescales each argument to its OWN scale, so they compare at no common scale. MAX and MIN still return the selected value at the largest of the scales, so the question "can the value leave the carrier there" is asked of them with the cross-aligning functions (the column `CarrierColumns.WholeAligned`), and a list that can (a 31-digit integer beside 8 fraction digits) selects among the exact values (`MaxExact`, `MinExact`). **MEAN is not in the set**: its equivalent expression ends in an inexact division, and the native arm chose that quotient's digits from the RECEIVER (cut at max(receiver scale, sum scale + 1, 6) places, then rounded by the receiver's phrase), so one reference held two values. Its value is the SDIDI quotient (`MeanDec`, §2023:15.60.4 RV1) in EVERY mode and for every receiver, rounded once by the receiving statement; `ValueShape.Mean` is its shape, asked by `FunctionCarrierLaw` (for a list with no binary64 operand), and MEAN declares no Int128 column, so no receiver read can return there. A binary64 operand keeps the float lane, whose one value IS the double. Witnessed by `pb3860_mean_one_value`.

Witnessed by `pb62_all_subscript_runtime_ranges` (every range and shape, values derived in its header),
`pb62_standard_decimal_summing_family`, `pb252_mod_rem_standard_decimal` (REM's exact 0.5 across the 49-digit alignment, plus the §2023:15.64.4 NOTE sign table on the SDIDI carrier), and the `pb62-all-subscript-*` negatives.

### A SELECTION function delivers the selected argument's CONTENT from its own carrier (RV-15.59.4-1 D2).

MAX / MIN / ORD-MAX / ORD-MIN — and MEDIAN over an odd count (§2023:15.61.4 RV1's equivalent expression is
`(argument-a)`, the middle argument itself) — select an argument: §2023:15.59.4 RV1 / §2023:15.63.4 RV1 make MAX / MIN return "the content of the argument-1";
§2023:15.71.4 RV1 / §2023:15.72.4 RV1 make ORD-MAX / ORD-MIN return the "ordinal number that corresponds to the position of the argument-1";
§2023:15.61.1 makes MEDIAN return "the content of the argument whose value is the middle value"; each compares "according to
the rules for simple conditions" (§2023:15.59.4 RV1, §2023:15.63.4 RV1, §2023:15.71.4 RV2, §2023:15.72.4 RV2, §2023:15.61.4 RV3); no equivalent
ARITHMETIC expression is involved,
so §2023:15.4.1's native latitude over the representation of the returned value never reaches the VALUE. A MIXED
argument list — a float beside a fixed-point item, conforming under §2023:8.5.2.1 Table 2 (both class numeric) — would
route the WHOLE call through binary64 (`AnyRealArgument` → `RenderFloat` → `MaxReal(params ReadOnlySpan<double>)` →
a store at a working scale): `MAX(F1 N1)` with N1 = 999999999999999999 returned **13** (1e18 at scale 9 → the
modular store), `MAX(D9 F1)` corrupted the last digit of a 9(9)V9(9), `MEDIAN(F1 N1 N2)` returned 0. **The rule
now:** a mixed selection list evaluates on the SDIDI carrier under NATIVE arithmetic too (`RenderNum` routes it to
the `RenderDec` bodies `MaxDec` / `MinDec` / `OrdMaxDec` / `OrdMinDec` / `MedianDec`) — a 38-digit fixed argument
is carried exactly, a float through the §2023:8.8.1.5.1 conversion, the compare is exact, and the result lands ONCE at
the receiver. An ALL-float list of ONE kind of binary64 keeps the float lane (each argument's content IS its double); a list holding
items of several `FloatKind`s (`MAX (L B)` of a FLOAT-LONG and a FLOAT-BINARY-64 item), or a float ITEM beside an engine APPROXIMATION
(`MAX (ZF FUNCTION EXP10 (-6))`), rides the exact lane too (`IntrinsicCarrierRules.SelectionNeedsExactLane`): which argument is selected is a run-time fact, and the item lands by its
`FloatKind` (`CobolExact.FromBinary64`: a whole number exactly, any other value of a FLOAT-LONG or FLOAT-SHORT item by its shortest decimal, a FLOAT-BINARY item exactly) where the approximation lands by its shortest decimal (`CobolExact.FromApproximation`, which
remembers its binary64 so a float receiver lands that double); an all-fixed list
keeps the exact Int128 selection (`MaxAt` / `MinAt`, D1). The arithmetic statistical family (SUM / MEAN /
RANGE / MIDRANGE — genuine equivalent arithmetic expressions) keeps the D16 native float lane a float operand
selects. Golden `pb65_selection_mixed_carriers`.

### A numeric function's returned value is a temporary item, and DISPLAY shows it by that item's description (DOC-A.1-92).

§2023:15.4 puts a function's returned value in "a temporary elementary data item"; DISPLAY shows a numeric data item by its
description (DOC-A.1-56, `DeviceNumber.DisplayDecimal`); §2023:15.4.1 leaves the description to the implementor under native
arithmetic and §2023:14.9.11.4 GR1 leaves the device conversion to the implementor, so CLAUDE.md rule 1's precedence adopts
GnuCOBOL 3.2.0's. **One catalog column** (`IntrinsicSig.DeviceForm`, `FunctionDeviceForm`) says which of GnuCOBOL's shapes a
function's temporary has, and its DEFAULT is the shape of every function nobody has special-cased, so a function added tomorrow
needs no edit: `Value` (the description `cob_alloc_field` derives from the value alone — `DeviceNumber.ReturnedValueProfile`),
`Argument` (ABS, MAX, MIN, MEDIAN, MEAN of one argument: a COPY of the argument whose content is returned), `FixedDigits`
(DATE-OF-INTEGER's eight and DAY-OF-INTEGER's seven digits) and `Literal` (LENGTH / BYTE-LENGTH, the two calls GnuCOBOL folds
too). The rows that say otherwise agree with the renderer's cases, the binder's fold and DOC-A.1-92.

**One reader**: `OperandCharacters.DeviceImage` — the entry the `--numeric-display` option is read through, and DISPLAY's alone —
asks `FunctionDeviceText.Node`. MOVE, STRING, INSPECT and the comparisons ask `OperandCharacters.AsString` and keep DOC-A.1-92's literal
form (a numeric item has two channels the same way: §2023:14.9.25.4 GR6 fixes what a MOVE sends). `FunctionDeviceText` builds, for a
selecting function, ONE `FunctionValueField` per argument — the value and its description, each argument read once, a nested
function handing its caller the temporary it made (`ABS(INTEGER(X))` copies INTEGER's SIGNED item) — and the runtime picks
(`FunctionValueField.Max` / `Min` / `Median`, the leftmost of equal values winning as in §2023:15.59.4 RV2 / §2023:15.63.4 RV2). Every other
function's text is `DeviceNumber.DeviceFunctionText` of its value: a scaled integer and an SDIDI reach the same rule. A binary64
result keeps the shortest round-trip image (`CobolFloat.Display`), as a floating-point item does. The value path
reads the call at `ReceiverContext.None`, so the text never depends on a receiver.

**A HELD argument is described as the unheld one is.** §2023:8.4.3.2.4 GR2 orders the arguments' evaluation and nothing else, so
`OperandOrder.Window.Settle` holds each earlier argument of an intrinsic call that a later argument's user-defined activation could
change, and the held call must answer, for DISPLAY, `LENGTH` and `BYTE-LENGTH`, what the unheld one answers. (1) An argument that is an
arithmetic expression or a `Value`-form function is held as its value (`BoundHeldValue`), which `FunctionDeviceText.HeldField` describes by the value, as
the argument it replaced is described (`LENGTH (MAX (A * B, UDF (A)))` is `LENGTH (MAX (A * B, 3))`);
(2) a nested function whose returned value copies an argument's item (`FunctionDeviceForm.Argument`: ABS, MAX, MIN, MEDIAN, MEAN)
cannot be held as a value, because the copy's description is chosen at run time by which argument it
copies, so `OperandOrder.Hold` holds the nested call's own arguments (recursively) at the nested argument's place and the call is read
over them (`ReadsArgumentDescriptions` names every `FunctionDeviceForm`, so a new form must say which kind it is). DATE-OF-INTEGER and
DAY-OF-INTEGER (`FixedDigits`) are described by digits no argument decides, so they ARE held as a value, at their place (a fatal
EC-ARGUMENT-FUNCTION of an earlier argument is raised before a later activation, GR2), and the text takes the digits from
the call the value was computed from (`BoundHeldValue.Source`). A user-defined function's argument
is read for its value alone and is still held as a value. A nested call that names a table(ALL) argument is held like any other
(next paragraph): `HeldFunctionArgumentDescriptionTests` checks the agreement over 28 argument shapes (six of them table(ALL)) and the
conformance golden `pb4124_held_function_argument_keeps_description` over six measurements and GR2's own order.

**A table(ALL) argument is an argument of the list, and has a held form.** §2023:15.3 AR14 makes `T (ALL)` "as if each table element
associated with that subscript position were specified", each evaluated at its place in the list (§2023:8.4.3.2.4 GR2). The operand is not
enumerated where the call renders but is a recorded operand of the `OperandOrder` window, so `MAX (T (ALL), UDF (X))` read T AFTER the
activation and a nested call naming the ALL could not be held (`LENGTH (MAX (MAX (T (ALL), 1), UDF (X)))` answered 4 where the unheld form
answered 8). `IntrinsicArgumentBinder.TryBindAllArgument` now records the operand it builds, and when a later argument registered pre-ops
`OperandOrder.StoreAt` holds it with `SendingValueTemp.MaterializeTableAll`: a PRE-op `BoundHoldTableAll` copies the elements the
enumeration yields, in §2023:15.3's order and by the ordinary identity MOVE, into a compiler-temporary TABLE of the element's own description
(`CompilerTemps.CreateTable`), and the call's operand becomes a `TableAllPlace` over that table. Everything downstream is therefore
what it was for the source table: the lane an element is read in (`AllArgs<CobolDec>`, `<double>`, `<string>`, the Int128 alignment), the
description `FunctionDeviceText.Field` gives a selecting function's result, and the `OperandOrder.Hold` recursion into a nested selecting
call. The held table is ONE flat level in enumeration order whatever the number of ALL levels: a fixed table when every range is fixed
(`TableAllPlace.StaticCount` elements); a fixed table at the product of the levels' maxima, with the counted number of elements in a numeric
temporary the held enumeration ranges over (`AllCount.Odo`, minimum 0), when a level is OCCURS DEPENDING (it never allocates more than the
table it copies); a dynamic-capacity table whose capacity the copy sets to the counted number (`TableHoldEmitter`: the walk runs twice) when a
level is a dynamic-capacity table, which has no allocated maximum (or the product of the maxima passes one fixed table). A held ALL that found
no occurrence raises the same fatal EC-ARGUMENT-FUNCTION as the enumeration does (`IntrinsicArguments.RequireOccurrences`, the one raise `AllArgs` also
calls), at its own place in the list and so before a later activation. An element `SendingValueTemp.Model` cannot describe (a variable-length
group, the one shape the MOVE intermediate also leaves un-held) is not held. The
conformance goldens `pb4162_table_all_argument_held_for_order` and `pb4162_table_all_dynamic_capacity_held_for_order` check the order over
fixed, two-level, partly subscripted, OCCURS DEPENDING, text, nested and nested-dynamic-capacity tables.

**The same temporary is what LENGTH and BYTE-LENGTH measure.** `FunctionValueField.Length` (positions, §2023:15.50.4) and
`FunctionValueField.ByteLength` (bytes, §2023:15.14.4 RV1) are the size of the item the field describes: `OfItem` and `OfFloatItem` take the argument
item's own length from the compiler (`ItemLength.Positions` and `DataItem.ByteWidth`, the one reading `LENGTH(field)` and `BYTE-LENGTH(field)`
use; a packed argument's bytes, a binary one's, a SIGN SEPARATE one's extra position, and for a USAGE NATIONAL argument positions that are half
the bytes), never re-derived from the `NumProfile`, which does not say a national position is two bytes. `OfLiteral` the literal's digits plus a sign position when one was written, `OfDigits` the fixed 8 or 7, `OfValue` the 4-byte or 8-byte
binary item or the DISPLAY digits `DeviceNumber.ReturnedValueProfile` derives (its `storageBytes` out value, because the profile's `Digits` is the
position count DISPLAY pads to, 9 or 20), `OfFloat` 8. The binder sends the argument of a numeric or integer function to the runtime
(`LengthBinder.FunctionResultLength`) and the renderer's first arm reads the field (`FunctionDeviceText.Field`: `Length` for LENGTH, `ByteLength` for BYTE-LENGTH), before any float-lane
routing: a LENGTH of `SQRT(...)` is the 8 bytes of a binary64, never the lane's concern. GnuCOBOL's 38- to 96-digit temporary for a binary64
and its GMP digit estimate are not copied (DOC-A.1-92). `LENGTH(FUNCTION LENGTH(X))` is the folded literal's own field, 1 byte for 5.

Two things GnuCOBOL does are not copied because each shows a figure the value does not have: its 9-position 4-byte temporary cuts
a 10-digit value's high-order digit, and its DISPLAY temporary takes its digit count from a GMP size estimate that can exceed
the true count by one (a leading zero). The positions are `max(container positions, the value's digits)`.
Goldens `pb3514_function_result_device_form*` and `wiseowl/14.9.11-DISPLAY/pb3514_function_result_digits_form`.

### The binary64 lane is entered on the ARGUMENT RUN, not on one argument.

`RenderFloat`'s body converts **every** argument through one binary64 conversion, so the lane is only enterable
when every argument HAS a binary64 value. §2023:15.3 says which positions do: type 6 ("An arithmetic expression that
will always result in an integer value or an integer data item shall be specified") and type 10 ("Numeric. An
arithmetic expression or a numeric data item shall be specified"). Types 1/2/9, 3, 5, 11 and 13 name character,
bit and reference operands and have none. The dispatch nevertheless asked only `AnyRealArgument` — "is ANY
argument floating" — and for the one catalogued function that mixes the two, that moved the whole call:
`FIND-STRING` takes two string operands (§2023:15.37.3 AR1/r2) and an integer argument-3 (r3), so
`FIND-STRING(H ND START AFTER <COMP-2>)` converted `H` and `ND` to `double`, dropped LAST/ANYCASE, and named a
`FindStringReal` body that does not exist — **Roslyn CS0117 on the generated C#**, an internal failure escaping at
the wrong stage. It should not exist: §2023:15.37.4's returned value is a character POSITION with no equivalent
arithmetic expression, so §2023:15.4.1's "implementor-defined approximation of the value of that expression" — the
whole licence the lane rests on — is not granted for it.

**The rule:** a call takes the lane only when the function's `NumericProfile` declares a binary64 body
(`CarrierColumns.Binary64`), and only a function whose every argument position is numeric (§2023:15.3 types 6 and 10) declares one
(`IntrinsicFloatLaneArgumentRunDriftTests` holds the column to the argument schemas). LENGTH and BYTE-LENGTH, which measure an argument of any
class, have none, so `LENGTH(SQRT(F))` is an integer. ⛔ It is a question about the function and
deliberately not about the operand's class: under `--permissive` the DA6 leniency admits an alphanumeric operand
at a numeric position and digit-decodes it, so `REM(<PIC X item> <COMP-2>)` (type 10 at both positions; MOD is not the example, its positions are type 6) must keep the lane, and reading the
operand would have reopened PB2's CS1503. The lane's TRIGGER is a binary64 operand at a type-10 position only: a
§2023:15.3 type-6 operand is taken as its INTEGER before any lane is chosen (`FunctionNumericArguments.RawArg`,
docs/CONFORMANCE.md DOC-A.1-124's truncation, on every lane), so an integer-only function such as FACTORIAL, whose
value no binary64 can carry, needs no by-name exemption: it never reaches the lane. Were the arms to decide this each for themselves, three would decide wrong under `--permissive`: MOD's scaled arm aligned a
fraction (MOD(7.5, 3) = 1.5 where the integer 7 gives 1), a float argument-1 moved COMBINED-DATETIME to binary64,
and ANNUITY's binary64 body took 3.5 periods.

The defect was reachable only under `--permissive` (the §2023:15.3 type-6 screen rejects a floating-point item at
an integer position under strict, COBOL1627), and the sweep measured **ten** functions crashing that way, not
one: FIND-STRING, ORD, INTEGER-OF-BOOLEAN, NUMVAL-F, TEST-NUMVAL, TEST-NUMVAL-C, TEST-NUMVAL-F,
INTEGER-OF-FORMATTED-DATE, SECONDS-FROM-FORMATTED-TIME and TEST-FORMATTED-DATETIME. Witnessed by
`FloatIntegerArgumentPermissiveTests.Pb635FindString_UnderPermissive_KeepsItsOwnLaneAndItsPhrases` (the
four LAST × ANYCASE combinations over one float argument-3, plus the fixed-point control), and by the negative
`pb635-find-string-float-skip`.

### An exact-intake float body takes an exact argument UNNARROWED, through the one domain screen.

§2023:15.4.1 licenses the RETURNED value of the binary64 family as an implementor-defined approximation; it does not
license answering for a different ARGUMENT. The argument is the exact value a scaled item or an SDIDI holds, and a
body that narrows it to binary64 first is wrong wherever the function AMPLIFIES the narrowing error: past binary64's
RANGE (an SDIDI — a floating-point literal, a product past the Int128 window, a float-decimal item — reaches
10^±6144, §2023:8.8.1.5.2), and wherever the body is ILL-CONDITIONED, its condition number |x·f′(x)/f(x)| unbounded on the
domain. Measured before the fix: `FUNCTION LOG10(1.0E-200 * 1.0E-200)` answered log10(+0.0) = −∞ → 0 where §2023:15.56.4
r1 requires −400; SIN(10^400) computed sin(+∞) = NaN and RAISED EC-ARGUMENT-FUNCTION on an argument §2023:15.82.3
restricts only to class numeric; SIN(3.14159265358979323) answered 1.22·10^−16 (the sine of π's binary64) where the
value is 8.46·10^−18; TAN(1.570796326794896619231321691639) answered 1.6·10^16 for 1.33·10^30; LOG(1 + 10^−26)
answered 0; ACOS(1 − 10^−26) answered 0 for 1.414·10^−13; EXP(700.1234567890123456789) was 150 ulps off.

The binary64 body of a function's recipe states how its arguments enter it (`Binary64Intake`): `Sqrt`, `Sin`, `Cos`, `Tan`, `Log`, `Log10`, `Acos`,
`Asin`, `Exp`, `Exp10` take every exact operand exactly (`WideLead` — a scaled operand is lifted by `CobolDec.From`, and the exact wide intermediate is
taken as it is, below), and `Annuity` its rate and its count (`ExactThenDec`). Two reasons make a binary64 of the argument the wrong substitute: the
body is ill-conditioned somewhere, or the function's value is a decimal number that the substitute's is not. The second is the rule of
docs/conformance DOC-A.1-92b for `Sqrt`, `Annuity`, `Exp10` of an integer and the native `**`: the binary64 nearest the value, because a truncating
store of the binary64 below 1.1 shows 1.0. `Sqrt` corrects the root of the binary64 by one Newton step on the argument's own value
(`NumericFunctions.RootNear`), and `CobolPower.Binary64` of two exact operands asks whether the base is the power of a decimal number the exponent's
denominator names (`CobolBig.TryRoot`). For such an operand `FloatBody`'s default arm (`LeadArg` → `ExactArg`) passes the `CobolDec`
itself to the runtime's `CobolDec` overload, which forms ON THE EXACT CARRIER the quantity the function is well
conditioned in and narrows only that:

- **SIN / COS / TAN** — the quadrant q and residue r of |x| = q·π/2 + r, r ∈ [−π/4, π/4]
  (`QuarterTurnReduction.ReduceQuarterTurns`, a decimal Payne–Hanek reduction on the Int128 fixed point: |x|/2π ≡ Sig·g
  (mod 1) with g = frac(10^Exp/2π), read as three base-10^18 limbs per significand limb (nine for an SDIDI, fifteen for an
  exact wide argument) — 162 or 270 places — of the constant digit string
  `InverseTwoPiDigits`, 6320 places of 1/(2π), enough for the SDIDI's top place 10^6144 plus the reduction;
  no arbitrary-precision type, DESIGN §1.2 invariant 2). The
  reduction's error is under 2·10^−124 turns, some 80 digits below the smallest residue a 34-digit decimal is
  expected to reach, and r reaches the body as a double-double, so sin / cos / ±tan / −cot of it carries binary64's
  relative precision. |x| ≤ π/4 is the double body unchanged.
- **LOG / LOG10** — ln(1 + u) of the exact u = x − 1 within ½ of 1 (Kahan's log1p formulation); ln Sig + Exp·ln 10
  off the normal binary64 range.
- **ACOS / ASIN** — 2·asin(√((1 − |x|)/2)) over the exact 1 − |x| past |x| = ½ (π minus it, or π/2 minus it, with the
  constants as double-doubles).
- **EXP / EXP10** — e^i · e^f over the integer part i and the exact fraction f = x − i, for 1 ≤ |x| ≤ 1000 (400 for
  EXP10; beyond, the result is outside binary64 whatever the digits — the size error condition, below).
- **SQRT** — the root of the binary64 corrected by what the exact argument has beyond its square (`RootNear`); the root on the exact
  carrier (`CobolDec.Sqrt`) off the normal binary64 range.

⛔ **One argument value has one result, whatever carries it** (`NumericArguments.IsBinary64`, `OfExact`). The exact-intake body and the
binary64 body can differ in the last bit, so an exact argument that IS a binary64 (`IsBinary64`: 17.25 in a PICTURE item or written
as a literal) takes the binary64 body, on the SDIDI and the wide form alike: narrowing it loses nothing. An argument whose form only
the run time knows (`ExactCarrier`, the value MAX, MIN or MEDIAN selects among fixed-point and floating-point arguments) reaches the body
as the `CobolExact` it is, and `OfExact` (for SQRT, whose bodies agree, its own overload) gives it the body its value has on its own carrier: a FLOAT-LONG item's content the
binary64 body (the 34-digit image of 1.0E300 is another angle to SIN), a 39-to-77-digit value the `…Wide` body, and a longer one that is a binary64 the binary64 body. Its domain screen is
`DomainExactAdmitted`, the same predicate. The rule holds under `ARITHMETIC IS STANDARD-DECIMAL` and `STANDARD-BINARY` as well, where the
standard states it (§2023:15.4.1: "the returned value is the same for all instances of a given function"): SIN, COS, TAN, LOG, LOG10,
ACOS, ASIN and ATAN have no equivalent arithmetic expression, so these bodies give their approximation in every mode, and
the result is converted to the mode's intermediate form.

⛔ **A wide argument (`Binary64Intake.WideLead`).** An argument expression of 39 to 77 digits (`WideCarrier`, the exact
256-bit intermediate of the exact family) reaches `Sin`, `Cos`, `Tan`, `Log`, `Log10`, `Acos`, `Asin`, `Sqrt`, `Exp` and `Exp10` as the
`CobolWide` itself: `FloatBody` names the `…Wide` overload (`WideLeadArg`), with the value and its
scale and, for a domain row, through `NumericArguments.DomainWideAdmitted` (`Admits`, the SDIDI screen's one predicate). SIN / COS /
TAN reduce the wide magnitude's five limbs by the same fixed-point reduction (`ReduceQuarterTurns(CobolWide, int)`), where the
34-digit image of a 39-digit angle stands hundreds of radians away (`FUNCTION SIN (BIG * BIG * K3)`); LOG / LOG10 form x − 1 and
ACOS / ASIN form 1 − |x| on the exact wide value, where a wide argument 10^−34 from ±1 has an image that is the whole answer.
EXP / EXP10 take the wide value to ask whether it is a binary64, and evaluate the image of any other: their condition number
(709) keeps a 10^−34 relative error below the last bit. `Sqrt` (½) takes the root of the image.
Every wide-intake body has its wide overload, and no other member does.

Not members, each because its condition number is bounded by a constant on the whole domain, so the substitute's
result IS the approximation: ATAN (≤ 1). ⛔ The domain members (LOG, LOG10, SQRT,
ACOS, ASIN) are still screened by the ONE §2023:15.3 AR14 screen: their operand is
`NumericArguments.DomainDecAdmitted`, `DomainDec`'s own predicate (`AdmitsDec`) returning the admitted carrier —
`null` for a rejected argument, which the body turns into the NaN every rejected argument becomes — so no body
carries a domain test. A float operand IS its binary64 and keeps the double body, as a scaled operand of a `Sdidi`
member does. Witnessed by `conformance-suite/cases/15.20.4-Returned-value-rule/pb999_log_trig_decimal_range`,
`conformance-suite/cases/15.8.4-Returned-value-rule/pb1041_trig_log_arc_exact_argument` and `conformance-suite/cases/15.20.4-Returned-value-rule/pb1041_exp_and_wide_exact_argument`,
and the rate-side twin (PRESENT-VALUE's exact discount base, above) by
`conformance-suite/cases/15.74.3-Argument-rules/pb1000_present_value_rate_near_minus_one`. ANNUITY's twin is a BODY fix, not an intake one:
its §2023:15.9.4 RV1b denominator 1 − (1 + rate)^−n is evaluated as −expm1(−n·log1p(rate))
(`FinancialFunctions.ExpMinusOne` / `LogOnePlus`, Kahan's formulations), because forming 1 + rate in binary64 is exactly
1.0 for any rate below 2^−53 — a COMP-2 rate included — and ANNUITY(1E-17 12) stored 0 for 1/12.

**The VARIADIC arm: an all-exact argument LIST is not narrowed before it cancels.** The same licence reads
the same way for a list: VARIANCE (§2023:15.98.4 RV1 — deviations from FUNCTION MEAN), STANDARD-DEVIATION (§2023:15.86.4 RV1 —
SQRT of that) and PRESENT-VALUE (§2023:15.74.4 RV1 — a Σ of signed amounts) SUBTRACT their arguments from one another, so
narrowing each exact argument first cancels its low digits away: VARIANCE(100000000000000001 100000000000000002)
answered 0 for 0.25, STANDARD-DEVIATION 0 for 0.5, PRESENT-VALUE(0 100000000000000001 −100000000000000000) 0 for 1.
Their recipes state it (`Binary64Intake.ExactList`, `Binary64Intake.PresentValue`); for a list with NO floating argument `FloatBody`
passes every argument as its EXACT value (`ExactValueArgList` / `ExactValueOf` over `RawWideArg`, table(ALL) enumerations
included; `CobolExact`) to the runtime's `(CobolRounding mode, …CobolExact…)` overload, which forms the EAE exactly with the
function's ONE native body (`VarianceExact` / `StdDevExact` / `PresentValueExact`, below) and narrows only the result.
PRESENT-VALUE's §2023:15.74.3 AR2 is then decided where every native evaluation of it decides it — `PresentValueExact`'s exact
test of the discount base through the one `PresentValueDomain` raise site — which is also what lets a leading table(ALL)
rate stay one `CobolExact[]` enumeration. A list with a floating argument keeps the binary64 body (its EAE is evaluated in
binary64, CONFORMANCE.md DOC-A.1-92b. An all-fixed-point argument is never taken onto binary64 by the receiver:
EXACTNESS WHERE EXACT, SIGNIFICANCE WHERE NOT. Under a floating-point receiver (`ReceiverContext.IsFloatingPoint`: COMP-1, COMP-2,
every FLOAT usage and a floating-point numeric-edited item), which has no fraction scale to cut a quotient at, an argument at a
§2023:15.3 type 10 (numeric) position keeps significance (`NumericLanes.ArgumentKeepsSignificance`): its +, - and * stay on the exact
lanes, and a quotient is the SDIDI's final quotient, 34 significant digits by round-to-odd at every magnitude, unless its divisor is
a literal that divides exactly within the nested quotient's guard digits (`NumericLanes.QuotientIsFinal`,
`TerminatesWithinGuardDigits`), which stays the exact nested quotient. The one rule is read by `LaneOf` (through `LaneContext`) and
by the renderer's `NestedQuotient`, so the lane assertion holds; every arm of `LaneOf`, the call arm included, reads an argument in
`LaneContext.ArgumentContext`, the bound twin of the renderer's argument context. A call's family has one decider,
`FunctionCarrierLaw`, from the lanes the bound tree proves (`ArgumentCarrier.Lane`): DOC-A.1-92b is stated there, so a binary64 argument makes
the call binary64 also beside a value that is on the SDIDI only because it keeps significance (`ABS (SUM (FG, A / 3) * 3)` is the
binary64 8.5). `ArgumentLaneSweepTests` compiles a generated
grammar of argument shapes under every receiver kind to hold it. A fixed working scale (the first form of this fix) cut `1 / T` at
T = 3E24 to 3.333333E-25 and `1 / C / C` over an 18-digit C to 0. An argument at a type 6 (integer) position keeps the nested
quotient the type 6 classifier proved exact. The function's value then lands by the ordinary rules: an exact value in a binary64
receiver by its mode, truncation without ROUNDED (`COMPUTE F2 = R`), and an SDIDI approximation (one into which a quotient that kept
significance or an SDIDI quotient that may not terminate went) by round-to-nearest-even, as a binary64 operation's result, so `ABS (A / 3)`
stores 2.3333333333333335 and `SUM (A / 3, A / 3, A / 3)` 7 (`FunctionValueLane.DeliversByNearest`). ⛔ The rule is the
receiver's, whichever statement hands the value over: a MOVE's sending function (`ReceiverContext.SendingTo`; INITIALIZE and the implicit
moves are MOVEs), a value held for the several receivers of a MOVE (`BoundHeldValue.KeepsSignificance`) and a function in an expression
evaluated once for a set of resultants with a floating-point one in it (`ReceiverContext.FloatInSet`) keep the significance of their
arguments too. A MOVE differs from the COMPUTE only in the one rounding of an exact value: to the nearest, where a COMPUTE without
ROUNDED truncates. ⛔ A
function discontinuous at the exact value takes, under a floating-point receiver, the value a fixed-point receiver's arithmetic gives
the same argument: COBOL truncates a non-terminating quotient in decimal, so with A = 7 `A / 3 * 3` is 6.99999 under a fixed-point
receiver, `REM (A / 3 * 3, 7)` 6.99999, `INTEGER (A / 3 * 3)` 6 and `FRACTION-PART (A / 3 * 3)` .99999; under COMP-2 REM is 7
(6.99...9 on the SDIDI, landing by nearest) and INTEGER 6, never the 0 and 7 that binary64 arithmetic, which rounds 7/3 * 3 back to 7, gives;
an SDIDI or wide argument is routed to the same native bodies by `RenderNum`'s native
Dec arm, which returns the value on the SDIDI. Every variadic Float catalog row is a member. Witnessed by `conformance-suite/cases/15.74.4-Returned-value-rule/pb1565_variadic_exact_argument_list`.

**An argument that is a nested selection decides its kind at run time.** `VarianceExact`, `StdDevExact`, `PresentValueExact` and
`AnnuityExact` return `CobolExact` and read the arguments' binary64 mark (`CobolExact.TryBinary64`, through `TryBinary64Body`) as SUM, MEAN,
RANGE and MIDRANGE do: `MAX (F M2)` returns F's binary64 content when F is the greatest, which only the run time knows, and
`VARIANCE (FUNCTION MAX (F M2) M)` is then the binary64 body `VARIANCE (F M)` takes (DOC-A.1-92b). Their binary64 value is always an
approximation (these four are the §2023:15.4.1 floating-math family, `IntrinsicCarrierRules.Binary64ResultIsApproximation`) and lands
by its shortest round-trip decimal; with only fixed-point arguments the body is the exact one below. The four profiles state
`SdidiResult.Whole`. Witnessed by `conformance-suite/cases/15.98.4-Returned-value-rules/pb4979_functions_over_a_nested_selection_of_a_float_are_binary64`.

**Under native arithmetic the value is the exact expression's, divided once.** A 34-digit evaluation was the
second way to lose the value: `VarianceDec`'s mean is a 34-digit quotient, and a mean off by δ adds exactly δ² to the
variance (the cross term Σ(xᵢ − m) is 0), so VARIANCE of the 31-digit items 10^30, 10^30 + 1, 10^30 + 1 answered
0.2222223333 for 2/9, VARIANCE (A * 1000, A * 1000 + 1) with A = 10^30 answered 0.5 for 0.25, and PRESENT-VALUE
(3, A * 1000 + 1, −4 * A * 1000) 0.3 for 0.25. §2023:8.8.1.3 leaves native evaluation to the implementor and §2023:15.4.1 makes the
value "an implementor-defined approximation of the value of that expression"; CLAUDE.md rule 1 sends that latitude to
GnuCOBOL 3.2.0, which evaluates the three from the exact arguments. So each function's `…Exact` body forms it on the
256-bit wide form and rounds it ONCE: VARIANCE as `(n·Σdᵢ² − (Σdᵢ)²) / n²` over the arguments aligned to their common
scale and shifted by the first (dᵢ = Xᵢ − X₁, so the deviations stay small exactly where the expression cancels),
divided by `CobolWide.QuotientDec` (the quotient MEAN's `MeanWide` takes, through `SumWide(…).QuotientDec`); STANDARD-DEVIATION as SQRT of
that (`SqrtDec`, §2023:15.86.4 RV1); PRESENT-VALUE as one numerator over `p^n`, with `1 + rate = p / q` reduced. Work past the
wide form's 77 digits (an argument at an extreme SDIDI exponent, many periods at a rate of many places) is the SDIDI body
over the arguments' images, DOC-A.1-123's determination past 77 digits. Under a standard arithmetic mode the SDIDI bodies
(`VarianceDec`, `StdDevDec`, `PresentValueDec`) stay the value (§2023:15.4.1 1), §2023:8.8.1.5.2 GR1). Witnessed by
`conformance-suite/cases/15.98.4-Returned-value-rules/pb4111_variance_family_exact_native`, its standard-decimal twin
`pb4111_variance_family_standard_decimal` and `unit:CobolExactIntrinsicsTests`.

**The RANGE of the returned value: past binary64 is the size error condition.** Under native arithmetic the
family's returned value IS a binary64 (CONFORMANCE.md DOC-A.1-92), so binary64's range is the range of the native
intermediate it is formed in, and §2023:14.7.5 case 5 — checked, DOC-A.1-179 — makes a value outside it the size error
condition: EC-SIZE-OVERFLOW when "farther from zero", EC-SIZE-UNDERFLOW when a nonzero value is "nearer to zero than
is allowed for the intermediate data item" (the no-phrase rule 3). `NumericResults.InBinary64Range` is the one
check, raising `CobolSizeError` as every value past its intermediate's range does: EXP / EXP10 on every carrier
(e^x is never zero, so a finite argument's zero result is an underflow; a subnormal is in range; a non-finite
ARGUMENT keeps its DOC-A.1-70 disposition), and every `Binary64Intake.ExactList` result through `NarrowResult`, which knows
the exact value. EXP(1000) never prints `Infinity`, and `COMPUTE F = FUNCTION EXP(-1000) ON SIZE ERROR` raises the size error rather than taking NOT ON
SIZE ERROR. Under a standard mode the SDIDI's own range answers the same way (§2023:8.8.1.5.2 GR2). Witnessed by
`conformance-suite/cases/15.34.4-Returned-value-rules/pb1566_exp_result_range`.

### An intrinsic-function-name the REPOSITORY identifies is not a user-defined word (§2023:8.3.2.1 SR5).

§2023:8.3.2.1 SR5: intrinsic-function-names may be user-defined words "except for … intrinsic function names
identified in a function-specifier in the REPOSITORY paragraph" — the prohibition that makes §2023:8.4.3.2.3 SR2's
FUNCTION-less reference unambiguous. The REPOSITORY sets (`RepositoryIntrinsics` / `RepositoryAllIntrinsic`) were
filled and consulted by NOTHING at declaration time; `KeywordOmittedFunction` substituted a hand-written "a declared
data item wins" precedence, so under `FUNCTION HIGHEST-ALGEBRAIC INTRINSIC` a table named HIGHEST-ALGEBRAIC compiled
clean and `HIGHEST-ALGEBRAIC(A1)` silently read the table element where §2023:15.43.4 requires +999. **The rule now:**
`UserWordDeclarations.DeclareUserWord(word, UserWordKind)` is THE declaration funnel of a user-defined word, and the screen
lives there — **COBOL1649** at the declaration; a catalogued name the REPOSITORY does NOT identify stays a legal
user-defined word (SQRT as a table, MOD as an item), and only for those does the data item win the FUNCTION-less
spelling. Golden `pb65_repository_r5_intrinsic_names`, negatives `pb65-repository-*`.

**Every type, one membership (§2023:12.3.8.3 SR12/SR13, §2023:12.3.8.4 GR14).** The funnel is called for
every §2023:8.3.2.2 type — data-, record-, constant-, type-, condition-, index-, file-, report-, screen- and record-key-
names, the SPECIAL-NAMES words (alphabet-, class-, locale-, mnemonic-, ordering-, dynamic-length-structure-names,
symbolic-characters, switch condition-names), paragraph- and section-names, the unit's own program-name /
user-function-name / prototype-name (a contained program under its container's REPOSITORY), the REPOSITORY's own
specifier words (declared after the paragraph, so a specifier written before `FUNCTION ALL INTRINSIC` is caught),
the data-names a clause defines (a CAPACITY phrase's, a VARYING clause's) and those of the report group description entries,
and the OO words (object-class-, interface-, method- and property-names); every type §2023:8.3.2.2 lists is declared
or exempted with its reason. The membership is ONE function,
`UserWordDeclarations.IsRepositoryIntrinsic`, asked by the screen, `IntrinsicBinder.KeywordOmittedFunction` (and its
reserved-name arm) and `PositionBinder.IsFunctionBearing`; its intrinsic half,
`UserWordDeclarations.TryIntrinsicOfThisCompilation`, is also what `KeywordOmittedFunction` asks for "is this word an intrinsic
at all", and a named specifier is stored by its CANONICAL name, so every spelling of one function answers alike. The
word goes through `CobolWordsMap.Resolve` (GR14 —
an UNDEFINE'd or SUBSTITUTE'd-away name leaves the ALL list, a SUBSTITUTE literal-5 or EQUATE literal-2 joins it)
and its function's D8 window (`IntrinsicSig.IsDefinedAt` — Annex E.2 item 13's seven names are prohibited under ALL
only from 2023). Golden `conformance:cases/12.3.8-REPOSITORY/pb1083_repository_all_cobol_words`; negatives `pb1083-*`.

**The edition of the omission is the edition of its declaration.** The REPOSITORY FUNCTION entry
(§2023:12.3.8.2's intrinsic-function-specifier and user-defined-function-specifier — three grammar alternatives, one
construct) is a 2002 introduction: the construct catalogue row `repository-function-2002`, gated at the declaration by
`EnvironmentConstructGate.CheckRepositoryEntry` beside its CLASS / INTERFACE / PROGRAM / PROPERTY siblings
(COBOL0900), so a program below 2002 cannot write the declaration that §2023:8.4.3.2.3 SR2 requires before FUNCTION may
be omitted. `KeywordOmittedFunction` is inert where the row is not available and the reserved-name arm names the
missing edition in its COBOL1543 text; both read the row through `ConstructRegistry.IsAvailable`, never a literal
2002. A receiving operand is refused before it is bound (§2023:8.4.3.2.3 SR1, COBOL1632), so `ReceivingOperandBinder.ReceivingFormBar` asks
the same classification without its binding, `IsKeywordOmittedFunction`. Golden `conformance:cases/_unassigned/pb2589_repository_function_keyword_omitted`; negative `pb2589-repository-function-at-85`.

**The same funnel is the one-type-per-word census (§2023:8.3.2.2).** "*Within a source element, a given
user-defined word may be used as only one type of user-defined word*" is asked at `DeclareUserWord` too
(`CheckOneTypePerWord`): ONE `UserWordCensus` (a table of the element's names, so a type of the name tables' namespace `Binding.NameTables`, keyed by
`CobolName`) per source element keeps `word → the type it was first declared as`
(a name a containing element passes down is inherited, not declared, and a contained element may re-declare it,
§2023:8.4.6.1). A program's `DataBinder` is one element and owns one census (`OwnWords`); a class binder also hosts its
METHODS, each a source element of its own (§2023:10.5), so each method has its own census, which the class table keeps for its
symbol (`SourceElementScopes.CensusOf(OoMethodSymbol)`, binder state), and `DataBinder.WordCensus` selects it while `OoDataBinder.EnterMethodDeclarations` is open — around the method's data
entries and METHOD-ID (`OoDataBinder.BindMethodData`) and its procedure-names (`ProcedureDivisionBinder.BindMethodRoster`). ⛔ A new
declaration site inside a method runs under `OoDataBinder.EnterMethodDeclarations`, or its word lands in the class's census.
Every element's census is the one `SourceElementScopes.CensusOf` keeps for it (a method's is its symbol's;
a program's, a class's, a factory's and an interface's are kept by parse node and passed to their binder as
`DataBinder.OwnWords`), and it also records each object-class-name, interface-name and parameter-name the element
REFERENCES, since another element often declares them (a method's class, a contained program's container, §2023:12.3.4 GR1):
the one class-name resolver, `ObjectClassNames.Lookup`, calls `SourceElementScopes.RecordReferenceUse` for every name it
resolves, so a METHOD-ID, a method paragraph or a contained program's paragraph spelled like a
class-name the same element also references is refused. A parameter-name is recorded as the type its own REPOSITORY
specifier declares it, as the skeleton's binder declares it. The names a CONFIGURATION SECTION declares reach a
contained element the same way (§2023:8.4.6.1's list: alphabet-name, class-name, a SPECIAL-NAMES condition-name,
dynamic-length-structure-name, locale-name, mnemonic-name, ordering-name, symbolic-character): each
type's names are a table of the symbol table (`ConfigurationNames.cs`, since listing step 6b slice 4,
docs/rearchitecture/DESIGN-listing.md section 6.7.1), and a reference the binder commits to is identified from the word as written,
`SymbolTable.Identify(written, class, report: true)`, which records the use through the ONE recorder
`UserWordDeclarations.RecordConfigurationNameUse` (into `SourceElementScopes.RecordReferenceUse`); a predicate, a declaration's duplicate
check or a second read of an already-resolved name asks `DeclaresConfigurationName` or `Identify` with `report: false`, which
record nothing. The mnemonic-names are the symbol table's too: `Procedure.MnemonicRegistry`'s `TryUse` and `TryPeek` identify them
the same way. `ConfigurationStep` hands every table down (`SymbolTable.InheritConfigurationNames`; the symbolic characters are handed down too, so a contained program's use of one is not COBOL1639). Where a format admits both an inherited name and
another reading of the same word, the referring element's own item of the same spelling is asked first — §2023:8.4.6.1: "a
source element's reference to such a name, even when it is a different type of user-defined word, is to the item which
that source element describes" — and only the inherited reading records a use. The own item may be a data item or a
constant-name (§2023:13.10.3 SR2 admits a constant-name wherever a literal of its category is, and a constant is no data
item), so a procedure-division position asks the ONE own-item test, `ReferenceResolver.DescribesOwnItem` (constant-name
or data-item probe), never a bare `Refs.Probe`. The positions: a bare literal-alias
operand (`LiteralOperandBinder.LiteralAliasOf`, constant-name then data item before the symbolic-character), a VALUE
operand (`ValueOperandReader.RawValueOperandText`, constant-name before the symbolic-character), `SET LOCALE … TO`,
`WRITE … ADVANCING`, a bare class-word operand (`ConditionBinder.BareClassWord`), FUNCTION STANDARD-COMPARE's
argument-4 positions (`StandardCompareBinder.BindStandardCompare`), and the trailing `IN alphabet-name-1` of a THROUGH range
(`WhenPhraseBinder.BindRangeHigh` probes the qualified reference; `ValueOperandReader.RangeAlphabetPhraseOf`'s IN-omitted peel
yields to a constant-name). A position that admits the configuration-section type ONLY (a class condition, `DISPLAY …
UPON`, an ORDER TABLE position 3 of four) resolves the inherited name and lets the census refuse a same-spelled own
item, which refuses exactly the programs §2023:8.4.6.1's reading does. Two configuration-section names of different types
cannot meet in one element this way: a contained program has no configuration section (§2023:12.3.3 SR1), nor does a
method (SR2). Every type §2023:8.4.6.1 lists resolves through a recording registry; negative
`pb3153-contained-program-paragraph-spells-an-inherited-class-it-uses`, golden `conformance:cases/_unassigned/pb3153_inherited_special_names_words`
and `InheritedConfigurationNameUseTests` (every type, and a method) are the witnesses.
A later declaration or reference of another type is **COBOL2692** unless
`UserWordKinds.MayBeOneWord` allows it — the standard's three exceptions as DATA (a compilation-variable-name; a
level-number beside a paragraph- or section-name; the constant-name / data-name / property-name / record-key-name /
record-name group). Two declarations that are not declarations of a name the source
wrote do NOT reach it: a REPOSITORY specifier naming the unit itself is ignored (§2023:12.3.8.3 SR11 / SR15), and a
declarative section's paragraph-name-OMITTED paragraph is registered anonymously (§2023:14.4.3) rather than under the
section's own name. Goldens `conformance:cases/8.3.2.2-User-defined-words/pb990_user_word_types_one_per_word`, negatives `pb990-*`.

### A boolean EXPRESSION is an intrinsic argument (FMT-15.45.2 / §2023:8.4.3.2.3 SR8).

`functionArgument` has a `booleanExpression` alternative behind `boolExprAhead()`, the predicate every operand position
asks: it reads ONE operand (`BooleanExpressionLookahead`), so in
`COMPUTE BR = FUNCTION BOOLEAN-OF-INTEGER(5, 8) B-AND BB` the B-AND is the COMPUTE expression's, not the argument 5's or 8's,
and in `FUNCTION CONCAT(X B1 B-AND B2)` it is the second argument's. The operand is a `BoundBoolOperand` of class boolean
(`OperandClass.ClassOf1`), imaged as its '0'/'1' string through the ONE `BooleanRenderer` (intercepted at
`OperandText.AsString`'s entry, which has the per-unit renderer). The lexer's boolean literal admits ZERO length
(`[01]*` — §2023:8.3.3.4.4 GR4: B"" is a boolean literal; INTEGER-OF-BOOLEAN of it is 0). A BIT GROUP argument waits on
GROUP-USAGE. Golden `pb65_boolean_expression_argument`.

### The §2023:7.3.17 LEAP-SECOND directive reaches the date/time family (AR-15.79.3-4).

`>>LEAP-SECOND ON` was consumed and discarded. Now `LeapSecondDirectiveProcessor` (a line-count-preserving stage
like TURN / REF-MOD-ZERO-LENGTH) resolves the group's state → `Frontend.LeapSecondOn` → the ONE `DirectiveResults`
record `Bind` takes → `BindSession` / `DataBinder.LeapSecond` → the renderer's trailing `leapSecond: true` argument
(`LeapSecondFlag` — emitted only when ON, so every OFF emission is byte-identical) to SECONDS-FROM-FORMATTED-TIME,
TEST-FORMATTED-DATETIME, INTEGER-OF-FORMATTED-DATE, FORMATTED-TIME, FORMATTED-DATETIME and COMBINED-DATETIME. Under
ON: a seconds subfield may be 60 (§2023:15.3.3.3 — `Analyze`'s field range), standard numeric time form is bounded at
86,401 (§2023:7.3.17.4 GR4 — `SecondsOutOfStandardForm`), and 86,400.x is presented as 23:59:60.x. The REPORTED side
(GR2/GR4's "may a 60 / a value ≥ 86,400 be returned") stays the implementor's "never" (A.1 items 111 and 112 — the .NET clock
has no leap seconds). SR1 (not within a compilation unit) is COBOL1650 — the one obligation only that stage can
see; the OPERAND (§2023:7.3.17.2's ON/OFF, with ON un-underlined so a bare directive selects it) is checked with every
other directive's, as COBOL1911 off the row's `directiveOperand` column, and below 2002 the
directive is the introduction gate (construct `leap-second-directive-2002`). Goldens `pb65_leap_second_on` / `_off`.
**The floor is a fact about the exact value, on every carrier.** The screen compares the LANDED (unscaled, scale)
pair, so a float or SDIDI seconds argument lands through `DateTimeFunctions.SecondsOfReal` / `SecondsOfDec`, which round toward
NEGATIVE infinity (a COMP-2 `-1.0E-10` lands negative, NaN lands out of the form, an SDIDI past the carrier saturates by sign
instead of raising a size error) — it was truncated to 0 first and formatted as midnight while the fixed-point and
COMBINED-DATETIME arms refused it. `NumericTimeForm.TimeOfDay` is the ONE reading of whole seconds as hh:mm:ss shared by
FORMATTED-TIME, FORMATTED-DATETIME and LOCALE-TIME-FROM-SECONDS (86,400 under ON is 23:59:60 in all three — LOCALE-TIME-FROM-SECONDS
said 24:00:00, §2023:15.54.4 RV2). Goldens `pb1379_time_form_floor_float_carriers_off` / `_on`.

### The §2023:15.3 type-6 integer-argument intake asks the VALUE'S integrality on every carrier.

`FunctionIntegerIntake.IntegerIntake` is the ONE family of landings behind the integer positions (`IntArg`, bounded, `long`, and the
`Int128` intakes `RawWideArg` and `IntArgWideSaturating`), keyed on `NumX.Carrier` (scaled, SDIDI, binary64; the unsigned-wide lane funnels through
`NumericRenderer.DeU` first — the bounded intake had no arm for it and a COMP-5 PIC 9(19+) operand reached Roslyn as a
CS1503). Each landing asks `CobolNum.HasFraction` / `CobolDec.HasFraction` / the binary64 truncation test of the EXACT value
and raises EC-ARGUMENT-FUNCTION (§2023:15.3's closing paragraph) before the truncating narrowing.

**The run-time check of an UNDECIDED argument (kb/Work PB5889).** An argument the compile-time screen neither proves nor refutes
(below) is accepted, and `FunctionNumericArguments.RawWideArg` (with `IntArgWideSaturating` and `IntegerIntake`, the intakes of every integer
position) wraps its value in `NumericArguments.CheckedIntegerArgument{Scaled,Dec,Real,Wide,Exact}` before the landing, ONE check per
carrier, named through the `IntrinsicBody.CheckedIntegerArgument*` constants with the site `FunctionIntegerIntake.UndecidedIntegerSite` (the function and the
argument's position). The check returns the value unchanged when it is an integer; otherwise its one raise site `NotAnIntegerArgument`
names the function, the argument and the value and takes the one path of every broken argument rule (next paragraph): from COBOL-2002
EC-ARGUMENT-FUNCTION (§2023:15.3 AR14; fatal when checking is enabled, otherwise the landing's truncated integer is the implementor's
result, DOC-A.1-124); at COBOL-85 the run unit is terminated (docs/conformance D-INTEGER-ARGUMENT-SCREEN). A
proven argument, a literal and a scale-0 integer carrier take no check. Goldens `pb5889_run_time_check_85`, `pb5889_run_time_check`,
`pb5889_run_time_check_unchecked`, and the 23 converted refusals below. The landing's own test stays the run-time net under
`--permissive`, which admits a refused operand at an integer position as a coercion extension.
Every integer intake is total over the `NumCarrier` carriers.
Golden `pb638_unsigned_wide_item_as_integer_argument`.

**ONE ANSWER TO EVERY BROKEN ARGUMENT RULE, KEYED BY THE ACTIVATION'S EDITION.** Every run-time value check of every
intrinsic (a negative FACTORIAL argument, a zero MOD or REM divisor, a date or day out of range, an ACOS argument past 1, a CHAR
ordinal outside the collating sequence, a NUMVAL text that is not a number, an integer argument that is not an integer, an ALL subscript
over no occurrences) calls `ArgumentExceptions.ArgumentError` or one of its two text twins, and that one place decides what the breach does.
It reads `ExceptionEngine.IsCobol85`, the answer of `ExceptionEngine.Edition`, which the activation boundary (`ProgramTable.ActivateMain` / `CallProgram`)
installs from `ICobolProgram.Edition` and restores on return, exactly as it installs the nonfatal selector. A program
class compiled for an edition before COBOL-2023 overrides it with that edition (`ProgramClassEmitter`): at COBOL-85 the result "of such a reference is undefined" (§1989:A.2.2
p3) and the Correction Amendment's clarification "allows an implementation of amended third Standard COBOL to terminate processing"
(§1993:p.B-46), so the run unit is terminated with the message (`CobolImplementorFatalException`, no exception condition, COBOL-85 having
none). A later edition takes the interface default and the breach is EC-ARGUMENT-FUNCTION (§2002:15.2 AR13, §2014:15.3 AR13, §2023:15.3
AR14): fatal under checking, DOC-A.1-90's substituted result without it. The edition is the ELEMENT's, not the compilation's or the run
unit's, so a COBOL-85 program CALLed from a 2023 one terminates and a 2023 program CALLed from a COBOL-85 one raises the condition. Every check follows the one path; an integer check with a compile-time `terminates` flag of its own beside checks that return 0 at 85 would let the run go on.
No runtime site reads the checking flag, raises EC-ARGUMENT-FUNCTION by name other than straight after `ArgumentError`, or
terminates from an intrinsic body itself. The DETECTION of each
constraint stays in the function's body, on the carrier the value is computed in, beside its rule (a
descriptor form of the constraints is not built, because most are not ranges). Determination D-85-ARGUMENT-BREACH; goldens
`pb6019_argument_breach_85` (FACTORIAL), `pb6019_argument_breach_text_85` (CHAR, the text twin).

**THE MESSAGE CITES THE ELEMENT'S EDITION.** A breach message names the rule broken through
`ExceptionEngine.EditionRule(rule1985, later)`, the run-time twin of `EditionInfo.CiteRule` and a reader of the same `Edition`: at
COBOL-85 the 1989 amendment's rule (`FACTORIAL argument -1 violates §1989:A.2.14.3 AR1`, the general intakes §1989:A.2.2 p3 / AR4 / p5),
after it the COBOL-2023 rule exactly as written before. A rule the COMPILER hands the run time, a binary64 domain screen's, is chosen
where it is emitted: the catalog row carries `DomainRule` (the 2023 rule) and `DomainRule1989` (the 1989 rule's NUMBER only), and
`Binary64FunctionRenderer.DomainRuleCited` asks `IntrinsicCitations.DomainRule`, which composes the 1989 paragraph from
`IntrinsicCatalog.Paragraph1989` (as `IntrinsicCitations.Clause` does for the binder's screens) and chooses the edition's through
`EditionInfo.CiteRule` (one citation path). The same flag makes a reference modification out of range at COBOL-85 terminate without
naming EC-BOUND-REF-MOD (`ExceptionEngine.RefModViolation`; §1985:IV.4.3.8.4.4 GR4). No raise of a 1989 function's rule
cites a later clause without a 1985 rule beside it; a rule a `DialectBehaviors` row adds from 2002 (NUMVAL-C's
argument-2 content, 15.68.3 AR2) is not asked at 85 and needs none.

**The compile-time screen has THREE outcomes, and refuses only on a counterexample (kb/Work PB5889, the ruling).**
`TypeSixClassifier.ClassifyTypeSix` answers PROVEN (the polynomial proof below: accepted), REFUTED (COBOL1627, naming a value of the
operands at which the expression is not an integer) or UNDECIDED (accepted, and checked at run time, above). A form that always results
in an integer is conforming source and must be accepted at every edition (§2023:4.2.2 "shall accept the syntax and provide the
functionality"; §1985:I.1.5.2 "must fully support all the language elements of that subset"); detecting a breach is the implementor's
(§2023:4.2.2 "it is left to the implementor's discretion to determine what is syntactically distinguishable"; undefined at 1985,
§1985:I.1.6). So the absence of a proof is never a refusal: `S2 - FUNCTION MAX (S2)`, `FUNCTION MEAN (N, N) + 1` and
`S2 - FUNCTION ABS (S2)` are accepted (`pb5889_function_meaning_identities`). The REFUTATION (`Refutation`, with the walks
`CollectOperands` and `ValueAt`) evaluates the EXACT value of the expression at points of its OPERANDS, its fixed-point data items
(k + 1 consecutive values of each item's least unit, 0, 1, -1, ... when signed; at most 4096 points, 0..12 for up to three items, which
for a polynomial of degree at most k holds a non-integer point whenever one exists) and its floating-point items (steps of 0.5, exact in
binary64). Its other leaves may be INTEGER terms (an integer function, a counter register, an index-name, a VARYING counter, an ODO
extent), whose ranges the screen does not know: there the value is a polynomial in those terms, refuted only when it is a non-integer
constant plus a part that is an integer for every integer value of them (`I2 + 0.5 + FUNCTION INTEGER (S2)`, `LINAGE-COUNTER + 0.5`). A
value of a FUNCTION is never taken as a counterexample (`FUNCTION FACTORIAL (N + 2) / 2` is never odd), so `FUNCTION ORD (A) / 2` and
`FUNCTION MOD (N 3) * 0.5` are undecided; a numeric function's leaf leaves no counterexample at all. Two or more operands are refuted
together only when each holds storage of its own (WORKING-STORAGE or LOCAL-STORAGE, no REDEFINES, RENAMES or BASED on its path) and two
references to one item are distinct constant elements (`T (1) - T (2) + 1` refuted; `T (I) - T (J) + 5` undecided). Refused: `N / 2`
(N = 1), `N * (N + 1) / 3`, `N ** M` over a signed M (N = 2, M = -1), `A / B` (A = 1, B = 2), `WS-F + 1` (WS-F = 0.5). The value is the
algebraic one, so `WN / 3 * 3` (exactly WN, but the arithmetic truncates WN / 3) and the STANDARD-DECIMAL rounding of
`pb5886-standard-decimal-intermediate` are undecided and their computed values meet the run-time check.

**The PROOF decides EXACTLY by a polynomial normal form.**
`TypeSixClassifier.IsAlwaysIntegral` is the ONE answer to "is this arithmetic expression always an integer" (PROVEN), and
`IntrinsicResultType.IsIntegerArgument` reads it for the type tables (an undecided argument is a numeric one there). §2023:15.3 AR6
and §1989:A.2.2 AR4 put the requirement on the program and set no method of proof, and COBOL-85 has no EC-ARGUMENT-FUNCTION, so the
screen that refused only on a witness valuation let `FUNCTION FACTORIAL (FUNCTION ORD (A) / 2)`
compile there and return 33! for 33.5, and the screen of shapes that replaced it refused `FUNCTION FACTORIAL (N * (N + 1) / 2)`,
an integer for every N because a product of two consecutive integers is even. The classifier lists no shapes: it computes the
expression's VALUE as a polynomial and decides the integer-ness of that polynomial exactly. The classifier is
`Binding/Bound/Rules/TypeSixClassifier.cs` (`Build`, `Intermediate`, `SameTerm`); the polynomial, its integer-valued test and its digit
bound are `Binding/ArgumentPolynomial.cs` (`Polynomial`, `PolynomialAtom`, `ExactRational`).

1. **The atoms and purity.** Every leaf of the expression is a constant or an ATOM. A literal fold (`ExactValue`) is a rational constant,
   trusted only when the arithmetic stores every quotient in it exactly (`QuotientsAreExact`). A fixed-point numeric item
   of scale s is `10^(-s) · x`, x an INTEGER atom below `10^digits` in magnitude (so `S * 10` over `S PIC 9V9` is the integer atom x, and
   a P-scaled item carries the factor `10^|s|`). An integer-type function (by the type `IntrinsicResultType.Resolve` gives for the
   argument types written), an index-name, a counter register (`AlgebraicRanges.IsCounterRegister`), a report VARYING counter and an
   OCCURS DEPENDING extent are integer atoms of unknown magnitude. A floating-point item (§2023:14.6.8.3) and a numeric-type
   function are REAL atoms. Two occurrences are ONE atom when they are the same PURE term, compared as bound trees
   (`TypeSixClassifier.SameTerm`): the same item reference, its access path compared STRUCTURALLY through its subscripts and any
   reference modification (`SamePlace`, `SamePosition`: `T (I)` twice is one atom, `T (I)` and `T (J)` two), or the same
   function with the same arguments. A function whose value is not fixed by its arguments is never one atom with another: the catalog column
   `IntrinsicSig.ValueSource` says which (`IntrinsicValueSource.RunUnitState`: RANDOM, SECONDS-PAST-MIDNIGHT, CURRENT-DATE,
   FORMATTED-CURRENT-DATE, WHEN-COMPILED and the EXCEPTION- family; `ArgumentsOrCurrentYear`: DATE-TO-YYYYMMDD, DAY-TO-YYYYDDD and
   YEAR-TO-YYYY written without argument-3, whose default is FUNCTION NUMVAL (FUNCTION CURRENT-DATE (1:4)), §2023:15.100.3 AR5), every catalogued function has a source, and a call whose arguments hold an impure call is impure too. Within one
   evaluation two reads of one place read one value: a user-defined function's activation runs before the statement (or before each
   evaluation of its window), and an earlier argument it could change is held in a temporary of its own (`OperandOrder`), a different
   place; a user function's result is a temporary of its own at every reference.
2. **The polynomial.** `+`, `-` and unary `-` add, subtract and negate; `*` multiplies; a quotient by a nonzero literal c is the product by
   `1/c`; a power to a non-negative integer literal n (n <= 64) is the n-th power. A quotient by an item, a function or an expression is
   no polynomial and is not proven (`A / A` is a size error at A = 0). Any other power is an integer atom when its base is shown integral
   and its exponent cannot be negative (an unsigned integer item through an even number of negations), or its base is the literal 1 and
   its exponent is shown integral (`IsIntegerPower`; `N ** U`, `1 ** M`), AND the code generator computes it exactly: its exponent's
   carrier is an integer by value (`NumericLanes.IsIntegerByValue`: the Int128 lane at scale 0 or below, so `3 ** U` over `U PIC 99P`
   is the exact power, `pb5891_p_scaled_exponent`; and a wide exponent is not, `1 ** (X * X)` refused,
   `pb5891-wide-exponent-power`, while `1 ** (K * PZ)` at scale 0 is, `pb5891_scaled_product_exponent`), which
   `NumericRenderer.Power` and the classifier ask through the one
   `NumericLanes.Power`; an exponent integer by value but not by its carrier (`2 ** (U / 2 * 2)`) is a binary64
   approximation and refused. Otherwise it is not proven (`N ** -1`, `1024 ** K`, `4 ** 0.5`). An expansion is held to 1024 monomials; a larger one is not expanded, and is an integer atom when its structure alone
   makes it an integer term (`ProvablyIntegral`), otherwise not proven.
3. **Integer-valued, exactly.** Like terms are collected. A monomial that holds a real atom must have coefficient zero, so `SQRT (N) -
   SQRT (N) + 5` and `0 * FUNCTION SQRT (N) + 5` are the constant 5. What is left is a polynomial P in integer atoms, and
   `Polynomial.FractionDigits(P)` is the least f for which `10^f · P` is integer-valued on the integers. A polynomial of degree at most d_i in atom i
   is integer-valued on Z^n exactly when it is an integer on the grid {0..d1} x ... x {0..dn} (its coefficients in the binomial basis
   `C(x1, k1) ... C(xn, kn)` are integer combinations of its grid values), so f is the most fraction digits P takes on that grid,
   evaluated exactly in rationals; when every coefficient is a multiple of `10^-f` the grid is not needed. ⛔ **The cap:** the grid is
   evaluated only up to degree 12 in each atom and 4096 points; past it f is the coefficients' bound, which is sound and larger, so a
   polynomial that needs the grid past the cap is not proven. The expression always results in an integer exactly when f = 0.
   `N * (N + 1) / 2`, `N * (N + 1) * (N + 2) / 6` and `N * (N - 1) / 2 + 65` are admitted; `N * (N + 1) / 3` (2/3 at N = 1), `N / 2`
   and `N * N * N / 2` are refused, and the refusal names a grid point where the value is not an integer.
4. **Exactness first, and how it composes with the polynomial.** The polynomial is the value of the EXACT expression; the arithmetic
   computes that value only when every intermediate (every `+`, `-`, `*`, `/` and `**` node, bottom-up) is exact.
   An intermediate is shown exact when (a) its own polynomial has no real monomial: a real atom alone is a value, not an intermediate,
   `SQRT (N) - SQRT (N)` is exactly 0, and `SQRT (N) + 1 - SQRT (N)` is refused because `SQRT (N) + 1` is rounded wherever SQRT's digits
   do not fit (a negation is exact whatever it negates); (b) a quotient's own polynomial has `FractionDigits` within the 14 guard digits
   every nested quotient keeps beyond its operands' (`ExactFractionDigits`, `CobolNum.NestedQuotientScale`): `WN / 3 * 3` is refused
   because `WN / 3` is not exact, and `N * (N + 1) * (N + 2) / 6` is exact because its quotient is an integer; and the LANE the code
   generator evaluates the operation on keeps its digits. ⛔ **The lane is ONE function of the bound node**:
   `NumericLanes.LaneOf(BoundExpr, LaneContext)` (`Binding/Bound/NumericLaneOf.cs`, in the bound layer the binder and the code generator both read; memoized per node; a function value's carrier is the bound layer's carrier prediction `FunctionValueLane` over the call's catalog facts,
   `BoundIntrinsicCall.CarrierFacts` (`IntrinsicCarrierFacts`, compiler.model), decided once with its type) states, for every numeric node, the
   carriers the code generator may hold it on (the Int128 lane, its wide form, the run-time exact form, the SDIDI, binary64, an
   engine's approximation) and, where the node's facts decide one Int128 or wide carrier, its scale and digit bound, by the
   generator's own rules (`CombineCore` through `NumericLanes.Combine`, `CombineAdditive`, `Multiply`, `Divide`, `Power`, `FieldNum`,
   `LiteralNum`). The classifier bounds each intermediate by EVERY lane in it (an argument's context, `LaneContext.Argument`: no
   receiver); the renderer asserts every operation it renders (`NumericRenderer.AssertLane`, at each binary, negation and power node
   that is not a statement's final transfer) lies in it, with the scale and digit bound it decides, and a disagreement is an internal
   compiler error in every build, so every program the compiler accepts checks that the two agree. Every argument, at
   every position, is evaluated without the resultant's floating-point facts (`NumericRenderer.ArgumentReceiver`, the one context
   every argument render in `IntrinsicRenderer` passes): an argument's evaluation technique is decided by its own operands
   (an argument that renders as floating-point takes binary64, DOC-A.1-92b), never by the statement's receiver, and the receiver takes
   the function's value by the ordinary rules. Before it a COMP-2 resultant took `MOD ((Y * 100 - X * 10.25) * 4, 1000)` onto
   binary64 and stored 672 for 41 (`pb5891_argument_float_receiver`), and `REM`'s numeric argument-1 the same
   (`pb5893_argument_float_receiver_every_position`). Under a floating-point receiver an argument at a numeric position keeps
   SIGNIFICANCE instead of a scale (`NumericLanes.ArgumentKeepsSignificance`, `QuotientIsFinal`; the DOC-A.1-92b paragraph above), and
   `LaneContext.KeepsSignificance` carries it to `LaneOf`. Every argument keeps the receiver's SCALE (at scale 0, `ABS (A / 3)` into PIC 9V9(17) printed
   2.33333333333333000 for 2.33333333333333333, `pb5891_argument_receiver_scale`), and the renderer asserts an argument's nodes at
   that scale. ⛔ **Why the classifier may read scale 0 (`LaneContext.Argument`) while the renderer runs at the receiver's scale:**
   a receiver scale only widens a nested quotient's working scale (`CobolNum.NestedQuotientScale`), so a quotient on the Int128
   lane at scale 0 may be on its wide form at a larger scale, and an SDIDI operation beside a wide value is exact (the
   wide-beside-SDIDI rule): the lane FAMILY can change (`N / 3 + 1.5E0` is on the SDIDI at scale 0 and exact at scale 31), but only
   toward MORE exact, and no binary64 lane appears or disappears. So the classifier's answer, made on the least exact of the two,
   stays sound. The Int128 and exact lanes keep every digit; (c) on binary64 (an operation with a floating-point item beneath
   it, NumericRenderer D16) the polynomial must be integer-valued (`F - F + 1` admitted, `(F - F + N * 0.1) * 10` refused); and (d) on
   the SDIDI an intermediate whose polynomial carries fraction digits fits its significant digits (`NumericLanes.SignificantDigits`:
   under a decimal engine `ArithmeticModes.IntermediateSignificantDigits`, 32 for the 2002 STANDARD and 34 for STANDARD-DECIMAL,
   §2023:8.8.1.5.2; natively the SDIDI's 34, the lane an operation takes beside a numeric function's value or
   another SDIDI value, CONFORMANCE.md A.1 item 82): its digits lie in `[-FractionDigits(P), hi)`, hi the largest monomial's magnitude
   bound plus the carry of the monomial count (`Polynomial.DigitHigh`). So `SQRT (N) - SQRT (N) + X * 10.25` over a 31-digit X is
   refused under native arithmetic too: the cancelled function's value puts the sum on the SDIDI, where `X * 10.25` needs 35 digits
   (`pb5891-sdidi-lane-identity`; without the SQRT pair it is exact, `pb5891_native_exact_lane`). An INTEGER the arithmetic rounds (on
   binary64 at 10^15 or more, on the SDIDI past its digits) stays an integer, but is not the polynomial's value, so from that node
   up it is a fresh integer atom (`X * Y + 1` stays admitted, and `X * Y / 2 * 2` over items whose product passes the digits is
   refused). The integer-valued test runs only where (b), (c) or (d) reads it and at the answer, once per polynomial (memoized). So the one quantity `FractionDigits` decides both questions: f = 0 for the answer, f <= 14
   for a quotient, and -f is the low digit of every intermediate. `B27 / 0.0001 / 16384 * 16384 * 0.0001` over a 27-digit item is
   admitted natively (`pb5886_native_quotient_chain`) and refused under STANDARD-DECIMAL (`pb5886-standard-decimal-intermediate`), where
   its quotient (B27 x 0.6103515625) needs up to 37 significant digits, 10 of them fraction digits; `(...) ** 1` does not hide its base
   (`pb5886-standard-decimal-power`). The INTEGER-PART wrap of an Integer-row argument (`IntegralForm`) is therefore a no-op on every
   argument it is given.
5. **One classifier, every node kind named.** The node walks (the polynomial builder `Build`, the term comparer `SameTerm`,
   `ProvablyIntegral`, the fold `ExactValue`, and the refutation's `CollectOperands` and `ValueAt`) name every concrete `BoundExpr` kind
   in an explicit arm and decide nothing in their default.

Everything the proof does not show is REFUTED or UNDECIDED (above), at every edition. Every `BoundExpr` node has a verdict, and
every shape is proven, refuted or checked; `IntegerArgumentConstantWitnessTests` holds the literal-constant rows in the
same three outcomes; `ArgumentPolynomialTests` holds the grid test, the cap and the term comparer.
Refusals `pb5208-power-negative-exponent`, `-signed-exponent`, `pb5345-power-literal-base`, `pb5832-product-by-literal`,
`-quotient-in-sum`, `-item-quotient`, `pb5891-not-integer-valued`, `-table-subscripts`, `pb4709-counter-register-non-integral-sum`,
`pb4709-integer-function-term-non-integral-sum`, `pb248-integer-expr-float-term`, `pb617-integer-expr-literal-sum`; accepted (kb/Work
PB5889) `pb5886-numeric-function-terms`, `-item-quotients`, `-power-shapes`, `pb5891-degree-over-cap`; checked at run time from 2002
(RAISED) `pb4757-*`, `pb4795-*`, `pb4796-abs-signed-difference-non-integral`, `pb5208-power-fractional-exponent`, `pb5832-mean-term`,
`-numeric-function-term`, `-date-of-integer-function-term`, `-day-of-integer-function-term`, `pb5886-argument-2-quotient`,
`-char-quotient`, `-integer-function-fraction-factor`, `-integer-function-quotient`, `-quotient-of-integer-functions`,
`-random-seed-quotient`, `-standard-decimal-intermediate`, `-standard-decimal-power`, `pb5891-sdidi-lane-identity`,
`-wide-exponent-power`, `-table-two-subscripts`, and `pb5891-impure-identity` (DONE); complements `pb5208_power_integral_exponents`,
`pb5345_power_failopen_shapes`, `pb5832_scaled_integral_shapes`, `pb124_always_integral_zoo`, `pb5886_integer_term_shapes`, `pb5891_polynomial_integer_arguments`, `pb5891_standard_decimal_identity`, `pb5891_native_exact_lane`, `pb5891_p_scaled_exponent`, `pb5891_p_scaled_exponent_85`, `pb5891_scaled_product_exponent`, `pb5891_argument_float_receiver`, `pb5889_function_meaning_identities`.

### An argument rule that differs by edition is one edition arm, never a second copy.

The 1989 intrinsic function module (the `--std 85` functions) words some argument rules less strictly than 2002 and later,
and each difference is ONE switch on the edition that states it. A rule whose source is legal everywhere but whose ANSWER
changes is a `DialectBehavior` row read by the binder into a flag on `BoundIntrinsicCall` and rendered as a named runtime
argument: `IntegerDateFormBounded` (2002; the year of the four integer-date conversions is unbounded above at 85, so
`IntegerDateForm` counts Gregorian days arithmetically instead of through `System.DateTime`, which ends at 9999;
`IntegerDateFormUnbounded` → `unbounded: true`) and `NumvalCCurrencyContentRules` (2002; NUMVAL-C's argument-2 has no content
rule at 85; `CurrencyContentUnrestricted` → `contentUnrestricted: true`, and the one copy of the rule,
`NumvalFunctions.CurrencyStringViolatesContentRules`, serves the binder's literal screen and the runtime's data-item screen).
A per-position argument PREDICATE whose wording starts later carries that edition itself (`ArgPredicate.Since`, asked through
`AppliesAt`): ORD's category predicate starts at 2002 because §1989:A.2.31.3 AR1 says CLASS alphanumeric, which holds the
edited categories; every 1985 function's category row follows its 1989 sentence.

### An argument expression past the Int128 carrier is taken EXACT by the exact family, on the wide intermediate.

A nested native product of 39 to 77 digits is the exact wide intermediate (`WideCarrier`, `CobolWide`, NUMERIC_DESIGN). Lowered to the 34-digit SDIDI by round-to-odd at a function argument's intake, it would make the
function answer from that image: `FUNCTION ABS (BIG * BIG * K3)` of 18-, 18- and 3-digit items showed `…100000` for the
product's `…000999`, and `FUNCTION MOD (BIG * BIG * K3, 1000)` was 0 for 999. Under native arithmetic the method of evaluating
"all integer and numeric functions" is the implementor's (§2023:8.8.1.3) and so is the returned value's representation (§2023:15.4.1);
for that latitude CLAUDE.md rule 1 makes GnuCOBOL the answer, and its argument temporary is arbitrary-precision.

- **The intake keeps the form.** `FunctionNumericArguments.RawWideArg` is the position intake rendered with `keepWide`; at a §2023:15.3
  type-6 position a wide operand takes its integer on the wide form (`NumericArguments.IntegerArgWide`, the same integrality
  test). `RawArg` is `RawWideArg` lowered, for every consumer with no wide form.
- **The family evaluates on it.** `DecimalFunctionRenderer.RenderWide`, the body of the law's `OnWide` under native arithmetic, takes a
  call with a wide argument, or one whose value may pass the carrier of its arguments in a statement that does not check the range
  (DOC-A.1-179), and no SDIDI or binary64 argument (a call with one returns its value on the SDIDI, below) whose arguments'
  digit bounds prove the work fits 77 digits: ABS, SIGN, INTEGER, INTEGER-PART and FRACTION-PART at the argument's scale; MOD and REM over their type-6 integers;
  MAX, MIN, ORD-MAX, ORD-MIN, SUM, RANGE, MEDIAN and MIDRANGE over the arguments aligned to the common scale, as the `…Scaled`
  bodies take them. A call past the bound (`IntrinsicCarrierRules.WideWork`) is formed exactly on
  the run-time-scaled exact form instead (`DecimalFunctionRenderer.RenderPastWide`: SUM, RANGE, MEDIAN and MIDRANGE through their whole-value
  bodies, the selections and ordinals through their exact-value bodies, MEAN through its one SDIDI quotient, MOD and REM through
  `ModWhole` and `RemWhole`, the remainder returned unrounded, a unary function over its run-time-scaled argument), as an arithmetic expression past 77 digits is: the bound chooses between the two exact forms and never the
  carrier, so the bind-time prediction (`FunctionValueLane`) reads the call as exact without it, whatever digit bound a nested call
  argument has. Every
  exact-switch arm with a numeric intake has a wide body or a stated reason its value cannot depend on the lost digits
  (COMBINED-DATETIME: argument-2 is below 86 401 and the value is formed on the SDIDI).
- **The value it returns is wide and is settled like a nested product.** The result is a `WideCarrier` where it can be as wide as an
  argument, so `NumericRenderer` settles it at its public entry: rounded once into a fixed-point resultant, compared exactly by a
  relation, kept by an enclosing function's intake. DISPLAY shows every digit (`FunctionDeviceText` renders the call with
  `keepWide`; `DeviceNumber.DeviceFunctionText(CobolWide, …)` and `FunctionValueField.OfWide`, whose MAX, MIN and MEDIAN refine the
  34-digit images' order by the exact values), and a MOVE transfers it at the receiver's scale
  (`NumericRenderer.TransferWide`), so its high-order truncation keeps the value's own low-order digits (§2023:14.6.8.2 GR4; the
  string-image channel (a MOVE to an alphanumeric item, STRING) sends every digit (`OperandText`, `NumericText.FormatWideFunctionText`).
- **MEAN divides the exact wide sum once**: `MeanWide` sums the aligned arguments on `CobolWide` and
  `CobolWide.QuotientDec` rounds the exact quotient to the SDIDI's 34 digits ONCE (the true remainder is the sticky bit, the
  intermediate rounding mode applies, an exact quotient keeps the preferred exponent), where the image divided afterwards rounded
  twice. The value is the SDIDI quotient of every other lane, so `RenderWide` returns it as a Dec, not as a `WideCarrier`.
- **The binary64 family's ill-conditioned bodies take the wide value** (`Binary64Intake.WideLead`, above).
- **Beside an SDIDI or binary64 argument the value is the SDIDI's, formed from the EXACT arguments**. A call with an
  argument the SDIDI carries (a NUMVAL value, an approximation) — or, for MAX, MIN, ORD-MAX, ORD-MIN and MEDIAN, a binary64 one
  — and a call past `RenderWide`'s bound reach `RenderDec`, whose native arms take every argument as its exact value
  (`FunctionNumericArguments.ExactValueArgList` / `ExactValueArg` over `RawWideArg`; `NumericRenderer.ExactOperand`; the runtime's
  `CobolExact`) and evaluate with the `…Exact` bodies: a selection orders the exact values
  (`CobolExact.Compare`, the one mixed-carrier order `FunctionValueField` also takes) and returns the selected content; SUM, RANGE,
  MEAN, MEDIAN and MIDRANGE form the value on the wide form and round it once to the SDIDI's 34 digits; MOD and REM (`ModWhole`,
  `RemWhole`) return the remainder of the exact integers whole, below the divisor's magnitude, which may pass 34 digits
  (the receiver rounds it once). The arguments
  would enter as their round-to-odd images there, so with P = BIG * BIG * K3 `ORD-MAX (P - 1, P, NUMVAL ("2"))` was 1 while
  `IF P - 1 < P` is true (§2023:15.71.4 RV2 ties the order to the simple-condition rules), `ORD-MIN (P, P - 1, 1.0E50)` was 1, and
  `MOD (P, 2 ** 10)` was 0 for 999. Values the wide form cannot align (an SDIDI exponent thousands of places from its neighbours) are
  evaluated on the SDIDI images, DOC-A.1-123's determination past 77 digits; the ordering never needs that. Under a standard mode
  the Dec bodies stay (§2023:8.8.1.5.2 GR1). The SDIDI is the returned-value carrier of such a call, so a value of more than 34 digits
  (`SUM (P, 1, NUMVAL ("2"))`) is rounded there once, where GnuCOBOL keeps every digit.
- **What still takes the image.** `Sqrt` of a wide argument (a condition number of ½ cannot carry a 10^−34 relative error to
  binary64's last bit), the bounded integer positions, and every STANDARD-DECIMAL body. SUM, RANGE, MEAN, MEDIAN, MIDRANGE, MOD, REM, VARIANCE,
  STANDARD-DEVIATION and PRESENT-VALUE past the wide form are exact on the
  arbitrary-precision form (`CobolBig`), and MAX, MIN and an odd MEDIAN return the selected argument's content
  whole (`CobolExact`), a float item's content as its exact binary expansion with its `FloatKind`, by which it lands as the item does. The numbers VARIANCE and PRESENT-VALUE
  form on the way (n² times the variance, the value times `(1 + rate)^n`) are WORKING values (`CobolExact.Working`, `CobolBig.Working`):
  they have no range, not the 10^6145 of a program's value, so an in-range result is never an
  EC-SIZE-OVERFLOW of its own numerator; the result is range-checked where it lands. Under `ARITHMETIC IS STANDARD-DECIMAL` the
  SDIDI is the value and nothing here applies.

Witnessed by `conformance:cases/15.4.1-Numeric-and-integer-functions/pb3953_function_argument_int128_window` (the 38-digit window
and the 39-digit ABS, MOD, MAX and MOVE legs), `conformance:cases/15.4.1-Numeric-and-integer-functions/pb4075_wide_argument_consumers`
(MEAN, SIN, COS, TAN, LOG and ACOS of a wide argument), `conformance:cases/15.4.1-Numeric-and-integer-functions/pb4797_working_numerators_past_the_value_range` (VARIANCE and PRESENT-VALUE whose working numerator or divisor passes 10^6145), `conformance:cases/15.4.1-Numeric-and-integer-functions/pb4568_wide_argument_beside_sdidi`
(ORD-MAX, ORD-MIN, MOD, REM, SUM, RANGE, MEAN, MIDRANGE and MEDIAN of a wide argument beside an SDIDI or binary64 one),
`conformance:cases/15.4.1-Numeric-and-integer-functions/pb4750_exact_past_the_wide_form_variance_present_value` (VARIANCE, STANDARD-DEVIATION,
PRESENT-VALUE past the wide form, and the temporary DISPLAY shows of an arbitrary-precision MAX, ABS and MEDIAN),
`unit:CobolExactIntrinsicsTests` (the `…Exact` bodies and `CobolExact.Compare` against a `BigInteger` and `fractions` reference, and
past the wide form), `unit:CobolWideIntrinsicsTests` (each body against a `BigInteger` reference) and
`unit:WideArgumentBodiesTests` (the wide binary64 bodies and MEAN against a 400-digit `decimal` reference).

### A call whose arguments are all constants is folded at compile time, by the runtime's own body (kb/Work PB6898).

Owner direction: "for efficiency, the compiler should fold anything it can at compile time, rather than do it at runtime." The binder's `Fold` rows
(LENGTH, BYTE-LENGTH, the ALGEBRAIC family) fold from PICTURE metadata and need no body; every other function folds through ONE mechanism in the lowering,
`ConstantFold` (`src/WiseOwl.Cobol.Lowering/Roslyn/ConstantFold.cs`, with `ConstantExpression.cs` and `ConstantEvaluator.cs`), and a function added to the catalog and the
runtime folds with no edit to it.

- **What it folds.** The renderer has chosen the body, the carrier and the arguments of a call and builds it as a call node (`IntrinsicNodes.Body` / `Date` and their
  siblings), and the DISPLAY device text as `FunctionDeviceText`'s nodes. Each such call node is read as a constant expression (`ConstantCalls.Read`);
  when it is built only of literals, runtime
  enum values and calls into the function families, `CobolNum`, `CobolDec`, `CobolExact`, `CobolWide`, `CobolString`, `DecArithmetic` and `FunctionValueField`, it is
  EVALUATED BY CALLING THAT RUNTIME CODE (reflection; a `ReadOnlySpan<T>` parameter through a dynamic method) and replaced by the constant node of the same declared
  type (`long`, `int`, `bool`, `string`, `Int128`, `CobolDec`). Nested calls fold innermost first, and each is evaluated once: a call whose value has no literal keeps
  that value with its node, which the call around it reads. There is no second implementation of any function in the compiler, and the
  lowering needed no new project reference.
- **Same result type, by construction.** The constant has the type the call had, so a numeric MOVE, a COMPUTE operand, a condition and DISPLAY render from the same
  carrier, scale and size as before; only the call is gone. A result type with no literal (`CobolExact`, `CobolWide`) keeps the call.
- **What it never folds.** `RunUnit.TryRunAmbientFree` runs the body with no ambient run unit: a body that reads the run unit (the clock, the random sequence, the locale
  state, the last exception, the activation's edition, or the checking flag `ArgumentExceptions.ArgumentError` consults) is declined, and so is one that throws. So an
  argument breach (SQRT(-1), CHAR(0), MOD(5, 0), FACTORIAL(-1), an invalid date) keeps its run-time call and its EC-ARGUMENT-FUNCTION behaviour exactly (§2023:15.3 AR14);
  CURRENT-DATE, RANDOM, EXCEPTION-*, MODULE-NAME and YEAR-TO-YYYY without argument-3 are run-unit state and keep theirs; the LOCALE family is never in scope. A binary64
  body folds only when the runtime marks it `[CorrectlyRounded]` (`CorrectlyRoundedAttribute`): IEC 60559 fixes the bits of its basic operations, so a body made of those, of the
  exact software arithmetic and of the correctly rounded narrowing folds under NATIVE arithmetic (SQRT, PI, E, ABS, INTEGER, INTEGER-PART, FRACTION-PART, REM, MAX, MIN, SUM, MEAN,
  MEDIAN, MIDRANGE, RANGE, ORD-MAX, ORD-MIN, VARIANCE, STANDARD-DEVIATION, NUMVAL-F), as a `D` literal read back by bits; SIN, COS, TAN, ASIN, ACOS, ATAN, LOG, LOG10, EXP, EXP10,
  ANNUITY and PRESENT-VALUE call the platform math library, which IEC 60559 does not require to be correctly rounded, and keep the call. The mark's rule is structural: a marked body and everything it reaches may call only non-virtual runtime methods (walked) and BCL members that are a line of `TestData/correctly-rounded-bcl-members.tsv` and non-virtual; any delegate member, `ldftn`, `calli`, virtual, abstract or interface call, unlisted member or unresolved token is a finding, a constrained call is resolved from a closed value type or is a finding, a static field is read only when it is `initonly` and its type initializer is itself walked clean (a mutable static is a finding), and a listed member that takes an `IFormatProvider` passes only when the provider is loaded directly from `CultureInfo.InvariantCulture` or `NumberFormatInfo.InvariantInfo`. Static fields and providers are held tighter still. A load of a static field of a reference type is a finding unless the type is `string` or a sealed type of the runtime whose every instance field is `initonly` and itself passes (an array never does), because `initonly` fixes only the reference, not the elements or fields behind it; a store to a static is allowed only in its own type initializer. A provider load passes only when it is the instruction immediately before the call and neither it nor the call is a branch target or inside a handler or filter (`(c ? null : p) ?? InvariantCulture` is found). To pass, the tables became constant data (switch arms of constants for the exact powers of ten and for `Pow10.AsWide` and `FiveAsWide`, since a span over constant data allocates on every read in unoptimized code; a test recomputes every arm by `BigInteger.Pow`), `CobolBig.Pow10` calls `BigInteger.Pow` and `LowMask` became `UInt128.MaxValue`; no body stopped folding. A new body folds when it meets that rule. VARIANCE and STANDARD-DEVIATION fold in both their binary64 and exact-argument forms; RANDOM, PRESENT-VALUE and ANNUITY keep the call. Under a STANDARD arithmetic the float family is `CobolDec` and folds. A program with a non-identity collating sequence passes its `__COLLATE` table, which is a field and not a constant: ORD, CHAR and
  the string MAX/MIN keep the call there. Each fold also runs under three cultures and is declined if the value differs.
- **Held by** `unit:ConstantFoldDifferentialTests` (every call of `tests/WiseOwl.Cobol.Tests.Unit/TestData/intrinsic-fold-corpus.tsv`, compiled with and without the fold
  at 85, 2002, 2014 and 2023 and under each STANDARD arithmetic, run both ways and compared byte for byte; each raising call a program of its own; a call-by-call check that
  no runtime body is left in the generated C#; the corpus held to the catalog). kb/Work PB6898 records the decisions.

## Edge cases

- FUNCTION LENGTH / BYTE-LENGTH of a reference-modified operand x(s:l) is a RUNTIME value over the view (§2023:8.4.3.3.4 GR6 — the substring's own length; x(s:) ends where the item does); only fixed operands fold.
- FUNCTION LENGTH / BYTE-LENGTH of a group with an OCCURS DEPENDING table, dynamic-length items or dynamic-capacity tables beneath it is `VariableLengthGroupSum` (above) — the CURRENT extent/lengths/capacities, never the maximum; a type-name with an ODO subordinate IS the maximum (§2023:15.50.4 RV4a).
- MOVE ZERO to a numeric receiver = 0L; MOVE ZERO to an alphanumeric receiver = a '0'-filled string of the receiver width — same token, different materialization (must branch on receiver category).
- ALL literal repeat-to-width-then-truncate (§2023:8.3.3.6): ALL "AB" into a PIC X(5) = "ABABA" (repeat until ≥ width, truncate from the right), applied before any JUSTIFIED.
- NUMVAL (§2023:15.67), NUMVAL-C (§2023:15.68), NUMVAL-F (§2023:15.69) parse the spec-defined argument-1 content grammars. NUMVAL admits an optional leading sign (`+`/`-`) OR a trailing sign / `CR` / `DB`, a run of digits with an optional decimal separator; leading and trailing spaces are ignored, and from 2014 embedded spaces are ignored only where they precede the first digit (§2014:15.62.2 AR2; at 85 and 2002 the figure alone admits spaces, so a space after a lone decimal point is in error — `DialectBehavior.NumvalSpacesBeforeFirstDigitIgnored`); a `CR`, `DB`, or minus sign makes the result negative (§2023:15.67.3/§2023:15.67.4). NUMVAL-C additionally admits a currency string and grouping separators (r4a's `digit [ , digit ] ...`: a separator is admitted only as `, digit`, so one that no digit follows — `1,`, `1,,2`, `1,.5` — is the first character in error, or LENGTH + 1 at the end of the text; ANYCASE matches the currency through the ONE LOWER-CASE-without-LOCALE fold, `CobolLocale.LowerCase` under the module's CHARACTER CLASSIFICATION per §2023:15.57.4 RV3, exactly as FIND-STRING and SUBSTITUTE do) — the currency string is argument-2 when supplied, else the SPECIAL-NAMES CURRENCY SIGN or the default currency sign (§2023:15.68.3 AR3) — and the returned value ignores the currency string and any grouping separators preceding the decimal separator (§2023:15.68.4 RV2). NUMVAL-F additionally admits an `E±n` exponent (one-to-four-digit exponent, §2023:15.69.3; one to three digits at 2002, §2002:15.56.2 AR1, the scan's `exponentDigits` from `DialectBehavior.NumvalFExponentRules`). **A space never SPLITS a digit run in the NUMVAL-F form — neither the significand's nor the exponent's `n`**: §2023:15.69.3 AR5's "ignored" means a space contributes nothing where r1's figure admits one, not that the runs on either side join, so an interior space ends the run and §2023:15.95.4 RV1b 1 reports the first non-space character following it (`TEST-NUMVAL-F("1E+1 2345")` = 6, not 9). The grounds — r1's figure, rendered from the printed page, drawing `n` as one contiguous metavariable, and §2023:15.95.4 RV1b 1's unqualified "a string of numeric characters" against sub-notes 2/3/4's explicit "of the significand" — are recorded as a determination in CONFORMANCE.md §3, because the two readings give different answers. The period is the decimal separator; under DECIMAL-POINT IS COMMA the comma is the decimal separator (and, for NUMVAL-C, the period becomes the grouping separator). Under native arithmetic the total number of digits shall not exceed 31 (§2023:15.67.3 AR3 / §2023:15.68.3 AR6 / §2023:15.69.3 AR2), and under the 2002 ARITHMETIC IS STANDARD mode too, in both editions that have it (§2002:15.54.2 AR2; §2014:15.86.3 RV1 NOTE 2); STANDARD-DECIMAL's is 34. TEST-NUMVAL-F's magnitude leg (§2014:15.88.3 RV1 NOTE 6) is the scan's `capacityExponent`, from `ArithmeticModes.NumvalFCapacityExponent`: 6144 under standard-decimal, 999 under standard arithmetic from 2014 (its item reaches 10^1000 − 10^968, §2014:8.8.1.3.1.1), none under native arithmetic or at 2002. Each family's TEST- validator and value function are projections of ONE positional scan (`NvScan` / `NvfScan`) — the value path never pre-normalizes. **Every decision the scan takes as a PARAMETER carries a matching coverage obligation**: `commaMode`, `digitCap` and `anycase` are computed in the compiler (`FunctionSettings.CommaFlag` / `DigitCapFlag` / `AnycaseFlag`, over `ctx.Data.DecimalPointIsComma` and `ArithmeticModes.NumvalDigitCap`), and a unit test that passes one as a literal exercises the runtime scan and nothing left of it — so each (function, flag) pair needs a conformance golden compiling that function under the source construct that turns the flag ON, and preferably as a MIRROR PAIR, since a dead arm passes either half alone. `IntrinsicModeFlagCoverageDriftTests` derives the pairs from the renderer's own arms crossed with the catalog and fails until such a golden exists, so a new flag-taking arm cannot land unmeasured. In EVERY arithmetic mode and channel the value is the scan lifted EXACTLY to the SDIDI at the parsed scale (`NumvalDec/NumvalCDec/NumvalFDec`, §2023:15.4.1 + §2023:15.67.4 RV1 / §2023:15.68.4 RV1 / §2023:15.69.4 RV3), one shape (`ValueShape.Parse`) routing all three: NUMVAL and NUMVAL-C because their definitions fix the value with no mode qualification, NUMVAL-F because the implementor resolves §2023:15.69.4 RV2's native "approximation" to r3's exact value, so that no receiver shape, channel or mode changes what one reference returns (`NumvalFDouble` / `NumvalFSingle` survive only for the ACCEPT device transfer into a floating-point receiver). CONFORMANCE.md item 92 records the determination.
- BASECONVERT (§2023:15.12.3 AR2) reads EVERY character of argument-1, the space fill of a fixed-width item included (FUNCTION TRIM passes the digits alone): a space is no digit, and an argument with no digit raises rather than fabricating "0". Its digits are `0-9` + the UPPERCASE `A-F` only (§2023:15.12.3 AR2 names "the basic-letters A to F"; §2023:8.1.3.1 Table 1 makes basic letters the capitals — §2023:8.1.3.2 GR3a's case-insensitivity governs source text, not runtime data). CONVERT's HEX source (§2023:15.19.3 AR4) is screened the same way by one method, `ConversionFunctions.ConvertHexSourceViolation`: every character, the space fill included, shall be a hexadecimal digit, the defined term of §2023:3.98 ("where the letters A-F are equivalent to the letters a-f"), so the small letters are digits here, and their count even ("representing complete bytes"); the binder asks it of a literal source (COBOL1514) and the run time of the value. LOCALE-DATE and LOCALE-TIME read every character too (§2023:15.52.3 / §2023:15.53.3 AR1's exact lengths), so a run-time-length argument with trailing spaces raises. CONVERT's §2023:15.19.3 AR1 zero-length screen has a RUNTIME arm at the top of `Convert` (ISO 8.5.4's runtime zero-length shapes — a bind screen only sees the literal). CONVERT's source-format keys what argument-1's STORAGE must hold, and the static half of each rule is its REPRESENTATION, screened at bind through the ONE shared `OperandUsage.StaticUsageOf` (the usage axis class cannot express — Table 2 collapses the pointer usages, and class NUMERIC spans display digits and binary words): r4 = display or national usage, r5 = display (its NOTE — "distinct from simply requiring the string to be of class alphanumeric" — admits numeric and edited DISPLAY items), r6 = national, r7 = any usage EXCEPT index/message-tag/object-reference/pointer/function-pointer/program-pointer; the VALUE halves (digit validity, coded-set membership) are the runtime screens' territory, and §2023:15.12.3 AR1's display-or-national rule is the same axis BASECONVERT's argument-1 screen reads (`CheckBaseConvertArgs`, family 5a). CONVERT's ANY source reads the item's RAW STORAGE bytes (§2023:15.19.3 AR7 — "it is not necessary for the contents to be valid according to the usage") through the ONE storage channel `StorageImage.Of` (char==byte; each leaf shape delivers its documented representation — CONFORMANCE.md items 205/208/209/215, D-N1 UTF-16BE via `NationalImage.Bytes`, packed bits via `CobolBits.Pack`; float/COMP-5 leaves have no defined image and stage loud), and the §2023:15.19.4 RV2/r4 HEX legs hex THE SOURCE'S OWN BITS padded trailing with zero bits to a whole destination character — r2's 8-bit pad is materialized by the packed BIT image itself, r4's 16-bit pad is the odd-byte zero append (`"A" ANUM NAT HEX` = 4100; the destination keyword picks only the digit repertoire, never a re-encoding). Returned values are capped at the documented §2023:15.4 maximum, `TextFunctions.ReturnedValueMaximum` (the carrier ceiling, 1,073,741,791 character positions; CONFORMANCE.md row DOC-A.1-93), asked through ONE guard (`TextFunctions.ReturnedValueOverMaximum`) by every function whose returned value can outgrow its arguments (CONCAT, SUBSTITUTE, CONVERT, BASECONVERT, BOOLEAN-OF-INTEGER), raising EC-ARGUMENT-FUNCTION past it.
- **AN ARGUMENT'S LENGTH RULE HAS TWO HALVES, AND THE RUN-TIME HALF IS ONE METHOD.** The width predicates (`ArgPredicate.MinWidth`, `ArgPredicate.ExactWidth`, and `CheckRepertoireArgs` for DISPLAY-OF / NATIONAL-OF) refuse an operand whose width is static. The rest is known only to the run (a reference modification of a computed length, an ANY LENGTH or DYNAMIC LENGTH item, an OCCURS DEPENDING group, a function's result), and there every function with a length rule asks `IntrinsicArguments.LengthViolation`: exactly one position for ORD (§2023:15.70.3 AR1), argument-2 of DISPLAY-OF (§2023:15.26.3 AR2) and NATIONAL-OF (§2023:15.66.3 AR2) and argument-2 of TRIM (§2023:15.96.3 AR2); at least one for UPPER-CASE, LOWER-CASE, REVERSE and CONVERT; eight and six for LOCALE-DATE and LOCALE-TIME. It returns the breach in words, the rule cited in the activation's edition, and the caller hands it to the raise that carries its function's substituted result (next item). DISPLAY-OF and NATIONAL-OF ask it although their argument-2 never replaces a character: the rule is about the argument, whether or not the conversion needs it. SUBSTITUTE's zero-length arm rests on its own returned-value rule (§2023:15.87.4 RV1), FIND-STRING returns zero for an empty argument (§2023:15.37.4 RV5), and "shall not be a zero-length literal" (MAX, MIN, ORD-MAX, ORD-MIN, NATIONAL-OF argument-1, STANDARD-COMPARE) is about literals, so it has no run-time half.
- **THE SUBSTITUTED RESULT OF A REJECTED FUNCTION REFERENCE HAS EXACTLY THREE MECHANISMS, AND A GUARD PICKS ONE — it never writes its own**. §2023:15.3 AR14 (an argument rule violated) and §2023:15.4 (the returned value longer than the implementor's maximum) both hand the result to the implementor when checking is off, and CONFORMANCE.md rows `DOC-A.1-90` / `DOC-A.1-93` state the determination once. The NUMERIC half is `ArgumentExceptions.ArgumentError`'s own `return 0`; the TEXT half is the pair `ArgumentExceptions.ArgumentErrorZeroLength` and `ArgumentExceptions.ArgumentErrorSpaces(detail, positions)`, each raising through `ArgumentError` (one fatal path, one checking gate) and each returning ITS class value from the one holder `WiseOwl.Cobol.Runtime.Exceptions.ArgumentSubstitute` — which a `bool` screening predicate's caller reads directly, having already raised (`NumericTimeForm.SecondsOutOfStandardForm`, `DateTimeFunctions.OffsetOutOfRange`), so no site anywhere spells a literal. All three make the raise and its substitute ONE expression, which is the whole point: while they were two statements, `BooleanOfInteger` answered the one-position boolean `"0"` where its row-93 sibling `BaseConvert` answered the zero-length value, for the same determination, silently and for a user's program. **A guard is not free to choose** — the choice belongs to the STANDARD (§2023:15.87.4 RV1 states "the returned value is of zero length" outright) or to the ROW, and the call site cites which: row 90 gives `CHAR`/`CHAR-NATIONAL` **one space** because their length is fixed by the function rather than by the rejected argument, gives a boolean result the **zero value of the returned item** (`BOOLEAN-OF-INTEGER` with a bad argument-1 but a valid argument-2 — argument-2 zero positions), and gives the **zero-length value** wherever the returned LENGTH derives from the rejected argument (`FORMATTED-DATE`/`-DATETIME`/`-TIME`, `BASECONVERT`, and `BOOLEAN-OF-INTEGER` when argument-2 itself is rejected — §2023:15.13.4 RV1 makes argument-2 the length, so nothing survives). The `LOCALE-DATE` / `LOCALE-TIME` / `LOCALE-TIME-FROM-SECONDS` family is the third case the row now names: §2023:15.52.4 / §2023:15.53.4 / §2023:15.54.4 RV3 make the returned length depend on the LOCALE, which the rejection of argument-1 leaves intact, so the zero-length class does not reach it and the general "spaces" clause does — **one** space, on §2023:15.30.3 RV1's own answer for an alphanumeric function whose length is content-derived and whose content is absent, since L10's culture patterns fix no width once the value is gone. Their guards cite `CobolLocale.LocaleSubstitutePositions`, the one place that number is decided. `DISPLAY-OF` and `NATIONAL-OF` with a rejected argument-2 take the same clause with a width to fill: rule 4 of each makes the returned length argument-1's, so the answer is that many spaces. ⛔ The difference is invisible through a MOVE (§2023:14.6.8.5 space-fills the receiver from a zero-length sender), which is how the wrong answer survived a year behind a green golden; every witness for this determination therefore reads the reference DIRECTLY — a bracketed DISPLAY (§2023:14.9.11.4 GR1) beside a `FUNCTION LENGTH` read-out (§2023:15.50.4 RV3), in `conformance:cases/A.1-Implementor-defined-language-element-list/pb470_locale_argument_substitute` and its 2002 twin.
- Out-of-domain math (ACOS/ASIN of |x|>1, SQRT of negative, LOG of ≤0) → EC-ARGUMENT-FUNCTION with a defined default result (legacy returns 0) rather than a .NET exception. ⛔ **AN ARGUMENT-DOMAIN RULE IS DECIDED ON THE EXACT OPERAND, BEFORE THE binary64 CONVERSION — never inferred from a NaN, and never tested on the double.** §2023:15.3 AR14 is about the ARGUMENT's value, and the double a body computes on is not that value: a correctly-rounded conversion moves a value ACROSS a bound (`1.000000000000000001` in a `PIC 9V9(18)` item becomes 1.0, so `ASIN` answered π/2 under armed checking and raised nothing; a legal PRESENT-VALUE rate `-0.99999999999999999999` becomes the illegal −1.0; an SDIDI's `CobolDec.ToDouble` underflows a tiny negative to `−0.0`, which a `x < 0` test admits). So the seven §15.x.3 "The value of argument-1 shall be …" rules of the binary64 family — ACOS/ASIN §2023:15.8.3/§2023:15.10.3 AR2 [−1, +1], SQRT §2023:15.84.3 AR2 and ANNUITY §2023:15.9.3 AR2 [0, ∞), LOG/LOG10 §2023:15.55.3/§2023:15.56.3 AR2 (0, ∞), PRESENT-VALUE §2023:15.74.3 AR2 (−1, ∞) — are ONE catalog column (`IntrinsicSig.Domain` + `DomainRule`), applied by ONE renderer seam (`Binary64FunctionRenderer.DomainArg` → `DomainScreen`) through ONE runtime screen per carrier (`NumericArguments.DomainScaled` on the exact scaled integer, `DomainDec` on the SDIDI, `DomainReal` on a value that is already a binary64; a whole-range body's exact operand takes `DomainDecAdmitted`, the same predicate returning the admitted carrier instead of its binary64). ⛔ **The table(ALL) lead is argument-1 too:** PRESENT-VALUE's rate as the first element of an ALL is screened on the element's exact carrier inside the enumeration (`IntrinsicArguments.AllArgs`'s `lead` lambda), never on the enumerated binary64. ⛔ **And the screen is not the only reader that must see the exact value:** PRESENT-VALUE's EAE (§2023:15.74.4 RV1) divides by `1 + argument-1`, which CANCELS at the r2 bound, so the body takes the DISCOUNT BASE rather than the rate — `FinancialFunctions.PresentValueBase` forms `1 + rate` on the exact carrier (`CobolDec.Add` after `DomainDecAdmitted`; a float rate's own binary64 is exact there by Sterbenz) and only then narrows. From the narrowed rate the legal −0.99999999999999999999 made a base of 0 and a value of ±∞ where §2023:15.4.1 asks for an approximation of 100·10^20. A rejected argument raises and becomes NaN, so the body's NaN reaches the one §2023:15.3 default in `RealResult`. ⛔ **Only a domain row's result is read for that NaN** (`Binary64FunctionRenderer.DomainScreenedResult`): a NaN argument fails every domain screen (it satisfies no bound the rule states, §2023:15.3 AR14), so a domain row's NaN result always means a rejected argument, while any other row's NaN result is a NaN argument carried through (`FUNCTION MAX (X Y)`, `FUNCTION EXP (X)`, X a NaN FLOAT-LONG item) or, below COBOL-2023, a function with no value for its argument (`FUNCTION SIN (X)`, X an infinity). From COBOL-2023 the bodies whose returned-value rule gives no value for an infinity or a NaN (SIN, COS, TAN, ATAN, INTEGER, INTEGER-PART, FRACTION-PART, REM, ABS, SIGN) set EC-ARGUMENT-FUNCTION for "an incorrect value ... for the returned value" (§2023:15.3) through the one check `NumericResults.NoReturnedValue` and return 0. That value's reference is §2023:14.6.13.2 GR3's EC-DATA-NOT-FINITE, raised at the argument (`CobolFloat.Sending`), and with that checking off it transfers unchanged (DOC-A.1-70): a float receiver gets the NaN, a fixed-point one zero, a relation compares false, and no EC-ARGUMENT-FUNCTION is set. `FromDouble` therefore has no NaN screen of its own. The bodies carry NO domain test of their own, and `IntrinsicArgumentDomainDriftTests` derives the column from the standard's rule text, so a row with such a rule cannot omit it. (The Dec twins — `SqrtDec`, `AnnuityDec`, `PresentValueDec` — test their CobolDec argument exactly and are unaffected.) `Sqrt` carries `Math.Abs` on the result, because §2023:15.84.4 RV4 makes the native returned value **the absolute value** of the approximation and IEC 60559 mandates `sqrt(−0) = −0` exactly so that sqrt is *not* the absolute value there — `−0.0` is a legal argument-1 that a COMP-1/COMP-2 item reaches by ordinary underflow, and the unquantized float channel renders it WITH its sign. §2023:15.86.4 RV1's expression, `(FUNCTION SQRT (FUNCTION VARIANCE (argument-list)))`, is composed from those two FUNCTION bodies in both carriers rather than re-decided through a bare `Math.Sqrt` / `CobolDec.Sqrt`, so STANDARD-DEVIATION inherits both rules.
- FACTORIAL(n) and INTEGER-OF-BOOLEAN have values their argument's size does not bound (§2023:15.36.4 RV1, §2023:15.45.4 RV1), and neither rule sets a limit. `IntrinsicResultType.ValueMayLeaveCarrier` decides from the argument's description whether the value can pass Int128 (a literal above 33, or an item of two digits or more, for FACTORIAL; more than 127 positions, or a length only the run time knows, for INTEGER-OF-BOOLEAN), and the call then runs on the `…Exact` body natively, on the SDIDI under a standard mode. FACTORIAL raises EC-SIZE-OVERFLOW only past the published range (DOC-A.1-179); a negative argument is EC-ARGUMENT-FUNCTION with the default 0.
- RANDOM with vs without a seed argument — seeded form is deterministic per-call, unseeded shares one generator; the optional-trailing-arg arity must be modeled so the no-arg and one-arg forms both bind.
- FUNCTION WHEN-COMPILED (§2023:15.99.3 RV1) and CURRENT-DATE (§2023:15.21.3) share the SAME 21-character structure: `YYYYMMDDHHMMSShh` in positions 1-16 followed by the UTC-offset subfield in positions 17-21 (position 17 = `+`/`−`/`0`, positions 18-19 = offset hours, positions 20-21 = offset minutes). WHEN-COMPILED carries the compilation timestamp, CURRENT-DATE the run-time clock; both are nondeterministic and both route through the injectable clock (the ONE `DateTimeFunctions.Format21` formatter), so conformance tests must inject a fixed clock.
- ADDRESS OF and SET … TO ADDRESS OF produce a ManagedPointer (managed ref), never a numeric address — and SET … TO NULL (the predefined address, an identifier — not a figurative constant) sets it to the null ManagedPointer, semantically distinct from LOW-VALUE. NULL is no intrinsic-function argument (§2023:8.4.3.10.3 SR1 lists only the function-PROTOTYPE activation), so `FUNCTION LENGTH(NULL)` is COBOL2576.
- DAY-OF-WEEK ordinal: COBOL is 1=Monday..7=Sunday, .NET DayOfWeek is 0=Sunday — the (+6)%7+1 remap is easy to get wrong.
- HIGH-VALUE used in a comparison vs in a MOVE: as a MOVE source it fills the receiver width with U+FFFF; in a comparison it compares as the highest ordinal — both fall out of the U+FFFF mapping + ordinal Compare, in both classes (D5).
- INITIALIZE skips FILLER by default but INITIALIZE … REPLACING / WITH FILLER changes that; REDEFINES subordinates and items with the wrong category for the REPLACING clause are skipped (§2023:14.9.20.4 GR5).
- Nested intrinsic calls as arguments (e.g. ACOS(FUNCTION ACOS(D/D))) — natural grammar recursion since P7 Step 12 (`functionCall` is a `primaryExpression` alternative inside the argument's `arithmeticExpression`).

## ISO citations

- ISO/IEC 1989:2023 §15 Intrinsic functions (the function library)
- §2023:15.2 Types of functions — alphanumeric / boolean / national / numeric / integer / index (THE return-type classification, the spine of the binding model)
- §2023:15.3 Arguments — number of arguments may be zero, one, more, or variable (the arity model)
- §2023:15.3.1 Format arguments to international date and time functions (date/time intrinsic formats)
- §2023:15.3 — table(ALL) subscript ("When ALL is specified as a subscript, the effect is as if each table element … were specified"): each occurrence passed as a separate argument
- §2023:15.50 FUNCTION LENGTH — number of character positions in argument-1 (distinct from LENGTH OF byte size)
- §2023:15.50.4 — FUNCTION LENGTH of a variable-length (ODO) group uses the current depending value
- §2023:8.3.3.6 Figurative constant values — ZERO/SPACE/QUOTE/HIGH-VALUE/LOW-VALUE/ALL/symbolic, including the repeat-to-width-then-truncate rule and the highest/lowest-ordinal definition of HIGH/LOW-VALUE
- §2023:8.4.2 — data category of a PICTURE (drives the result-category and figurative materialization)
- §2023:14.9.20 INITIALIZE — REPLACING / TO VALUE / DEFAULT / FILLER handling
- §2023:14.9.25 MOVE — alphanumeric/numeric move rules reused by intrinsic results and figurative stores
- §2023:14.9.42 STOP RUN / run-unit termination — RETURN-CODE as exit code
- §2023:8.8.1 — arithmetic operates on the algebraic VALUE of operands (intrinsic numeric results align scales through the same engine)

## Open questions (resolved in `DESIGN.md` §18)

- Confirm the return-type discipline: should ANY intrinsic internal use decimal, or is long (exact)/double (float)/Int128 (wide) strictly sufficient? Recommendation: never decimal — exact-numeric via unscaled long+scale, float via double, wide via Int128. Owner already banned default decimal/BigInteger; confirming this extends to intrinsic INTERNALS.
- Confirm LENGTH OF / FUNCTION BYTE-LENGTH semantics under the byteless model: fold to a compile-time PIC+USAGE byte size kept in PicInfo, kept distinct from FUNCTION LENGTH (character positions). Is a synthesized compile-time byte-size table acceptable (vs declaring LENGTH OF unsupported until G6's byte boundary)?
- HIGH-VALUE/LOW-VALUE character mapping: RESOLVED by owner decision kb/Work R52 — U+FFFF/U+0000 in both classes; the byte 0xFF on a byte medium (D5).
- Scope confirmation: SCREEN SECTION, REPORT WRITER, and JSON/XML GENERATE/PARSE are designed only to the seam (registers reserved, deferred to their own subsystems). Confirm they are NOT part of this subsystem's graded deliverable.
- RETURN-CODE ownership: this design models it as a synthesized static long; the control-flow/CALL subsystem must write it on CALL RETURNING/GOBACK and the process exit code must read it. Confirm that cross-subsystem contract so two designs do not each create a RETURN-CODE field.
