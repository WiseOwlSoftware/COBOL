# WiseOwl COBOL — ISO/IEC 1989:2023 Conformance Plan (LEDGER — the M2/M3/M4 post-85 feature catalog)

This document is the catalog of post-85 features (§3): M2 is COBOL-2002, M3 COBOL-2014, M4 COBOL-2023. Each item names
its feature, its spec reference and its severity. It is a feature list, not a status record: the ☑/◐/🐛 marks and the
recipes and file paths beside them do not describe the `src/WiseOwl.Cobol.*` compiler. A feature counts as done only when
it is implemented there per its `docs/*_DESIGN.md` deep-dive and the ISO spec, with BOTH per-edition obligations: the
complete spec behavior, AND the rejecting diagnostic under every `--std` edition that lacks it (`docs/VERSION_TEST_MATRIX_DESIGN.md`
over `docs/VERSION_CHANGE_REFERENCE.md`). Live state is `docs/REARCHITECTURE_PLAN.md` §0 and `kb/Work/`; the per-track
reconciliation against the compiler is `docs/PHASE4_RECONCILIATION.md`.

**Status legend:** ☐ todo · ◐ partial · ☑ done · 🐛 = a *correctness* defect (silent wrong result), not just a missing
feature.

## 3. Work-breakdown — the catalog

Each item: **ID** · feature · spec ref · severity · tractability · current state · recipe (files) · deps.

### 3.1 M2 — User-defined functions (finish the workstream)

- ☑ 🐛 **M2-UDF-1 — General inline UDF invocation (DONE — DEVLOG 372).** `FUNCTION user-name(args)` inside a
  larger expression now evaluates correctly (was silently 0). Implemented via runtime helper
  `CobolProgramRegistry.InvokeNumericFunction` (scratch RETURNING buffer + Resolve + Invoke + DecodeNumeric) so
  the inline emit only builds the args array; a Compilation pre-pass builds the signature registry
  (`SemanticModel.UserFunctionSignatures` = name → RETURNING length+PIC); `IrUserFunctionCall` +
  `ExpressionLowerer` routing. Verified `COMPUTE R = FUNCTION DOUBLER(X) + 1` → 43. Conformance:
  `conformance-suite/cases/_unassigned/udf_inline_expression`. **NOTE:** applies when every argument is a storage location;
  literal/arith args are M2-UDF-2 below.
- ☑ 🐛 **M2-UDF-2 — Literal / arithmetic-expression arguments (DONE — DEVLOG 374).** `FUNCTION FOO(5)` /
  `FOO(A + 1)` now evaluate correctly (were silently 0). The Compilation pre-pass also records each function's
  USING-parameter signatures (`SemanticModel.UserFunctionParameterSignatures`); `IrUserFunctionArg` carries either
  a location (BY CONTENT) or a value + the target parameter's length/PIC; the emit encodes a value argument via
  `CobolProgramRegistry.EncodeFunctionArg` (`PicRuntime.EncodeNumeric`). Verified `DOUBLER(5)` = 10,
  `DOUBLER(4+1)` = 10. Conformance `conformance-suite/cases/_unassigned/udf_value_args`. **The UDF correctness chapter
  (M2-UDF-1 + M2-UDF-2) is closed for numeric functions** — and, in the GREENFIELD (P10 Step 9, DEVLOG 859),
  the **category-carrying RETURNING channel** extends it to alphanumeric / numeric-edited / national /
  image-form-group results (every leaf `DataItem.ElementImageCapable` — character-stored or a pinned numeric
  byte form: zoned DISPLAY, binary, packed, COMP-5, IEEE float, INDEX) (§2023:8.4.3.2.4 GR1; golden
  `udf_returning_categories`, greenfield-only — the legacy carries only numeric results);
  every other RETURNING category — float, boolean, index, data-pointer, object-reference and strong-typed /
  REDEFINES / variable-length groups — is carried too.
- ☐ **M2-UDF-3 — Separate-compilation user functions (prototypes).** Caller + function in different translation
  units. *Medium.* §2023:8.13 external repository + function-prototype. *Current:* caller and function must share one
  compilation group. *Recipe:* function-prototype definitions in the caller (or an external repository registry).
- ☐ **M2-UDF-4 — Bind REPOSITORY FUNCTION specifiers.** Enable `REPOSITORY. FUNCTION ALL INTRINSIC` (call
  intrinsics without the `FUNCTION` keyword) + named function specifiers. *Medium (parser ambiguity: `name(args)`
  vs subscript).* *Current:* REPOSITORY parses but specifiers are inert. §2023:12.3.8.

### 3.2 M2 — Data types

- ☑ 🐛 **M2-DATA-1 — `USAGE BINARY-CHAR/SHORT/LONG/DOUBLE [SIGNED|UNSIGNED]` (DONE — DEVLOG 380).** §2023:13.18.60.
  4 new `UsageKind` markers (BinaryChar/Short/Long/Double) + `SIGNED`/`UNSIGNED` reserved words + `binarySign`
  grammar; FieldSizeCalculator 1/2/4/8 bytes; `StorageLocation` synthesizes a COMP-5 descriptor (explicit width
  + TotalDigits 3/5/10/19-or-20 + sign); `DataSymbol.IsUnsignedBinary`/`IsFixedWidthBinary`; PicUsageResolver/
  RecordLayoutBuilder/SemanticBuilder threaded. Runtime COMP-5 codec extended to 1-byte (sbyte/byte) — no PIC'd
  COMP-5 is ever 1 byte. Verified BC=127/-128, BCU=255, full-width SHORT/LONG/DOUBLE, COMPUTE. Conformance
  `conformance-suite/cases/13.18.60-USAGE/binary_usage`.
- ☑ **M2-DATA-2 — `USAGE FLOAT-SHORT / FLOAT-LONG / FLOAT-EXTENDED` (DONE — DEVLOG 376, 377).** Aliased onto
  COMP-1/COMP-2 (3 edits each: lexer tokens + usageKeyword/bare-form alts + `UsageMapper.FromUsageKeyword`
  FLOAT-SHORT→Comp1 / FLOAT-LONG→Comp2 / FLOAT-EXTENDED→Comp2). FLOAT-EXTENDED maps to double (.NET has no
  native 128-bit float — documented approximation; a true soft-float quad path is out of scope). Verified
  10.5*2=21, 100.25*4=401, 250.5*2=501. Conformance `conformance-suite/cases/13.18.60-USAGE/float_usage` (all three usages).
- ☑ **M2-DATA-3 — National data (CORE DONE — DEVLOG 383).** `USAGE NATIONAL` + `PIC N(n)` (UTF-16, **2
  bytes/char**), `N"…"`/`n'…'` literals, and the full data-movement surface: MOVE national←national
  (left-justify, U+0020 pad, right truncate, JUSTIFIED RIGHT), national↔alphanumeric and numeric→national
  conversion (Latin-1 subset), figurative/literal **VALUE**, **MOVE SPACE / INITIALIZE** (national-space
  fill), **DISPLAY** (UTF-16 decode), and **national comparison** (field=field, field=literal). Single sizing
  pipeline (`ComputeStorageLength` doubles for `IsNationalLike`); `NATLIT` lexer token + `nonNumericLiteral`
  + binder; `USAGE NATIONAL`→`UsageKind.National` (category drives behavior); runtime `WriteNationalChars`/
  `MoveNationalToNational`/`MoveStringLiteralToNational`/`MoveAlphanumericToNational`/`MoveNumericToNational`/
  `MoveNationalToAlphanumeric[Edited]`/`CompareNational`/`CompareNationalToString`/national arm in
  `MoveFigurativeToField`; emit-time category dispatch in `CilDataEmitter`/`CilComparisonEmitter`/`CilEmitter`
  (VALUE). **An adversarial review (3 agents) caught that the first slice silently corrupted national↔alpha
  MOVE, figurative/VALUE/INITIALIZE fill, and comparison — all fixed before commit.** Conformance
  `conformance-suite/cases/13.18.40-PICTURE/national_data` (13 assertions); NATIONAL-EDITED is implemented (`pb492_national_edited` at 2002, 2014 and 2023). **Deferred:** `NX"…"`, full
  implementor correspondence + `EC-DATA-CONVERSION` (Latin-1 only), collating-sequence national compare,
  ref-mod ×2 byte adjustment, INSPECT-national.
- ☑ **M2-DATA-4 — Boolean & bit data (CORE DONE — DEVLOG 386).** `PIC 1(n)` / `USAGE BIT` (one byte/position,
  ASCII `'0'`/`'1'`), `B"…"`/`b'…'` literals, and the full data surface: MOVE boolean←boolean (`'0'` fill / right
  truncate / JUSTIFIED), literal/figurative-ZERO **VALUE**, **MOVE ZERO / INITIALIZE** (boolean zero), **DISPLAY**,
  **comparison** (field=field, field=literal), and **JUSTIFIED RIGHT** (§2023:13.18.32 — the fix also un-deadened
  national JUSTIFIED). A 2-agent adversarial review caught + fixed three defects before commit: non-boolean VALUE
  corruption (§2023:13.18.63 GR10 → CBL1002), a boolean nested in a COMPUTE tree read as numeric (→ CBL2601, recursed),
  and JUSTIFIED wrongly rejected on boolean/national (CBL0803). Conformance `conformance-suite/cases/13.18.32-JUSTIFIED/boolean_data`.
  **Deferred:** bit operators B-AND/B-OR/B-XOR/B-NOT (reserved-word collision; needs the XOR wiring pattern),
  `BX"…"`, true bit-packing, GROUP-USAGE BIT, boolean↔non-boolean compare strictness, boolean ref-mod, the broader
  alphanumeric/national-in-COMPUTE latent hole, uninitialized-boolean=0x20 (matches the National precedent).
  - **Investigated first-slice recipe (workflow `m2-data4-boolean-investigation`) — mirrors the
    National build (DEVLOG 383) almost exactly.** Corpus-checked clean: NIST has no `PIC 1`, no `USAGE BIT`, no
    real `B"…"` (only `"B"` strings → STRINGLIT). **Storage model:** 1 byte per boolean position holding ASCII
    `'0'`/`'1'` — spec-permitted (§2023:13.18.40.4 R14: a boolean char "may be represented … as an alphanumeric
    character"); simplest correct; true bit-packing (§2023:8.5.1.6.3) deferred. So boolean ≈ "alphanumeric with `'0'`
    fill + a distinct category + no DISPLAY trim". **Touch (mirror National):** (1) `PicDescriptor.cs` add
    `CobolCategory.Boolean` + `IsBooleanLike()` + `UsageKind.Bit`; (2) `PicDescriptorFactory.cs` add a
    `hasBooleanChars` flag + `case '1'` (integerDigits += count) + category lattice (Boolean when only `'1'`);
    sizing = 1 byte/position (default arm, no multiplier); (3) `PicUsageResolver.cs` set `isBool` from category,
    add `'1'` to `IsValidPicSymbol`, map `"BIT"`→`UsageKind.Bit`, route `picString==null && usage==Bit`→Boolean;
    (4) `CobolData.g4` `usageKeyword += BIT`; (5) `CobolLexer.g4` add `BIT` token + `BOOLLIT : 'B' '"' [01]+ '"' |
    'B' '\'' [01]+ '\''` (before IDENTIFIER, maximal-munch safe); (6) `CobolExpressions.g4` `nonNumericLiteral +=
    BOOLLIT`; (7) `ExpressionBinder.BindNonNumericLiteral` BOOLLIT→`BoundLiteralExpression(text, Boolean)` (strip
    `B`+quotes; no doubled-quote); (8) `SemanticBuilder` VALUE-clause BOOLLIT extraction (mirror the NATLIT arm);
    (9) `CategoryCompatibility` add `(Boolean,Boolean)` move pair + `IsBooleanFamily` + comparison case; (10) **the
    full dispatch surface up front (National-review lesson):** runtime `MoveBooleanToBoolean` (`'0'` fill/right
    truncate), `MoveStringLiteralToBoolean`, `CompareBoolean`/`CompareBooleanToString` (`'0'` pad), boolean arm in
    `MoveFigurativeToField` (ZERO/`'0'`), `GetDisplayString` boolean branch (show raw `'0'`/`'1'`, **no TrimEnd**),
    `MoveBooleanLiteralToOccursField` (VALUE); emit dispatch in `CilDataEmitter.EmitMoveFieldToField` +
    `EmitMoveStringToField`, `CilComparisonEmitter`, `CilEmitter` VALUE-init, and INITIALIZE-default in
    `DataMovementLowerer`. **Conformance** `conformance-suite/cases/13.18.32-JUSTIFIED/boolean_data` covering literal/MOVE/VALUE/
    INITIALIZE/DISPLAY/compare. **Defer:** `BX"…"` hex, **bit operators B-AND/B-OR/B-XOR/B-NOT** (corpus-collision
    risk — `B-NOT` seen as an identifier in a unit test; needs careful reserved-word handling + the XOR-operator
    wiring pattern, DEVLOG 375), true bit-packing, GROUP-USAGE BIT, SET cond-name interplay.
- ☑ **M2-DATA-4b — `&` concatenation expressions (DONE).** ISO §2023:8.8.3:
  the `&` operator joins alphanumeric (incl. `X"…"` hex) / national / boolean literals and figurative
  constants into ONE literal; §2023:8.8.3.3 GR3 makes the result a compile-time literal usable anywhere a literal
  of its class may appear — implemented in the greenfield `src/WiseOwl.Cobol.*` as the `Binding/ConcatFolder.cs`
  fold (NO runtime operator; no emitter leg) — operands include a constant-name and a symbolic-character, and the
  class is folded pairwise per §2023:8.8.3.3 GR1 — with the §2023:8.8.3.2 SRs as `COBOL1540/1541/1545`
  (a word standing for no literal `COBOL2473`; §2023:12.3.7.3 SR11's symbolic-character operand `COBOL2474`), the
  `concat-operator-2002` VersionConformancePass parse-arm gate (0900 at `--std 85`), the enabled
  `conformance-suite/cases/8.8.3-Concatenation-expressions/literal_concat` golden (+ `concat_below_2002` / `concat_class_mismatch` negatives)
  and the active version-matrix row. Never existed in the legacy engine (GreenfieldOnly).
- ◑ **M2-DATA-5 — Pointers & based addressing. PHASE-1 DONE (DEVLOG 389); Phase-2 = managed .NET refs, done in the data-model Stage 4 (NOT gated).** **[A] HIGH.**
  **Phase-1 COMPLETE:** `USAGE POINTER` (8-byte opaque handle, no PIC), `NULL`, `SET p TO NULL` / `SET p TO q`,
  `= NULL` / `NOT = NULL` / `= q` equality; pointer↔non-pointer MOVE rejected (CBL0901); `VALUE` on a pointer
  rejected (CBL1002); default INITIALIZE leaves a pointer unchanged. Conformance `tests/conformance/2002/
  pointer_data`. Lean reuse: SET→MOVE, NULL→0x00 figurative fill, `= NULL`→figurative compare, `= q`→
  `IrStringCompare` (no new IR nodes). **Phase-2/3 → MANAGED .NET REFERENCES (the ADR's `ManagedPointer` — GC-tracked
  `Owner`, no native heap / no handle table; the `PointerRegistry` design is REJECTED — SETTLED, NOT owner-gated,
  owner directive DEVLOG 428), to be built in the data-model migration's Stage 4:** `ADDRESS OF` / `SET ADDRESS OF`
  / `SET … UP/DOWN BY` / `BASED` deref → then `ALLOCATE`/`FREE` (M2-PROC-5) — all on `ManagedPointer`, no `GCHandle`
  pinning / native memory.
  Also deferred: ordering-operator rejection on pointers (`< >` compile to a byte-compare today; invalid input),
  PROGRAM-/FUNCTION-POINTER distinctions, and updating/removing the orphaned `LoweringTable` (no Pointer cases).
  **Phase-1 is thin standalone** — every pointer can only be NULL until ADDRESS OF/ALLOCATE exist. §2023:13.18, §2023:14.9.
  - **Investigated first slice (handoff audit) — the audit's RECOMMENDED next pick** (foundational +
    smallest Phase-1, no grammar ambiguity). Current state: `UsageKind.Pointer` enum value exists but is **inert**
    (no grammar for ADDRESS OF/SET ADDRESS OF/BASED/NULL, no bound pointer node); `ManagedPointer` exists but is
    used only for CALL BY REFERENCE/CONTENT, not USAGE POINTER. **Phase-1 slice:** `USAGE POINTER` (alias all
    three pointer usages) → 8-byte opaque **handle** storage; `NULL` literal = handle 0; `SET p TO NULL`; pointer
    `= NULL` comparison. (Phase-1 used an opaque 8-byte handle for NULL/equality only.) **Phase-2/3 (the data-model
    Stage 4) → managed .NET references (`ManagedPointer`):** `SET ADDRESS OF` / `SET … UP/DOWN BY`, `BASED` deref, then
    `ALLOCATE`/`FREE` (M2-PROC-5) — all GC-tracked managed refs, NO `GCHandle` pinning / native memory / handle
    table. (PointerRegistry REJECTED; SETTLED, NOT gated — DEVLOG 428.)
  - **Turnkey Phase-1 implementation map (workflow `m2-data5-pointers-p1-investigation`).** Phase-1
    (POINTER 8-byte handle + NULL + SET p TO NULL + SET p TO q + `= NULL`/`= q` equality) is standalone; Phase-2
    dereference (ADDRESS OF/BASED) uses **managed .NET references** (`ManagedPointer`) in the data-model Stage 4 — the
    `PointerRegistry` design is REJECTED (settled, NOT gated; DEVLOG 428). NULL = handle 0 = 8 zero bytes. **Spec corrections to the slice above:** (a) **`VALUE NULL` is PROHIBITED on
    pointer items** (§2023:13.18.63.3 SR9: the USAGE FUNCTION-POINTER, MESSAGE-TAG, OBJECT-REFERENCE and PROGRAM-POINTER phrases) — do NOT implement it; instead REJECT a VALUE clause on a pointer (mirror the
    boolean VALUE check). (b) Comparison is **equality only** (= / NOT =), operands same category or NULL.
    **Lean approach — reuse existing machinery, minimal new code:** model pointer as `CobolCategory.Pointer`
    (8 bytes); **SET p TO NULL / SET p TO q → lower as a MOVE** in `BindSetToValue` when the target is a pointer
    (NULL figurative → `MoveFigurativeToField` default fills 0x00×8 since `FigurativeToByte(Null)=0x00`; pointer←
    pointer → an 8-byte byte-copy), bypassing the numeric index-set path; **`IF p = NULL` reuses the
    figurative-comparison path** (NULL→0x00 fill, like LOW-VALUE — verify `EmitLocationVsFigurative` handles
    `FigurativeKind.Null`→0x00) and **`IF p = q` reuses `IrStringCompare`** (byte compare, correct for equality on
    equal-length 8-byte handles) — so **no new IR/runtime compare nodes needed**. **Touch:** (1) `PicDescriptor.cs`
    add `CobolCategory.Pointer` (+ optional `IsPointerLike()`); `UsageKind.Pointer` already exists. (2) 8-byte
    sizing at the 4 sites (mirror BinaryDouble=8): `FieldSizeCalculator.ComputeElementSize` (`Pointer`→8),
    `PicDescriptorFactory.ComputeStorageLength` (`case Pointer`→8), `StorageLocation`/`CompilerPicDescriptorFactory`
    synth an 8-byte non-numeric descriptor (category Pointer), `RecordLayoutBuilder.MapToIrType` (`Pointer`→
    ByteArray). (3) `PicUsageResolver.ResolveForDataItem` `picString==null && usage==Pointer`→category Pointer.
    (4) `CobolExpressions.g4` add `NULL_` to `figurativeConstant`; `ExpressionBinder.BindFigurativeConstantExpression`
    `NULL_`→`BoundFigurativeExpression(FigurativeKind.Null)` (both exist; `NULL_` token currently used only in
    `objectReference` — disambiguate by target category, no grammar conflict). (5) `DataStatementBinder.BindSetToValue`
    pointer-target → emit a `BoundMoveStatement` (+ reject SET p TO a non-pointer/non-NULL). (6) `CilDataEmitter
    .EmitMoveFieldToField` `(Pointer,Pointer)`→8-byte byte copy; ensure `MoveFigurativeToField(Null)` over a pointer
    fills 0x00×8. (7) `CategoryCompatibility` add `(Pointer,Pointer)` move + comparison + `IsPointerFamily`.
    (8) `ConditionLowerer` route pointer Location/Location → `IrStringCompare`; handle pointer vs NULL figurative.
    (9) `DataItemClassifier.ValidateValueClause` REJECT a VALUE on a pointer item. (10) restrict pointer comparison
    to = / NOT = (reject ordering). Conformance `conformance-suite/cases/13.18.60-USAGE/pointer_data` (declare, SET TO NULL, = NULL
    YES, two NULLs equal). **Note:** Phase-1 is thin standalone (every pointer can only be NULL until ADDRESS OF/
    ALLOCATE exist) — its value is the foundation; the useful Phase-2 (dereference) is the owner-gated design decision.

### 3.3 M2 — Arithmetic & configuration

- ◑ 🐛 **M2-ARITH-1 — `ROUNDED MODE` (all 8 modes DONE — DEVLOG 379).** All eight modes (AWAY-FROM-ZERO,
  NEAREST-AWAY-FROM-ZERO, NEAREST-EVEN, NEAREST-TOWARD-ZERO, PROHIBITED, TOWARD-GREATER, TOWARD-LESSER,
  TRUNCATION) implemented in `PicRuntime.RoundToIntegerByMode` + per-statement `ROUNDED MODE IS …`
  (new mode reserved words, `roundedPhrase` grammar, `BindRounded`, `BoundArithmeticTarget.RoundingMode`,
  lowerer threads the mode int — IR/emit were already mode-agnostic). Conformance
  `tests/conformance/2002/rounded_modes`; CORRESPONDING `ROUNDED MODE` also DONE (DEVLOG 382,
  `tests/conformance/2002/corresponding_rounded_mode`). **Follow-ups:** (1) ☑ **DONE (DEVLOG 391)** — OPTIONS
  `DEFAULT ROUNDED MODE` now sets the bare-ROUNDED default: `SemanticBuilder.VisitOptionsParagraph` token-scans
  the OPTIONS blob for `DEFAULT ROUNDED [MODE] [IS] <mode>`, `Compilation` transfers it to
  `SemanticModel.DefaultRoundingMode`, `BindRounded` (now instance) returns it for a bare ROUNDED; per-statement
  `MODE IS` still overrides. Conformance `options_default_rounded`. (2) ☐ PROHIBITED → raise EC-SIZE-TRUNCATION
  on an inexact result — **blocked on the EC framework (M2-PROC-4)**; needs the arithmetic store paths to detect
  precision loss. §2023:14.9.4, §2023:11.9.6.
- ◑ **M2-ARITH-2 — Apply remaining OPTIONS clauses.** `DEFAULT ROUNDED MODE` is now **applied** (DEVLOG 391, see
  M2-ARITH-1 follow-up #1 — the OPTIONS token-scan + `SemanticModel.DefaultRoundingMode` infrastructure is in
  place). Still recognize-and-ignore: `ARITHMETIC IS STANDARD/STANDARD-BINARY/STANDARD-DECIMAL`,
  `INTERMEDIATE ROUNDING`, `FLOAT-BINARY/DECIMAL DEFAULT`, `ENTRY-CONVENTION`. *Medium–large* (standard arithmetic
  is a real intermediate-precision change). §2023:11.9.

### 3.4 M2 — Procedure-division statements

- ☑ 🐛 **M2-PROC-1 — `INITIALIZE … TO VALUE` / `THEN TO DEFAULT` / `WITH FILLER` (DONE — DEVLOG 381).** §2023:14.9.20.
  Binder now captures all three phrases (`BoundInitializeStatement.WithFiller/ToValue/ToValueCategory/ToDefault`);
  the lowerer applies per-item precedence TO VALUE → REPLACING → default, includes FILLER under WITH FILLER, and
  suppresses the default for non-VALUE items under TO VALUE unless TO DEFAULT. `EmitValueClauseInit` emits each
  item's declared VALUE (figurative / ALL-literal / numeric / string). Conformance
  `conformance-suite/cases/14.9.11-DISPLAY/initialize_phrases`.
- ☑ **M2-PROC-2 — `INSPECT … BACKWARD` (DONE — DEVLOG 378).** §2023:14.9.21. New `BACKWARD` reserved word +
  grammar `INSPECT BACKWARD? …` + a `bool Backward` threaded Bound→IR→emit→runtime. Implemented as a
  reverse-wrapper: reverse the target + every multi-char operand/delimiter, run the existing forward
  TALLYING/REPLACING/CONVERTING cycle, reverse the result buffer back (TALLYING needs none; FROM/TO sets
  unreversed). Verified backward = exact forward mirror (FIRST→rightmost, LEADING→trailing-run, BEFORE-region
  flips side). Conformance `tests/conformance/2002/inspect_backward`.
- ☐ **M2-PROC-3 — `VALIDATE` statement + validation clauses.** CLASS/DEFAULT/DESTINATION/INVALID/PRESENT WHEN/
  VARYING + error handling. *Large (new facility).* §2023:14.9 VALIDATE, §13.
- ☐ **M2-PROC-4 — Exception handling: `RAISE`, EC framework, `>>TURN` runtime checking, `RESUME`,
  `USE … AFTER EXCEPTION`.** **[A] medium, large.** *Recipe:* an EC-condition catalog, a TURN on/off map, a
  condition register, and runtime guards on checked operations. **Backbone for RAISE/RESUME/USE and
  exception-checking PERFORM.** §2023:14.6, §2023:14.9.
- ☑ **M2-PROC-5 — `ALLOCATE` / `FREE` (based storage).** *Medium.* **Depends on M2-DATA-5 (pointers).** §2023:14.9.
  **Implemented, the §2023:14.9.3.4 GR7 based-INITIALIZED lowering included:** both formats + FREE on `ManagedPointer`/`StorageCell`; INITIALIZED = GR6
  binary-zero fill (CHARACTERS) / the GR7 `INITIALIZE … WITH FILLER ALL TO VALUE THEN TO DEFAULT` expansion
  (based form, the ONE InitializeBinder mechanism); goldens `2002/pointer_alloc` + `2002/allocate_initialized`.
- ◑ **M2-PROC-6 — `GOBACK RETURNING` (DONE — DEVLOG 387); EXIT variants verified; `CONTINUE AFTER` deferred.**
  §2023:14.9.16. `GOBACK RETURNING|GIVING identifier` (dialect-gated 2002+) lowers to a synthetic MOVE into the
  PROCEDURE DIVISION RETURNING item + `IrGoBack` (reuses the CALL…RETURNING wiring); conformance
  `conformance-suite/cases/14.9.4-CALL/goback_returning`. EXIT PROGRAM/PERFORM[ CYCLE]/SECTION/PARAGRAPH/METHOD/FUNCTION
  grammar present and EXIT PROGRAM/PERFORM green across NIST — no gap. **Remaining:** `CONTINUE AFTER expr SECONDS`
  (2002 timed delay) — deferred (non-deterministic, poor conformance fit, low value).

### 3.5 M2 — Preprocessor robustness & directives

- ◐ **M2-PRE-1 — Preprocessor robustness trio.** *medium.* **Scope, by an empirical
  repro (workflow `m2-pre1-investigation`): the preprocessor does not crash the parser** — nothing crashes
  (all exits 0/1, never an ICE); these are clean-error / mis-parse defects on *rare* 2002 constructs, so the
  severity is below a silent-wrong-result 🐛.
  - **(a) mid-file `>>SOURCE FORMAT` switching — MIS-PARSE (real).** `ReferenceFormatProcessor` honors only the
    FIRST directive, whole-file ("first wins", `ReferenceFormatProcessor.cs:86-111`). A genuinely fixed-form
    region after a `>>SOURCE FORMAT IS FREE` keeps its column-1-6 sequence numbers → stray tokens; a later
    FIXED switch is silently ignored. Spec **§2023:7.3.24.3 R1/R5**: a SOURCE FORMAT directive governs the text
    *following it until the next directive* (and reverts at end of COPY'd library text). Fix needs **per-line
    format state** in the normalizer (or a new region-wise pass). Non-trivial.
  - **(b) conditional-compilation directives inside copied library text — CLEAN-ERROR (real).** `Compilation.cs:
    279-301` runs `ConditionalCompilationProcessor` (285) BEFORE `CopyProcessor` (295), so `>>IF`/`>>DEFINE` in a
    copybook pass through as text → stray `>` parse error. Spec **§2023:7.2** order is: COPY *inclusion* (Step 1) →
    DEFINE/IF/EVALUATE (Step 2a) → COPY REPLACING (2d) → REPLACE (Step 3), i.e. **COPY-inclusion-then-CC**. Fix =
    swap so COPY runs before CC (low NIST risk — CC is a no-op on directive-free source). **CAUTION: the current
    order is a DELIBERATE decision** (its comment cites §2023:7.3.16.4 GR1 to let `>>IF` gate a COPY); reconcile
    §2023:7.3.16 vs §2023:7.2 first — gating still works COPY-first (the expanded text falls in the IF false path, §2023:7.2
    line 3314 "may be omitted"). Verify the `conditional_compilation` conformance test + add a copybook-CC test.
  - **(c) unknown/`>>`-directive handling — ALREADY CORRECT (no fix needed).** Known-ignored directives are
    consumed; an unknown `>>X` surfaces as a clean COBOL0001 by design (typo-catching). Spec §2023:7.3.3/§2023:7.3.4 leave
    unknown-directive behavior implementor-defined (only `>>IMP` reserved). The proposed directive-skip lexer
    rule is at most diagnostic polish — **dropped from the trio**.
- ☐ **M2-PRE-2 — Directive semantics depth.** Does `>>TURN` actually toggle EC checks (pairs with M2-PROC-4); is
  recognize-and-ignore of LISTING/PAGE/LEAP-SECOND/PROPAGATE/FLAG-* conformant; `>>DEFINE … AS PARAMETER` (env
  source); `>>CALL-CONVENTION` effect. *Low–medium.*

### 3.6 M2 — File & I/O (2002+ deltas only; the 85 file I/O is done)

- ☐ **M2-FILE-1 — `SHARING`, `LOCK MODE`/`LOCK ON`, `RETRY`.** *Medium.* §13 FILE-CONTROL, §2023:14.9 OPEN.
- ☐ **M2-FILE-2 — Line-sequential organization** + 2002 FILE STATUS codes. *Medium.*

### 3.7 M2 — Object-Oriented COBOL (the single largest sub-project)

- ◐ **M2-OO-1 — OO COBOL. TYPED-NATIVE object data COMPLETE + multi-method + INVOKE SELF DONE (DEVLOG 447–456);
  subclass-own-data / per-method-LINKAGE / FACTORY / PROPERTY / universal-ref+EC remain.** Per ADR §7 a class's object
  data is per-instance typed .NET fields (flat `string`/`long`/`decimal` 453–454, group→`record struct` + OCCURS→array
  456; byte `State` empty on a fully-typed class), N `METHOD-ID`/class each its own .NET method with exit-bounded
  dispatch + `INVOKE SELF`→callvirt incl. polymorphic (455, COBOL0112 lifted); deferred edges fail loud (COBOL0116
  SECTION-in-method, COBOL0117 multi-method-with-params, COBOL0113 subclass-data). Conformance: 9 `oo_*` + `OoTests`.
  *(Historical detail of the earlier slices 1–3b below.)* Grammar DONE (`Core/CobolOO.g4`,
  `{is2002()}?`-gated, DEVLOG 439). **Slice 1 (CLASS-ID + single OBJECT method + NEW + no-arg INVOKE + OBJECT
  REFERENCE storage) is implemented end-to-end** — a class is an INSTANCE .NET reference type with a per-instance
  `ProgramState` (`EmissionContext.StateIsInstance` chokepoint), `INVOKE class "NEW" RETURNING o` (`newobj`+`.ctor`),
  `INVOKE o "method"` (`callvirt`, static cross-type resolution, classes emitted before programs), `USAGE OBJECT
  REFERENCE class` → a `_OBJ_` managed reference, and PERFORM inside an OBJECT method. Conformance
  `conformance-suite/cases/11.7-METHOD-ID/oo_hello` + `oo_method_perform`. Adversarial-reviewed (non-OO corpus byte-identical; 2
  latent landmines fixed: instance-State LOCAL-STORAGE load + receiver-less PERFORM). Turnkey map +
  per-slice scope in `docs/OO_DESIGN.md`. **Slice 2 (DEVLOG 448): `INVOKE …
  USING/RETURNING`** — OO methods take USING args + a RETURNING value via the CALL ManagedPointer[] ABI (an OO method
  is an instance "Entry"); per-instance state proven (`oo_method_args`: two objects accumulate independently).
  **Slice 3a (DEVLOG 450): `INHERITS FROM` + virtual methods + polymorphism** — a subclass extends a base (`class
  Sub : Base`), inherits the root's per-instance State (ctor-chains), and overrides base methods; invoking through a
  base-typed reference dispatches to the override (`oo_inherit`: GENERIC/WOOF/WOOF). Deferred forms fail loudly
  (subclass own data → COBOL0113; INVOKE SELF → COBOL0112; root-class SUPER → COBOL0115; unknown base → COBOL0114).
  **Slice 3b (DEVLOG 451): INVOKE SUPER** — an override calls the base class's method non-virtually (`oo_super`).
  **Remaining (each its own guard-green + conformance-tested slice):** slice 3b subclass own OBJECT data (extend
  the shared State) + multi-method classes + `INVOKE SELF`; slice 4 `FACTORY` (static) methods/data; slice 5 `PROPERTY` (GET/SET); slice 6 polymorphism
  + universal object reference + `EC-OO-*`; plus multi-method classes (a richer per-class IrModule) and per-instance
  OBJECT REFERENCE / typed-native OBJECT fields. INTERFACE-ID is post-slice-6. §11 OO source units, §2023:14.9.23 INVOKE.

### 3.8 M3 — COBOL-2014

- ☑ **M3-1 — Dynamic-capacity tables** `OCCURS DYNAMIC [CAPACITY IN dn] [FROM…TO]`. *Medium–large.* **DONE**
  (data-model D9, DEVLOG 652–657 — all 5 increments + adversarial review; note: 2014 feature but the corpus lives
  under `tests/conformance/2014`).
- ◑ **M3-2 — `TYPEDEF` / `SAME AS` / `TYPE TO`.** *Medium.* **TYPEDEF + the `TYPE` clause DONE** (data-model D17,
  DEVLOG 659–663 — inc 1 weak-TYPE spine, inc 2 STRONG typing, inc 3 level-88s, inc 4 staged-loud residue; goldens
  `typedef_weak_elem`/`typedef_weak_group`/`typedef_strong_ok`/`typedef_88`/`typedef_indexed`). **`SAME AS` DONE**
  (P10 Step 16 — §2023:13.18.49 on the ONE `CloneItem`/`ExpandSameAs` machinery; the `AS` token landed with the CONSTANT
  wave; golden `typedef_same_as`, matrix row `same-as-clause-2002` ACTIVE, SR bands 1555/1556/1557). **EXTERNAL type
  declarations DONE** (P10 Step 16 — §2023:13.18.22.4 GR2/GR3/SR5 = 1558; the 1534 stage lifted; golden `typedef_external`).
  The RESTRICTED data-pointer `USAGE POINTER TO type-name` (ISO §2023:13.18.60.2 general format / Annex D.9.2.2) is LIVE
  and a COBOL-2002 construct (plain `TYPE TO` is the TYPE clause's OPTIONAL word, §2023:13.18.57.2 Format 1
  `TYPE [TO] type-name`); it has no matrix row, since the TYPEDEF, TYPE and BASED rows already gate it below 2002.
  Diagnostic band 15xx = 1529–1533, 1535, 1555–1558.
- ⛔ **M3-3 — JSON & XML** `JSON GENERATE/PARSE`, `XML GENERATE/PARSE` + special registers (XML-CODE/JSON-CODE/…).
  **NON-ISO — OUT OF THE ISO-CONFORMANCE SCOPE.** `specs/ISO_COBOL_2023.md` (the ISO/IEC 1989:2023 text) has ZERO `JSON`/
  `XML` occurrences — these are IBM Enterprise-COBOL vendor extensions, NOT part of the standard (the construct catalogue lists JSON/XML as vendor-dialect). Do
  NOT implement under the "100% ISO" mission; it belongs to a later vendor-dialect track. *Large* if/when done. The
  legacy `CobolParserJsonXml.g4` overlay is dead/unwired.
- ☐ **M3-4 — File sharing/locking finalization** (if not folded into M2-FILE-1), function/method pointers,
  IEEE-754 alignment, increased limits, conditional-expression enhancements.

### 3.9 M4 — COBOL-2023

- ☑ **M4-1 — `DELETE FILE` execution (DONE — DEVLOG 373).** Full statement pipeline (BoundDeleteFileStatement →
  IrDeleteFile → FileRuntime.DeleteFile = ResolveHostPath + File.Delete + I-O status 00/35/30). Verified status
  35 after delete + the physical file removed. Conformance `conformance-suite/cases/A.1-Implementor-defined-language-element-list/delete_file`. **Follow-up:**
  the `ON EXCEPTION`/`NOT ON EXCEPTION` phrases + multiple file-names are not yet honored.
- ☑ **M4-2a — logical `XOR` / `EXCLUSIVE-OR` operator (DONE — DEVLOG 375; RE-EDITIONED to 2023 — DEVLOG 596).**
  New `logicalXorExpression` grammar level (precedence NOT>AND>XOR>OR), `BoundBinaryOperatorKind.Xor` →
  `IrLogicalOp.Xor` → CIL `xor`. ⚠ CORRECTION (the W3 chair adjudication, roadmap §2 Phase 2): the former NOTE
  here claimed XOR is "2002-era, not a 2023 delta" — that parenthetical was UNSOURCED and is WRONG: Annex E.2
  item 25 / E.3.2 item 4 (the spec's own change annex) list XOR and EXCLUSIVE-OR among the words newly reserved
  by 2023 (they were user-defined words before), and presence in the 2023 body (§2023:8.8.4.9) proves nothing about
  2002. The operator is `{is2023()}?`-gated; conformance re-editioned to `conformance-suite/cases/8.8.4.11-Complex-Combined-conditions/logical_xor`
  (VCR rows 32/41; the construct catalogue rows `logical-xor-operator-2023` + the two user-word interval rows).
- ☑ **M4-2b — `SMALLEST-ALGEBRAIC` + `EXCEPTION-FILE-N` intrinsics — BOTH LANDED.** SMALLEST-ALGEBRAIC (§2023:15.83)
  is a compile-time PICTURE fold (`IntrinsicBind.Fold`, the HIGHEST/LOWEST `BindAlgebraicFold` family;
  `smallest_algebraic` ENABLED). EXCEPTION-FILE-N (§2023:15.29) + EXCEPTION-LOCATION-N (§2023:15.31) landed with the P10
  Step-11 EC-N wave once national data unblocked: `EcFunctions.FileN/LocationN` = the base
  renderings projected through the ONE `NationalOf` repertoire translator, result category National (Table-16
  legality); `exception_file_n` ENABLED + the `exception-file-n-2002` matrix row + the 85-window negative.
  Residue: the 2023 optional file-connector-argument form (base + twin) renders loud — VCR rows 68/69,
  PHASE-13 Step 9.
- ☐ **M4-3 — Other 2023 intrinsic/bit/boolean additions + dynamic-table finalization + clarifications.** Audit
  `specs/ISO_COBOL_2023.md` 2023-marked changes when M4 begins (many intrinsics already in `IntrinsicFunctions.cs` —
  verify completeness + **version gating**, i.e. a 2023 fn used under `--std 85` / `2002` / `2014` MUST emit the
  per-edition diagnostic — per `docs/VERSION_CHANGE_REFERENCE.md` + the version test matrix).

---

### `>>PROPAGATE` directive semantics (§2023:7.3.21)

The PROPAGATE compiler directive (automatic propagation of unhandled exception conditions to the activating
runtime element, §2023:7.3.21 + §2023:14.6.13.1.3 GR6's "as if a GOBACK statement with the RAISING LAST EXCEPTION phrase" rule)
is implemented (the mechanism is CONDITIONS_EXCEPTIONS_DESIGN "Automatic propagation", the
readings CONFORMANCE.md D-PROP). The deliberate GOBACK/EXIT ... RAISING propagation path it reuses is
`oo_ec_goback_raising`. USE Formats 3/4 carry NO [GLOBAL] phrase (§2023:14.9.49.2) — only the
file-exception Format 1 and reporting Format 2 do — so there is no "GLOBAL exception declarative walk" to
implement; PROPAGATE is the only cross-element automatic path.
