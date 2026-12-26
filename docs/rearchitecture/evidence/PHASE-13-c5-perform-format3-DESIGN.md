# PERFORM Format 3 (§14.9.28) — Design

**Status:** Design SSOT for the exception-checking PERFORM (COBOL-2023). §0–§5 are the feature: grammar, tokens,
syntax rules, version gate and GR14–GR22 semantics. **§9 is the as-built runtime design** (the pc-range
interceptor). The current-state summary is `docs/CONDITIONS_EXCEPTIONS_DESIGN.md` D12; the figure questions are
resolved in `PHASE-13-c5-perform-format3-pdf-resolution.md`. One sub-form stays staged, loudly: an exception-OBJECT
raise inside imp-1 (§9.7). The WHEN's reach across a CALL or INVOKE stops at the activation boundary (§9.2; kb/Work
PB442, docs/CONFORMANCE.md §3 D-F3S).

**As-built corrections to §1–§3** (each reconciled from the spec):
1. **FINALLY is a PURE RESERVED KEYWORD, NOT a `cobolWord`.** As a trailing phrase keyword after imperative
   statements, a name-slot FINALLY is swallowed by a preceding DISPLAY/MOVE operand list (`DISPLAY "c" FINALLY` →
   FINALLY becomes a DISPLAY operand). It is reserved at every edition (a documented, negligible continuity
   deviation — FINALLY was never a COBOL identifier idiom). **LOCATION STAYS a `cobolWord`** — head-only (never after
   a statement) ⇒ no swallow, and continuity needs it (`PERFORM LOCATION` / paragraph named LOCATION below 2023). So
   the `whenOperandAhead()` stop-set is the 11 statement-leader verbs ONLY (FINALLY/OTHER/COMMON are not cobolWords ⇒
   the grammar element stops the loop at them naturally).
2. **The merged inline `performStatement` arm PRECEDES the out-of-line `PERFORM procedureName`** — `PERFORM LOCATION
   imp… END-PERFORM` is genuinely ambiguous (LOCATION is a cobolWord ⇒ a valid target); only the trailing END-PERFORM
   disambiguates, so the inline arm is tried first (a period-terminated `PERFORM LOCATION.` falls through).
3. **Diagnostics are COMPILER-CHANNEL raw `Edition.Error` codes**, NOT DiagnosticCatalog descriptors.
4. **COBOL1598 (operand-form exclusivity) is NOT emitted** — no §14.9.28.3 SR backs it (SR14/15/16 are the only WHEN
   operand rules; the figure's `{exception-name-1 | exception-name-2 FILE file-name-2}…` permits interleaving).
   Spec-fidelity: implement the NAMED rules, invent no restriction. **XS-RESUME-PLACEMENT is subsumed by COBOL0712**.
5. **There is no shared `IsLexicallyWithin` predicate** (§3.1's premise) — the region bans (A/B/C/D) are parse-subtree
   walks that fall out of the F3 node's own sub-lists. **TurnState is IMMUTABLE** ⇒ GR14 is a `WithImplicitEnable`
   derived-instance overlay (line-0 synthetic enables), NOT a push/pop mutator.
6. **`RESUME AT procedure-name` inside any WHEN/OTHER/COMMON phrase is a bind-time error** (§14.9.33.3 SR1). The
   `ResumeSignal(targetPc)` runtime path is reachable **only from a declarative** RESUME, never from an F3 WHEN body.

---

---

## 0. Feature summary

Format 3 PERFORM is an **exception-checking PERFORM**: a per-statement exception interceptor scoped to `imperative-statement-1` (imp-1). It is *not* a block-level try/catch. It intercepts exceptions raised by the statements of imp-1, dispatches to a matching `WHEN` handler (in the §14.9.49.4 GR3 tier order, source order within a tier — §9.3.2), optionally runs `WHEN OTHER` / `WHEN COMMON` / `FINALLY`, and resumes per GR20 (resume-in-place for nonfatal; abnormal-terminate for fatal unless a RESUME redirects).

COBOL-2023 only. Gated in `VersionConformancePass`; diagnosed at `--std 85|2002|2014`.

---

## 1. Grammar (AUTHORITATIVE — greedy-safe)

### 1.1 Where the grammar lives
- `src/Cobol.Net.Frontend/Grammar/Core/CobolControlFlow.g4` — `performStatement` merge + new `performWhen*` rules.
- `src/Cobol.Net.Frontend/Parsing/CobolParserCoreBase.cs` — add `whenOperandAhead()` near `retryPhraseAhead` (:172).
- `src/Cobol.Net.Frontend/Grammar/CobolParserCore.g4` — dispatcher (:612) and `statementBlock` (:736) reused unchanged. **`useOnTarget`/`useEcEntry` are NOT reused for PERFORM** (their greedy `cobolWord+` loops are period-terminated-safe in USE but statement-abutted-unsafe in PERFORM).

### 1.2 The mis-parse being avoided (rationale, load-bearing)

The USE rules `useEcEntry : cobolWord (FILE fileName)*` and `useOnTarget` (…`fileName+`, and `fileName : … cobolWord`) are unbounded `cobolWord` loops. They are safe in USE only because a **separator period terminates the USE sentence**. In a WHEN phrase the operand loop **abuts imperative-statement-2 directly** (a `statementBlock*` with no terminator token). For the single most spec-canonical WHEN body —

```
WHEN EC-I-O-PERMANENT-ERROR RESUME AT NEXT STATEMENT
```

— a naive `useEcEntry+` reuse greedily takes `RESUME` (a `cobolWord`) as a **second exception-name**, then `AT` fails to continue and the parse derails. RESUME in a WHEN arm is exactly what §14.9.33.3 SR1 sanctions, so this is a real defect. Therefore PERFORM gets **dedicated operand rules** with a gated continuation predicate. (Placing the predicate *inside* the shared USE rules would regress `USE … ON RESUME.` where RESUME is a legally-named file — different terminator context, so a different rule. This respects the singular-pattern rule: a statement-abutted list is a different job than a period-terminated list.)

### 1.3 The continuation predicate `whenOperandAhead()`

Add to `CobolParserCoreBase.cs` (alongside `is2023()` and `retryPhraseAhead`):

```csharp
// True when LT(1) may CONTINUE a Format-3 WHEN operand list — i.e. it is NOT one of the
// context-sensitive words that ALSO lead a statement, and would otherwise be captured as a
// spurious file-name / exception-name ahead of imperative-statement-2. This set is exactly
// (cobolWord ∩ statement-first-tokens); pure-reserved verbs (MOVE, ADD, DISPLAY, IF, PERFORM…)
// need no exclusion because they are not cobolWords and the `cobolWord` grammar element already
// rejects them, so the loop stops at them naturally.
protected bool whenOperandAhead()
{
    switch (_input.La(1))
    {
        case CobolLexer.RESUME:  case CobolLexer.RAISE:    case CobolLexer.VALIDATE:
        case CobolLexer.UNLOCK:  case CobolLexer.SEND:     case CobolLexer.RECEIVE:
        case CobolLexer.COMMIT:  case CobolLexer.ROLLBACK: case CobolLexer.GET:
        case CobolLexer.ENTER:   case CobolLexer.PARSE:
            return false;
        default:
            return true;
    }
}
```

This is the **exact, complete** overlap set `cobolWord ∩ statement-leaders`.

### 1.4 The rules

```antlr
performStatement
    // ... existing out-of-line alternatives unchanged ...
    // Merged inline Formats 2 & 3 — ONE inline alternative ⇒ zero cross-format lookahead:
    | PERFORM performInlineHead? statementBlock*
        performWhenPhrase* performWhenOther? performWhenCommon? performFinally?
      END_PERFORM
    ;

performInlineHead
    : performOptions+                        // Format 2: TIMES / UNTIL / VARYING
    | performLocationPhrase                  // Format 3 head
    ;

// [WITH] LOCATION — WITH is an optional word (§8.3.2.4.3); bare LOCATION is 2023-only because
// below 2023 `PERFORM LOCATION` is an ordinary out-of-line PERFORM of a paragraph named LOCATION.
performLocationPhrase
    : WITH LOCATION
    | {is2023()}? LOCATION
    ;

// Three DISJOINT operand forms (§14.9.28.2 Format 3). Each operand list is bounded by
// whenOperandAhead() so it cannot annex the leading verb of imperative-statement-2.
performWhenPhrase
    : WHEN EXCEPTION performWhenModeList statementBlock*      // EXCEPTION {modes | file-name-1…}
    | WHEN           performWhenEcList   statementBlock*      // exception-name-1… | exc-name-2 FILE…
    ;

// EXCEPTION { INPUT | OUTPUT | I-O | EXTEND | {file-name-1}… }.
// The figure's "IO" is the I_O token (typesetting/standard defect — I-O in every sibling
// format and §8.9; folio reference recorded in the PDF-resolution doc). A single WHEN EXCEPTION
// selects exactly ONE mode OR a file-name list — never a mix; bind-enforced (SR at §3).
performWhenModeList
    : INPUT | OUTPUT | I_O | EXTEND
    | fileName ({whenOperandAhead()}? fileName)*             // gated CONTINUATION only
    ;

// { exception-name-1 }… | { exception-name-2 FILE file-name-2 }… — open set (EC-USER-*) ⇒ cobolWord.
performWhenEcList
    : performWhenEcItem ({whenOperandAhead()}? performWhenEcItem)*   // gated CONTINUATION only
    ;

performWhenEcItem
    : cobolWord (FILE fileName)*             // inner FILE-loop is self-bounding (see §1.5 proof)
    ;

performWhenOther
    : WHEN OTHER  EXCEPTION? statementBlock*   // 2nd EXCEPTION optional (§8.3.2.4.3)
    ;

performWhenCommon
    : WHEN COMMON EXCEPTION? statementBlock*   // 2nd EXCEPTION optional (§8.3.2.4.3)
    ;

performFinally
    : FINALLY statementBlock*
    ;
```

The predicate gates only the **continuation** of each list, never the first operand. The first operand after `WHEN`/`WHEN EXCEPTION` is taken unconditionally, which (a) makes the canonical body parse correctly and (b) preserves the superset-parse posture: a malformed `WHEN RESUME …` (no exception-name) still binds RESUME as an exception-name so the binder emits the specific COBOLNET0711 "not an exception-name" diagnostic rather than a generic parse error.

### 1.5 Proof the operand list cannot swallow a following statement verb

**Head disjointness (LA after WHEN).** `EXCEPTION`, `OTHER`, `COMMON` are reserved tokens and **none is in the `cobolWord` funnel**, so `WHEN EXCEPTION…`, `WHEN OTHER…`, `WHEN COMMON…`, and `WHEN <ec-name>…` are unambiguous.

**Continuation boundary — the canonical case** `WHEN EC-I-O-PERMANENT-ERROR RESUME AT NEXT STATEMENT`:
1. `WHEN` + not-EXCEPTION/OTHER/COMMON → `performWhenEcList`.
2. First `performWhenEcItem` = `EC-I-O-PERMANENT-ERROR`; its inner `(FILE fileName)*` sees `RESUME ≠ FILE` → no inner match.
3. Outer gate `{whenOperandAhead()}?` inspects LT(1)=`RESUME` → in the exclusion set → **predicate false → loop exits.**
4. `statementBlock*` consumes `RESUME AT NEXT STATEMENT` via `resumeStatement`. **Correct.**

Identical for RAISE, VALIDATE, UNLOCK, SEND, RECEIVE, COMMIT, ROLLBACK, GET, ENTER, PARSE, and for the `WHEN EXCEPTION file-name…` form.

**Two exclusion layers, together complete.** Pure-reserved verbs (DISPLAY, MOVE, IF…) are not `cobolWord`, so the grammar element itself fails to match and the loop exits (`WHEN EC-BOUND-SUBSCRIPT DISPLAY "x"` needs no predicate). The 11 context-sensitive verbs *are* `cobolWord`, so the predicate stops them. Between the grammar element (necessary) and the predicate (funnel overlap), every statement-leading token is excluded.

**Inner FILE-loop self-bounding.** `(FILE fileName)*` re-enters only on `FILE`; `FILE` leads no statement and is not in `cobolWord`. So `EC-I-O-PERMANENT-ERROR FILE F1 FILE F2 RESUME…` consumes both `FILE F_n` pairs inside the item, then the outer gate stops at RESUME. No inner predicate needed.

**Accepted, documented limitation** (record in the grammar comment): a file *literally named* one of the 11 words, used as the 2nd+ operand of `WHEN EXCEPTION` (e.g. `WHEN EXCEPTION F1 RESUME`), reads RESUME as imperative-statement-2, not a second file-name. This is the spec-consistent reading (a word in statement-verb position reads as the verb) and never affects exception-names (all begin `EC-`), so it is harmless.


## 2. Tokens

### 2.1 New lexer tokens

Two new reserved-word tokens are required (currently lex as IDENTIFIER):

| Token | Word | Notes |
|---|---|---|
| `LOCATION` | `LOCATION` | Used by `performLocationPhrase`. Bare `LOCATION` is 2023-gated in-grammar via `{is2023()}?`. |
| `FINALLY` | `FINALLY` | Used by `performFinally`. |

**Already-existing tokens reused (no new work):** `PERFORM`, `WHEN`, `EXCEPTION`, `OTHER`, `COMMON`, `INPUT`, `OUTPUT`, `I_O`, `EXTEND`, `FILE`, `WITH`, `END_PERFORM`.

**FIXED FIGURE FACT:** the figure's `IO` denotes **I-O**. Use the existing `I_O` token — do **not** mint a new `IO` keyword.

**`COMMON` caution:** `COMMON` already exists as a reserved word in the IDENTIFICATION/PROGRAM context (COMMON program attribute). The existing token is reused as a context word in `performWhenCommon`; it is only consumed positionally after `WHEN`, so the program attribute is unaffected.

---

## 3. Complete syntax-rule list with diagnostics

The diagnostics occupy the block COBOL1597–1617. The existing context-parameterised **COBOL0711** reports an unknown/invalid exception-name.

### 3.1 Scope-region taxonomy (load-bearing for the containment walk)

The binder performs a **single lexical-containment walk** over the bound F3 PERFORM sub-tree, classifying each contained statement/directive by region:

- **Region A — imperative-statement-1 ONLY.**
- **Region B — WHOLE PERFORM (imp-1..imp-5, anywhere).**
- **Region C — WHEN phrases only** (imp-2 / imp-3 / imp-4; the handler bodies).
- **Region D — imperative-statement 2/3/4/5 only** (everything except imp-1).

Use one shared `IsLexicallyWithin(node, region)` predicate (the same predicate the POP/PUSH/`>>TURN` checks already use) to drive every rule below.

### 3.2 Format-3's own syntax rules (§14.9.28.3 SR14–SR16) and structural facts

| ID | Rule | Region | Diagnostic |
|---|---|---|---|
| **PF3-STRUCT-END** | `END-PERFORM` required to close the inline Format-3 statement. | structural | Reuse existing missing-`END-PERFORM` scope diagnostic (no new code). |
| **PF3-STRUCT-WHEN-REQUIRED** | At least one ordinary `WHEN` phrase is required (outer brace, ellipsis outside). A PERFORM of only WHEN OTHER / WHEN COMMON / FINALLY is not admitted. | structural (bind) | **COBOLNET1597** — "a Format-3 (exception-checking) PERFORM requires at least one WHEN phrase". |
| **PF3-STRUCT-ORDER** | The three optional trailing lines appear only in fixed order: `WHEN OTHER`, then `WHEN COMMON`, then `FINALLY`. (Structurally enforced by the grammar ordering `performWhenOther? performWhenCommon? performFinally?`.) | structural | Grammar-enforced; no runtime diagnostic. |
| **PF3-STRUCT-WHEN-OPERAND-EXCLUSIVE** | A single ordinary WHEN selects exactly ONE operand form: (a) `EXCEPTION` + one mode/file-name selection, (b) an `exception-name-1` list, or (c) an `exception-name-2 FILE file-name-2` list. No mixing across the three across one WHEN. The grammar's `performWhenEcItem` mildly supersets by allowing bare EC-names and `FILE`-paired items to interleave. | per-WHEN (bind) | **COBOLNET1598** — "a WHEN phrase mixes exclusive operand forms (bare exception-name with a FILE-paired exception-name)". |
| **PF3-SR14** | A `file-name` shall not appear more than once across the WHEN phrases **unless every such instance is paired with an exception-name** (§14.9.28.3 SR14, L29192). | across all WHEN operands (bind) | **COBOLNET1599** — "file-name '{0}' is specified more than once in the WHEN phrases of this PERFORM statement, and not every instance is specified in conjunction with an exception-name". |
| **PF3-SR15** | An `exception-name` shall appear only once **unless each occurrence pairs a different file-name** (§14.9.28.3 SR15, L29194). | across all WHEN operands (bind) | **COBOLNET1600** — "exception-name '{0}' is specified more than once without a distinct file-name". |
| **PF3-SR16** | If `file-name-2` is specified, `exception-name-2` shall begin with the COBOL characters `EC-I-O` (§14.9.28.3 SR16, L29196). | per FILE-paired operand (bind) | **COBOLNET1601** — "exception-name '{0}' paired with FILE must begin with 'EC-I-O'". |

### 3.3 Cross-statement syntax bans (verified verbatim against the spec)

All line numbers and SR ordinals verified against `specs/ISO_COBOL.md`. Each ban uses the shared containment predicate over the indicated region.

| ID | Statement / directive banned | Region | Section (SR, line) | Diagnostic |
|---|---|---|---|---|
| **XS-POP** | `>>POP` directive | B (whole PERFORM) | §7.3.20.3 SR4 (L4705) | **COBOLNET1602** — "the POP directive shall not appear within an exception-checking PERFORM". Hard `shall not`. |
| **XS-PUSH** | `>>PUSH` directive | B | §7.3.22.3 SR4 (L4798) | **COBOLNET1603** — "the PUSH directive shall not appear within an exception-checking PERFORM". Hard. |
| **XS-EXIT-PERFORM-CYCLE** | `EXIT PERFORM CYCLE` (the CYCLE phrase) | B | §14.9.14.3 SR8 (L27097) | **COBOLNET1604** — "EXIT PERFORM CYCLE shall not appear within an exception-checking PERFORM". Plain `EXIT PERFORM` remains legal. **Retracts** the C5 anchor's false "needs no new syntax" claim. |
| **XS-INITIATE-MULTI** | `INITIATE` naming >1 report-name | B | §14.9.21.3 SR3 (L27719) | **COBOLNET1605** — "an INITIATE with more than one report-name shall not appear within an exception-checking PERFORM". |
| **XS-TERMINATE-MULTI** | `TERMINATE` naming >1 report-name | B | §14.9.46.3 SR3 (L32271) | **COBOLNET1606** — "a TERMINATE with more than one report-name shall not appear within an exception-checking PERFORM". |
| **XS-VALIDATE-MULTI** | `VALIDATE` naming >1 identifier | B | §14.9.50.3 SR6 (L32798) | **COBOLNET1607** — "a VALIDATE with more than one identifier shall not appear within an exception-checking PERFORM". |
| **XS-GOTO** | `GO TO` anywhere in a WHEN phrase | C (WHEN phrases) | §14.9.17.3 SR3 (L27300) | **COBOLNET1608** — "GO TO shall not appear in a WHEN phrase of an exception-checking PERFORM". |
| **XS-RESUME-PLACEMENT** | `RESUME` outside a WHEN phrase (i.e. in imp-1 or FINALLY) of an F3 PERFORM | body ∖ C | §14.9.33.3 SR1 (L29950) | **COBOLNET1609** — "RESUME may appear only in a declarative or a WHEN phrase". |
| **XS-RESUME-OPERAND** | `RESUME AT procedure-name` inside any WHEN/OTHER/COMMON phrase (must be `RESUME NEXT STATEMENT`) | C | §14.9.33.3 SR1 (L29950) | **COBOLNET1610** — "RESUME in a WHEN phrase shall specify NEXT STATEMENT". **The binder rejects it; the runtime never executes a `RESUME AT proc` from a WHEN body.** |
| **XS-RAISE** | `RAISE` in any imperative-statement other than imp-1 | D (imp-2/3/4/5) | §14.9.29.3 SR4 (L29402) | **COBOLNET1611** — "RAISE shall appear only in imperative-statement-1 of an exception-checking PERFORM". |
| **XS-FINALLY-TRANSFER-OUT** | `GO TO`, `EXIT PARAGRAPH/SECTION/PROGRAM/METHOD/FUNCTION`, `GOBACK`, `NEXT SENTENCE` or `STOP RUN` in the FINALLY phrase | E (imp-5 only) | §14.9.28.4 GR16 | **COBOLNET2927** — "There shall be no statements that include a transfer of control out of the PERFORM statement within imperative-statement-5" (kb/Work PB434). `EXIT PERFORM` stays admitted (GR16's third sentence: the implicit CONTINUE after END-PERFORM). `STOP RUN` is a member: "control is transferred to the operating system" (§14.9.42.4 GR6), and a main program's `GOBACK` "operates as if executing a STOP statement" (§14.9.18.4 GR3). |
| **XS-CLOSE-MULTI** | `CLOSE` naming >1 file-name | A (imp-1 only) | §14.9.6.3 SR3 (L26022) | **COBOLNET1612** — "a multi-file CLOSE shall not appear in imperative-statement-1 of an exception-checking PERFORM". |
| **XS-DELETE-FILE-MULTI** | `DELETE FILE` naming >1 file-name | A | §14.9.10.3 SR4 (L26352) | **COBOLNET1613** — "a multi-file DELETE FILE shall not appear in imperative-statement-1". |
| **XS-INITIALIZE-DUP** | `INITIALIZE` naming MORE THAN ONE identifier-1 (a duplicate is one case) | A | §14.9.20.3 SR2 | **COBOLNET1614** — "an INITIALIZE naming more than one identifier-1 shall not appear in imperative-statement-1". The operand COUNT, not repeated text: "specified only once" is the format term, and §14.9.20.4 GR3 calls the multi-operand form "more than one identifier-1 is specified" (kb/Work PB417). |
| **XS-MERGE** | any `MERGE` | A | §14.9.24.3 SR1 (L28272) | **COBOLNET1615** — "MERGE shall not appear in imperative-statement-1 of an exception-checking PERFORM". |
| **XS-OPEN-DUP** | `OPEN` naming MORE THAN ONE file-name, over all open-mode groups (a duplicate is one case) | A | §14.9.27.3 SR3 | **COBOLNET1616** — "an OPEN naming more than one file-name shall not appear in imperative-statement-1". The operand COUNT: §14.9.27.4 GR20 calls the multi-operand form "more than one file-name is specified", the family (CLOSE, DELETE FILE) bans the multi-operand statement (kb/Work PB330). |
| **XS-SORT** | any `SORT` | A | §14.9.40.3 SR3 (L31491) | **COBOLNET1617** — "SORT shall not appear in imperative-statement-1 of an exception-checking PERFORM". |

**Range: COBOL1597–1617** (21 codes, contiguous). These are COMPILER-CHANNEL raw codes (the 1542/0808 pattern), not catalog descriptors.

**Not enumerated (explicitly out of scope, deliberately):**
- §14.9.28.3 SR8 (UNTIL EXIT "under" a VARYING/TEST PERFORM) — orthogonal to exception-checking; it constrains a nested UNTIL-EXIT PERFORM, not the F3 body. Its meaning IS spec-resolved (the C5 non-redundancy derivation: only an EXPLICIT `WITH TEST BEFORE`/`TEST AFTER` or a `VARYING` on the enclosing PERFORM triggers it — the IMPLIED TEST BEFORE of §14.9.28.3 SR1 does not, else SR8's separate mention of VARYING would be redundant). It is a separate construct, not part of this one.
- General rules describing WHEN-precedence over declaratives (ACCEPT, DISPLAY, OPEN GR, RECEIVE, SEND, WRITE) — execution semantics, realized by the runtime (§5, §9), not syntax bans.
- §7.3.x TURN L4937 (EC-I-O-WARNING) — permissive, handled in §5.3.

### 3.4 RESUME: AT is optional (§14.9.33.2)

`§14.9.33.2` makes `AT` an **optional word** in RESUME (it is not underlined in the general format), so `RESUME NEXT STATEMENT` (no `AT`) is legal source. A mandatory `AT` would make XS-RESUME-OPERAND's "must specify NEXT STATEMENT" unsatisfiable without `AT`, so the rule is:

```antlr
resumeStatement
    : RESUME AT? (NEXT STATEMENT | procedureName)
    ;
```

`AT?` makes both `RESUME NEXT STATEMENT` and `RESUME AT NEXT STATEMENT` legal, and both `RESUME proc` / `RESUME AT proc`. RESUME is shared with declaratives.

---

## 4. Version gate

- **Feature key:** `perform-exception-checking-2023`.
- **Diagnostic (used at `--std 85|2002|2014`):** **COBOLNET0900** — the `ConstructRegistry.Check` introduction gate (recognition-based, via a `constructs.json` row + a `VisitPerformStatement`/`ParseArm` override), the same gate `picture-editing-2023` and `value-table-format-2002` use.
- **Gate site:** `VersionConformancePass`. The construct is rejected (edition error) below 2023. Bare-`LOCATION` disambiguation is additionally handled in-grammar (`{is2023()}?`) so that pre-2023 `PERFORM LOCATION` continues to parse as an out-of-line PERFORM of a paragraph named `LOCATION` (continuity invariant).
- **Editions:** introduced at 2023; not present in 85/2002/2014 (the construct and the bare `LOCATION` head).

---

## 5. Runtime semantics — GR14–GR22

### 5.1 Semantics (implementation terms)

The F3 PERFORM is a **per-statement exception interceptor scoped to imp-1**, not a block try/catch. This dictates the whole integration: do **not** wrap imp-1 in a block `try/catch(CobolException)` — a block catch unwinds past the remaining imp-1 statements and cannot deliver GR20's nonfatal resume-in-place.

- **GR14 — implicit TURN over imp-1, LOCATION-conditional.** For each exception-name named in a WHEN, if checking isn't already enabled at imp-1's first statement, an implicit `>>TURN <name> CHECKING ON` (LOCATION iff `WITH LOCATION`) is assumed over imp-1's textual extent — a scoped overlay that leaks nothing past imp-1 and removes only what it added. A real `>>TURN` on before the PERFORM survives; a purely-implicit enable is dropped. "Enabled" is a **compile-time** decision here (the `TurnState` fold gates whether a raise guard is emitted), so GR14 is a **bind-time overlay on `TurnState`**.
- **GR15** — imp-1 is the guarded body.
- **GR16** — FINALLY (imp-5) is "the end of the PERFORM"; without FINALLY, END-PERFORM is the end. No transfer of control out of imp-5 (enforced at bind: XS-FINALLY-TRANSFER-OUT, COBOLNET2927); an `EXIT PERFORM` in imp-5 degrades to CONTINUE after END-PERFORM.
- **GR17** — a WHEN match runs imp-2; any USE declarative that would otherwise match is **ignored** (the WHEN replaces the USE/`__EcDispatch` path for that condition). Match test = the USE GR3a–3g hierarchy predicate.
- **GR18** — WHEN OTHER runs imp-3 for any *enabled-at-detection* condition not named in a WHEN; USE ignored.
- **GR19** — WHEN COMMON runs imp-4 after imp-2 or imp-3 completes.
- **GR20 — resumption.** imp-1's last statement completes → end of PERFORM. If a WHEN was taken: **nonfatal** → implicit CONTINUE immediately after the statement in imp-1 that raised (resume-in-place; imp-1 is not abandoned); **fatal** → after handlers, continue per §14.6.13.1.3 (abnormal termination) unless a declarative-style RESUME redirected.
- **GR21** — ECs raised inside imp-2/3/4/5 are **not** re-caught by this PERFORM; they behave as in a Format-2 PERFORM (normal USE/fatal). Interceptor scope is imp-1 only.
- **GR22** — a WHEN's exception enabled by a real TURN *before* the PERFORM stays enabled; a real TURN *within* the range is retained; otherwise the WHEN's checking is not enabled afterward = "pop the overlay, keep the real directives".

**Precedence:** a statement's own `ON SIZE ERROR` / `AT END` / `INVALID KEY` / `ON OVERFLOW` phrase precedes the PERFORM WHEN (§14.6.13.1.3 #1 / .4 #1). The emitter already gates via `if (!hasPhrase)`, so the WHEN interceptor slots into the same `!hasPhrase` branch — no new precedence logic.

**WHEN matching = the USE GR3a–3g predicate** (tier-ordered as built — §9.3.2): a level-3 name matches itself; a level-2 name covers its children (`ExceptionCatalog.UnderLevel2`); level-1 `EC-ALL` covers all; a file-scoped operand additionally requires the raised condition be associated with that file. `__EcDispatch`'s Tier conditions and `TurnState.NameMatches` already implement this.

### 5.3 EC-I-O-WARNING end-of-PERFORM turn-off

§…L4937: `EC-I-O-WARNING` may be turned **off** only by an explicit `>>TURN` directive **or by the end of an exception-checking PERFORM**. The GR14 overlay as described pops at the **end of imp-1**, which for this one EC is *earlier* than "end of the whole PERFORM." **Resolution:** for an `EC-I-O-WARNING` WHEN operand specifically, the overlay disable is deferred to the **end of the whole PERFORM** (after FINALLY), not the end of imp-1. Because "enabled" is a compile-time `TurnState` decision and imp-2..5 bind without the general overlay anyway, this is a targeted overlay-scope extension for `EC-I-O-WARNING` only. (For all other ECs, end-of-imp-1 pop is correct.)

## 9. THE pc-RANGE INTERCEPTOR — the as-built runtime design

> **This §9 is the design of the runtime interceptor** (the owner-directed pc-RANGE architecture: WHEN handler bodies
> are synthetic pc-ranges run by the bounded dispatcher, as declaratives are). §5 remains the feature-semantics spec.
> Every literal C# below is the emit contract.
>
> **Spec facts read directly from the standard:** (i) §14.9.49.4 GR3 is a TIERED priority scan
> (a F1-file → b F1-mode → c F3 file+L3 → d F3 file+L2 → e F3 L3 → f F3 L2 → g F3 L1/EC-ALL; "the first declarative
> that satisfies the selection criteria is executed," tiers "applied in order," source order only WITHIN a tier);
> §14.9.28.4 GR17 binds WHEN matching to exactly GR3a–g ⇒ **the matcher is tier-ordered, NOT written-order** (the
> binder's "first written-order match wins" comment is wrong for cross-tier cases). (ii) GR20 realizes the
> fatal/nonfatal split at the RAISE SITE's static fatal-ness + the existing `-1/-2` protocol ⇒ **`fatal` need NOT be
> threaded into the matcher** (dead plumbing — dropped). (iii) GR16 + NOTE 8 make FINALLY part of "the end of the
> PERFORM"; GR20's fatal branch routes to §14.6.13.1.3 (abnormal termination, never re-entering the end of PERFORM)
> ⇒ the **FINALLY-on-fatal contradiction is NOTE 8 vs GR20**, NOT NOTE 9 (which concerns a programmer's transfer
> out); chosen default = FINALLY on normal/EXIT paths only.

### 9.0 Architecture summary

| Piece | Home | Mechanism | Spec |
|---|---|---|---|
| **imp-1** (guarded body) | INLINE in the host paragraph `case`, inside a `try` | ordinary emission under the GR14 overlay (already bound) | GR15 |
| **WHEN selection** (tier-ordered match + COMMON compose) | a `PerformFrame.Matcher` **closure** — pure match arithmetic + `__RunUse` calls, NO goto/RESUME/EXIT inside it | `RunTopFrame` walks the frame stack | GR17→§14.9.49.4 GR3a-g, GR19 |
| **imp-2 / imp-3 / imp-4 bodies** | **synthetic anonymous pc-range paragraphs APPENDED above the main pc space** | the existing `__RunUse(id,pc,pc)` → nested `__Dispatch` → `catch(ResumeSignal)` | GR17/18/19 |
| **imp-5 (FINALLY)** | INLINE trailing block after imp-1 | ordinary emission | GR16 |

Handler *bodies* are pc-ranges (not lambda bodies), so RESUME reuses `ResumeSignal`→`__RunUse`→`-2` verbatim and the
matcher closure contains nothing C# forbids in a lambda. The one friction (an appended handler region is on the
top-level fall-through chain) is walled off by ONE gated dispatcher-bound change. The one new control primitive is
`HandlerExitSignal` — a sanctioned sibling of `ResumeSignal`/`StopRun`/`ProgramReturn` (NOT a second dispatch
mechanism), required because EXIT-PERFORM-from-a-handler crosses the nested-`__Dispatch` C# call boundary a goto/pc
cannot.

**Resolved decisions:**
1. **Placement — APPEND above main pc space + a gated WALL.** Reject plain append (BLOCKER: appended region is
   fall-through-reachable — the last real paragraph runs the handlers on implicit end-of-PD, §14.9.18). Reject the
   below-`EntryPc` pre-binding DFS (must re-derive F3 identity in a 2nd parse walk, reconcile `SentenceContext[]` vs
   `StatementBlockContext[]`, bind handler bodies OUT of lexical order — losing §8.4.2.2 in-section resolution +
   §15.30 LOCATION anchoring). APPEND binds handler bodies EXACTLY where they bind today (in `EcBindExceptionPerform`,
   correct scope/overlay/`InF3When`); the wall costs one gated line.
2. **Matcher — TIERED, not written-order** (spec-mandated, §9 preamble (i)).
3. **`__IoCheckEc` — frame consulted at the TOP**, before the F1 file/mode USE switch (§14.9.49.4 GR6 + GR17: a
   matching WHEN IGNORES the USE).
4. **`fatal` — DROPPED** (§9 preamble (ii); `EcDispatchExpr` keeps its 2-arg signature ⇒ zero caller edits).
5. **`RunTopFrame` — top-down WALK with deferred `Handling`-clear**, not "peek top" (nested F3: an EC in an inner
   imp-1 that matches only the OUTER WHEN must reach the outer handler, GR17 for the outer PERFORM).
6. **FINALLY defect — NOTE 8 vs GR20** (not NOTE 9).
7. **OO-method F3 — loud reject (keep 0899), never silent-drop** (the appended-handler pc falls outside the method's
   contiguous slice ⇒ the WHEN body would silently never run).

### 9.1 pc-range synthesis — data-flow

`CollectParagraphs(pd)` runs first, unchanged; after it `_paras.Count` (`mainCount`) and `Declaratives.Count`
(`declCount`) are frozen (`ProcedureTableBuilder.cs:86`). Handler paragraphs are bound in-context during the main
bind loop and appended after it.

**A. Per-unit side-list on `ProcedureTableBuilder`** (parallel to the appended paragraphs; NOT `_paras`, so the main
bind loop never re-binds them):
```csharp
private readonly List<BoundParagraph> _f3Handlers = [];
private readonly List<int> _f3Owners = [];              // owning PerformId per handler (parallel)
public IReadOnlyList<BoundParagraph> F3Handlers => _f3Handlers;
public IReadOnlyList<int> F3HandlerOwners => _f3Owners;

/// Register one already-bound F3 handler body (imp-2/3/4) as a synthetic, UNREFERENCEABLE pc-range paragraph
/// appended above the whole main pc space (ISO §14.9.28.4 GR17 — a WHEN handler is an inline declarative run by
/// the bounded dispatcher). Returns its pc. An empty body still gets one no-op pc (the empty-USE precedent).
public int AddF3Handler(IReadOnlyList<BoundStatement> body, int performId, int line)
{
    int pc = _paras.Count + _f3Handlers.Count;          // mainCount + ordinal (dense, collision-free)
    _f3Handlers.Add(new BoundParagraph("(exception-checking PERFORM handler)", new[] { body }, line));
    _f3Owners.Add(performId);
    return pc;
}
```
Handler `useId` (for `__useActive[id]`, reused by `__RunUse`) is DERIVED, not stored:
`useId(pc) = declCount + (pc − F3HandlerBasePc)`, where `F3HandlerBasePc` is `mainCount` (`_paras.Count`, frozen
after CollectParagraphs) as `StatementBinder` records it on `BoundProgram` (C below); `__useActive` is sized `declCount + H`.

**B. `EcBindExceptionPerform` redirects imp-2/3/4 into pc-ranges** — the in-context binding (overlay popped at the
current line 69; `InF3When` at 74) is preserved verbatim; only the DESTINATION changes from an inline list to
`AddF3Handler`, and the pc threads onto the node. imp-1 and imp-5 stay inline. Replaces the current lines 73–84:
```csharp
// OO-method F3 PERFORM is a narrow STAGED GAP (the class pc space is per-method contiguous slices; an appended
// handler pc falls outside every method slice → would silently never run). Reject loud, not drop — keep 0899.
if (ctx.CurrentMethodScope is not null)
    return F3StagedInMethodStub(p, imp1, withLocation);   // imp-1 + FINALLY inline as today

int performId = ctx.EcState.NextF3PerformId();            // per-unit counter (labels + HandlerExitSignal id)
int line = p.Start.Line;
bool savedInWhen = ctx.EcState.InF3When;
ctx.EcState.InF3When = true;
var whens = new List<BoundExceptionMatch>();
for (int i = 0; i < whenPhrases.Length; i++)
{
    var body = host.BindBlocks(whenPhrases[i].statementBlock());
    int pc = ctx.Table.AddF3Handler(body, performId, line);
    whens.Add(new BoundExceptionMatch(headers[i].Mode, headers[i].Ops, pc));
}
int? otherPc  = p.performWhenOther()  is { } o ? ctx.Table.AddF3Handler(host.BindBlocks(o.statementBlock()), performId, line) : null;
int? commonPc = p.performWhenCommon() is { } c ? ctx.Table.AddF3Handler(host.BindBlocks(c.statementBlock()), performId, line) : null;
ctx.EcState.InF3When = savedInWhen;
var final = p.performFinally() is { } f ? (IReadOnlyList<BoundStatement>)host.BindBlocks(f.statementBlock()) : null;  // imp-5 inline (GR16)

bool handlerHasExit = HandlerBodiesContainExitPerform(p);   // region-C/handler scan, stops at nested performStatement
var node = new BoundExceptionPerform(imp1, whens, otherPc, commonPc, final, withLocation, performId, handlerHasExit);
```
Binding out of the generic loop but IN lexical context is correct: overlay popped (base `TurnState`, GR21/GR22),
`InF3When` gives the RESUME-NEXT relaxation, GO TO banned (COBOLNET1608). The GR14 overlay wrapped ONLY imp-1 (current
lines 64–69), so imp-2/3/4 bind against base `TurnState` for free.

**C. `StatementBinder.Bind` appends the side-list after the main loop** and records the base pc:
```csharp
int handlerBase = bound.Count;                    // == mainCount (_paras.Count, frozen)
bound.AddRange(table.F3Handlers);                 // pcs handlerBase..handlerBase+H-1, 1:1 with allocation
return new BoundProgram(bound, table.EntryPc, table.Declaratives, Ctx.EcState.BuildFeatures(),
    DebugSubjects: table.DebugSubjects.Count > 0 ? table.DebugSubjects : null,
    F3HandlerBasePc: table.F3Handlers.Count > 0 ? handlerBase : null,
    F3HandlerOwners: table.F3Handlers.Count > 0 ? table.F3HandlerOwners : null);
```
`bound[handlerBase + k]` is handler k, matching the pc on the node. `__N = Paragraphs.Count` now includes handlers,
so `EmitDispatchMethod` emits a `case` per handler automatically; each is reached ONLY via `__RunUse(id, pc, pc)`.
Synthetics are in NO name map (unreferenceable — the `AddAnonymousParagraph` precedent). `EntryPc` and every existing
pc are untouched ⇒ byte-identity holds for non-F3 units. **The OO/method path (`StatementBinder.cs:246`) does NOT
append (F3-in-method is loud-rejected in B) — but MUST still not mis-set `F3HandlerBasePc`.**

### 9.2 Runtime additions (`src/Cobol.Net.Runtime/`)

**`PerformFrame`** (`Exceptions/PerformFrame.cs`) — matcher takes NO `fatal`:
```csharp
public sealed class PerformFrame
{
    /// Tier-ordered WHEN selector the emitted PERFORM installs. Returns the per-statement dispatch action
    /// (-1 handled-continue / -2 RESUME NEXT / >=0 pc [unreachable from a WHEN body — bind-rejected COBOLNET1610])
    /// or DispatchResult.NoHandler when no WHEN/OTHER selects (ec,file) — the protocol's one "nothing selected" value
    /// (kb/Work PB2723). file==null for a non-I-O condition. (ISO §14.9.28.4 GR17-19.)
    public required Func<string /*ec*/, string? /*file*/, int> Matcher { get; init; }
    public bool Handling { get; set; }                   // GR21 transparency
    internal long Activation { get; set; }               // stamped by PushPerformFrame — the activation boundary
}
```

**`ExceptionEngine` additions** (`ExceptionState.cs`) — a List-backed stack (so `RunTopFrame` can index it), the
push that stamps the activation, and the nesting-correct top-down walk that stops at the activation boundary:
```csharp
private readonly List<PerformFrame> _perform = new();
public void PushPerformFrame(PerformFrame f)
{
    f.Activation = _activations?.CurrentActivation ?? 0;   // ModuleStack.CurrentActivation — never the emitted code
    _perform.Add(f);
}
public void PopPerformFrame() => _perform.RemoveAt(_perform.Count - 1);

/// Select and run the innermost matching WHEN handler (ISO §14.9.28.4 GR17 — the closest exception-checking PERFORM
/// whose imperative-statement-1 is executing in THIS activation; GR21 — a frame is transparent to ECs raised while
/// it is handling). Frames tried in THIS resolution stay marked Handling until it completes, so an EC raised inside
/// a selected (outer) handler is not re-caught by a skipped inner frame whose imp-1 is suspended.
public int RunTopFrame(string ec, string? file)
{
    var marked = new List<PerformFrame>(4);              // per-raise (EC path is rare); re-entrancy-safe
    long running = _activations?.CurrentActivation ?? 0;
    try
    {
        for (int i = _perform.Count - 1; i >= 0; i--)    // innermost → the running activation's outermost frame
        {
            var f = _perform[i];
            if (f.Activation != running) break;          // the activator's frames: reached only by propagation
            if (f.Handling) continue;                    // GR21 — its own imp-1/handler is transparent
            f.Handling = true; marked.Add(f);            // deferred clear ⇒ stays Handling for the whole walk
            int a = f.Matcher(ec, file);                 // runs imp-2 (+COMMON) synchronously iff it matches
            if (DispatchResult.RanAHandler(a)) return a;
        }
        return DispatchResult.NoHandler;                  // → caller falls to __EcDispatch (USE)
    }
    finally { foreach (var f in marked) f.Handling = false; }
}
```
**Static facade** (`ExceptionState`): `PushPerformFrame` / `PopPerformFrame` / `RunTopFrame` delegators.

**`HandlerExitSignal`** (`Control/Signals/HandlerExitSignal.cs`):
```csharp
/// EXIT PERFORM, EXIT PARAGRAPH or EXIT SECTION executed inside a Format-3 handler pc-range (imp-2/3/4) — unwinds the nested __Dispatch/__RunUse/
/// matcher frames back to the owning PERFORM boundary, where `catch … when (Id==n)` lands control before FINALLY
/// (ISO §14.9.14.4 GR4 / §14.9.28.4 GR16). Id disambiguates nested F3 PERFORMs. EXIT PERFORM inside imp-1 or imp-5
/// is a plain goto, never this signal.
public sealed class HandlerExitSignal(int id, HandlerExit exit) : Exception { public int Id { get; } = id; public HandlerExit Exit { get; } = exit; }
```

**Activation boundary** (kb/Work PB442, superseding the depth snapshot and the method floor first built here; the
`Activation` stamp and the `break` in the block above): `ExceptionEngine.PushPerformFrame` stamps each frame with `ModuleStack.CurrentActivation`, and `RunTopFrame`
stops at the first frame another activation pushed. Every activation mechanism (CALL, function activation, nested
CALL, every method) pushes a ModuleStack frame, so none can forget the boundary; `ProgramTable.CallProgram` and the
method body carry no frame-stack code. A propagated EC at a CALL site in imp-1 is raised in the activator after the
callee's frame is popped, so it meets the caller's frame (§14.9.33.4 GR2a2). The reading is docs/CONFORMANCE.md §3
D-F3S: dynamic within the activation, bounded by it.

### 9.3 Generated emit shapes (literal C#)

**§9.3.1 The funnel + `__EcPerform`** (per class, gated `UnitHasF3Perform`). `EcDispatchExpr` keeps its 2-arg
signature (no `fatal`, no caller edits):
```csharp
public string EcDispatchExpr(string ecNameExpr, string fileExpr) =>
    ecState.UnitHasF3Perform ? $"__EcPerform({ecNameExpr}, {fileExpr})"
    : ecState.UnitHasF3       ? $"__EcDispatch({ecNameExpr}, {fileExpr})"   // byte-identical non-F3 text
    :                           "-3";
```
```csharp
private int __EcPerform(string __ec, string __f)
{
    int __a = ExceptionState.RunTopFrame(__ec, __f.Length == 0 ? null : __f);
    return __a != DispatchResult.NoHandler ? __a : __EcDispatch(__ec, __f);   // GR17/18 win over USE; else USE
    // (a unit with no USE Format 3: the body is `return ExceptionState.RunTopFrame(...)`, NoHandler included)
}
```
The `__EcDispatch`/`-3` fallback is gated on `UnitHasF3` so a **no-declarative** F3 unit never references the
(unemitted) `__EcDispatch` — THE BLOCKER FIX, paired with §9.5's gate widening.

**§9.3.2 The tier-ordered matcher + COMMON composition** (per F3 PERFORM, `n = PerformId`). The emitter builds
`(tier, whenIdx, opIdx, testExpr, imp2Pc)` for every operand, **sorts by (tier, whenIdx, opIdx)**, emits arms in
that order. **AS-BUILT tier = the full §14.9.49.4 GR3a→g rank** (`0` bare file-name [GR3a], `1` open-mode [GR3b],
`2` file+L3 [GR3c], `3` file+L2 [GR3d], `4` L3 [GR3e], `5` L2 [GR3f], `6` L1/EC-ALL [GR3g]) — file/mode scope
outranks an exception-name, source order only WITHIN a tier. WHEN OTHER (GR18) is the final unconditional fallback:
```csharp
ExceptionState.PushPerformFrame(new PerformFrame { Matcher = (__ec, __f) =>
{
    // GR17 → §14.9.49.4 GR3c-g: tier priority (file+L3 → file+L2 → L3 → L2 → L1), source order only WITHIN a tier.
    if (__f == "MASTER" && __ec == "EC-I-O-PERMANENT-ERROR")                 // tier 0 (file+L3)
        return __RunF3(11, 40, /*common*/ 13, 42);
    if (__ec == "EC-BOUND-SUBSCRIPT")                                        // tier 2 (L3)
        return __RunF3(12, 41, 13, 42);
    if (ExceptionCatalog.UnderLevel2(__ec, "EC-BOUND"))                      // tier 3 (L2)
        return __RunF3(12, 41, 13, 42);
    return __RunF3(/*WHEN OTHER imp-3*/ 14, 43, 13, 42);                     // GR18; else: return DispatchResult.NoHandler;
}});
```
Per-operand test emit (mirrors `__EcDispatch`, `EcEmitter.cs:274-283`, so the two never drift):
```
bare file: ExceptionCatalog.IsIoName(__ec) && __f == {FileKeyExpr(f)}                    // tier 0 (GR3a)
open-mode: ExceptionCatalog.IsIoName(__ec) && __f is not null && CobolFile.OpenModeOf(__f) == {ord}  // tier 1 (GR3b)
file+L3 :  __f == {FileKeyExpr(f)} && __ec == "EC-…"                                     // tier 2 (GR3c)
file+L2 :  __f == {FileKeyExpr(f)} && ExceptionCatalog.UnderLevel2(__ec, "EC-…")         // tier 3 (GR3d)
L3      :  __ec == "EC-…"                                                                // tier 4 (GR3e)
L2      :  ExceptionCatalog.UnderLevel2(__ec, "EC-…")                                    // tier 5 (GR3f)
L1      :  true                                                                          // tier 6 (GR3g, EC-ALL)
```
A WHEN with several operands OR-joins its per-operand arms (each keyed to the same `imp2Pc`), each in its own tier.
The ONE COMMON-composition helper (per class):
```csharp
// GR19: COMMON runs only after imp-2/imp-3 COMPLETES (falls off → -1). RESUME NEXT (-2) is a transfer OUT of imp-2
// (§14.9.33) → skip COMMON, propagate -2. EXIT PERFORM never returns here (it throws).
private int __RunF3(int __u, int __pc, int __cu, int __cpc)
{
    int __a = __RunUse(__u, __pc, __pc);
    if (__a == -1 && __cpc >= 0) __a = __RunUse(__cu, __cpc, __cpc);   // imp-4; -1 → GR20, -2 → RESUME NEXT
    return __a;
}
```
**Action composition** `matcher → RunTopFrame → __EcPerform → raise site` (the raise-site consumption idiom is
UNCHANGED): `-1` at a nonfatal site (no throw) → next inline imp-1 statement = GR20 resume-in-place; `-1` at a fatal
site → `if (__r != -2) throw` fires = GR20 fatal abnormal-termination; `-2` anywhere → suppresses the throw, falls
past the raiser = §14.9.33.4 GR2; `NoHandler` (no WHEN selected) → `__EcDispatch`/`NoHandler` = USE runs as today.

**§9.3.3 Host `EmitExceptionPerform`** (replaces the `ControlFlowEmitter.cs:64` stub):
```csharp
public void EmitExceptionPerform(BoundExceptionPerform p)
{
    var w = ctx.Writer; int n = p.PerformId;
    /* §9.3.2 frame install (matcher closure) emitted here */
    using (w.Block("try"))
    {
        using (w.Block("try"))
        {
            var s = dispatch.SetF3Region(F3Region.Imp1, n);          // imp-1 EXIT PERFORM → goto __f3fin{n}
            Statements.EmitStatementList(p.Imp1);                    // inline, already bound under GR14 overlay
            dispatch.RestoreF3Region(s);
        }
        if (p.HandlerHasExit)
            w.Line($"catch (HandlerExitSignal __eps{n}) when (__eps{n}.Id == {n} && __eps{n}.Exit == HandlerExit.Perform) {{ }}   // handler EXIT PERFORM → §14.9.14.4 GR4");
    }
    w.Line($"finally {{ ExceptionState.PopPerformFrame(); }}");
    w.Line($"__f3fin{n}: ;   // implicit CONTINUE preceding FINALLY (GR4/GR16)");
    if (p.FinallyBody is { } fb)
    {
        var s = dispatch.SetF3Region(F3Region.Finally, n);           // imp-5 EXIT PERFORM → goto __f3end{n}
        Statements.EmitStatementList(fb);                            // imp-5 inline; skipped on fatal throw
        dispatch.RestoreF3Region(s);
    }
    w.Line($"__f3end{n}: ;   // end of PERFORM");
}
```
All three NON-fatal exit paths (normal fall-off imp-1, imp-1 goto, handler throw→catch) converge on `__f3fin{n}`, so
FINALLY runs once on every non-fatal path (GR4/GR16). The frame pops in `finally` BEFORE FINALLY, so imp-5 behaves
"as if in a Format-2 PERFORM" (GR21). The nested `try` is needed so the handler `catch` sits inside the `finally`
that pops the frame. `goto __f3fin{n}`/`__f3end{n}` out of the `try`s is C#-legal (labels are outside the try; a goto
out of a try runs its finally). **FINALLY is skipped on the fatal path** — a `CobolFatalException` is not caught by
`catch (HandlerExitSignal)`, so it unwinds PAST the inline block (§9.6 Q5 default).

**§9.3.4 `BoundExitPerform` emit** (`StatementEmitter.cs:112`):
```csharp
public bool Visit(BoundExitPerform n)
{
    switch (_dispatch.F3Cur.Region)
    {
        case F3Region.Imp1:    _ctx.Writer.Line($"goto __f3fin{_dispatch.F3Cur.Id};"); return true;   // GR4
        case F3Region.Handler: _ctx.Writer.Line($"throw new HandlerExitSignal({_dispatch.F3Cur.Id}, HandlerExit.Perform);"); return true;
        case F3Region.Finally: _ctx.Writer.Line($"goto __f3end{_dispatch.F3Cur.Id};"); return true;   // GR16
        default:               _ctx.Writer.Line(n.Cycle ? "continue;" : "break;"); return false;      // UNCHANGED
    }
}
```
`F3Cur` (region + id) is set to `Imp1`/`Finally` by `EmitExceptionPerform`, to `Handler` by `EmitDispatchMethod`
around a handler `case` (via `F3HandlerOwners`), and **saved/restored to `None` by `EmitInlinePerform`/
`EmitOutOfLinePerform` around their loop bodies** — so a plain EXIT PERFORM inside a nested inline PERFORM within
imp-1 or a handler `break`s that inner loop (§14.9.14.4 GR5a), NOT the F3 PERFORM. This save/restore is load-bearing
(a single ambient flag miscompiles the nested case). Dispatcher hook, around `EmitParagraphBody`
(`DispatchEmitter.cs:115`):
```csharp
bool isHandler = bound.F3HandlerBasePc is int b && i >= b;
var s = isHandler ? dispatch.SetF3Region(F3Region.Handler, bound.F3HandlerOwners![i - b]) : default;
… EmitParagraphBody … ;
if (isHandler) dispatch.RestoreF3Region(s);
```

### 9.4 Binder / bound-node changes
```csharp
public sealed record BoundExceptionPerform(
    IReadOnlyList<BoundStatement> Imp1,
    IReadOnlyList<BoundExceptionMatch> Whens,       // operands + imp-2 pc (no inline body)
    int? OtherPc, int? CommonPc,                     // imp-3 / imp-4 pcs
    IReadOnlyList<BoundStatement>? FinallyBody,       // imp-5 stays INLINE
    bool WithLocation, int PerformId, bool HandlerHasExit) : BoundStatement;

public sealed record BoundExceptionMatch(string? OpenMode, IReadOnlyList<BoundWhenOperand> Operands, int Imp2Pc);
// BoundWhenOperand unchanged. Operands carry Ec/File → the emitter computes each operand's GR3 tier + test.
```
`BoundProgram` gains `int? F3HandlerBasePc = null` and `IReadOnlyList<int>? F3HandlerOwners = null`.

**Source-gen visitor / `StatementChildren`:** imp-2/3/4 are no longer children of `BoundExceptionPerform` (they live
in their own appended `BoundParagraph`s, walked by the per-paragraph pass). Update `BoundStores`/`UsageCollectionPass`
so `BoundExceptionPerform`'s statement-bearing children are **`Imp1` + `FinallyBody` only**; imp-2/3/4 field-usage is
collected at their synthetic paragraphs (automatic once bodies live there).
`BoundExceptionMatch` is no longer statement-bearing.

**`EcBindState`/`EcFeatures` flag flow (Q7):** add an 8th field `HasF3Perform` to the `EcFeatures` positional record,
to `BuildFeatures()`, AND to `.Any` (so `BinderDriver` sets `ecActive=true` → `EcState.Active=true` → the int-form
`__RunUse` is emitted — a pure `PERFORM CONTINUE WHEN EC-BOUND-SUBSCRIPT CONTINUE END-PERFORM` has NO other EC
feature, so omitting it from `.Any` selects the void `__RunUse` and the matcher won't compile). The COBOLNET0899
reject at `EcBinder.ExceptionPerform.cs:35-40` is gone for the program path; the OO-method path is §9.10.

### 9.5 `__IoCheckEc` frame-first + byte-identity gating

**§9.5.1 `__IoCheckEc`** (spec fix, gated `UnitHasF3Perform`). Per §14.9.49.4 GR6 + GR17 the enclosing PERFORM's WHEN
must be consulted BEFORE the F1 file/mode USE switch. **Warning path** (replace `EcEmitter.cs:328`):
```csharp
if (!__en) return -1;
int __wp = __EcPerform(__ec!, __f);            // GR17 — a matching WHEN ignores USE; warning is nonfatal
return __wp == -3 ? -1 : __wp;                 // (non-F3 unit: emits the current __EcDispatch/-3 line unchanged)
```
**Unsuccessful path** (restructure `EcEmitter.cs:333-356`): the F1 switch runs ONLY when no WHEN matched:
```csharp
int __sel = DispatchResult.NoHandler;
{ if UnitHasF3Perform: }  __sel = ExceptionState.RunTopFrame(__ec!, __f);
{ if __sel == DispatchResult.NoHandler: }
    // ... existing F1 file switch (GR3a/GR5), F1 open-mode switch (GR3b/GR6), F3 __EcDispatch (GR3c-g),
    //     outer GLOBAL walk (GR4b) — byte-identical to today ...
if (__sel >= 0 || __sel == -2) return __sel;   // RESUME redirected/suppressed
if (__en && ExceptionCatalog.IsFatalIoStatus(__st)) throw new CobolFatalException(...);   // GR20 fatal default
return -1;
```
A WHEN-handled `-1` correctly falls to the fatal default (GR20 fatal → terminate). When `UnitHasF3Perform` is false
the frame block is not emitted ⇒ byte-identical to today.

**§9.5.2 Gating summary** (every new emission gated so a non-F3 unit is byte-identical):

| Emission | Gate |
|---|---|
| `EcDispatchExpr` → `__EcPerform` (else current `__EcDispatch`/`-3`) | `UnitHasF3Perform` |
| `__EcPerform`, `__RunF3` methods | `UnitHasF3Perform` |
| `__IoCheckEc` frame-first blocks (§9.5.1) | `UnitHasF3Perform` |
| `EmitExceptionPerform` frame install / try-catch(HandlerExitSignal) / finally-pop / labels / matcher | reached only for a `BoundExceptionPerform` node |
| Synthetic handler pcs + `case`s; the wall (§9.5.3); `F3Region.Handler` context | `F3HandlerBasePc is not null` |
| `BoundExitPerform` goto/throw | non-`None` `F3Cur` (`Loop` default unchanged) |
| **Outer** `EmitUseMachinery` CALL gate (`DispatchEmitter.cs:79`) | add `\|\| bound.Ec is { HasF3Perform: true }` |
| **Inner** `__useActive`/`__RunUse` gate (`:166`), sized `declCount + (Paragraphs.Count − F3HandlerBasePc)` | `decls.Count > 0 \|\| bound.Ec is { HasF3Perform: true }` |

`ProgramEmitter.cs:112`: `_ecState.UnitHasF3Perform = unit.Bound.Ec?.HasF3Perform ?? false;`. `OoEmitter.cs:200`:
`ecState.UnitHasF3Perform = false;`. Widening BOTH the outer+inner gates is the no-declarative F3 BLOCKER fix.

**§9.5.3 The fall-through wall** (`DispatchEmitter.cs:73`, gated — reproduce the EXISTING comment verbatim for
byte-identity):
```csharp
int __topExit = bound.F3HandlerBasePc is int __b ? __b - 1 : -1;
w.Line($"try {{ __Dispatch({bound.EntryPc}, {__topExit}); }} catch (ProgramReturn) {{ }}   // GOBACK / called-program EXIT PROGRAM returns to the activator here (ISO §14.9.18 GR2/GR3; §14.9.14 GR3)");
```
Non-F3 unit: `__topExit` renders as literal `-1` and the comment is verbatim ⇒ byte-identical. F3 unit:
`__exitPc = mainCount-1`; when the last real paragraph falls through it sets `__pc = mainCount` and `__atExit`
returns (`:128`) — end of run unit (§14.9.18), never a run into the appended handlers. Only the top-level call is
walled; every bounded `__RunUse`/PERFORM passes its own `__exitPc`, so PERFORM of the last paragraph is unaffected.

### 9.6 RESUME / COMMON / nonfatal / GR21 / FINALLY

- **Q3 — RESUME NEXT skips COMMON (CHOSEN INTERPRETATION, record in D12).** GR17 passes control to imp-4 "at the
  completion of the execution of imperative-statement-2"; RESUME (§14.9.33) is a transfer of control to the implicit
  CONTINUE after the raiser — imp-2 does not "complete," so the GR17→imp-4 hand-off is never taken. `__RunF3` runs
  COMMON only on `__a == -1`; a `-2` short-circuits. The standard does not state this explicitly (COMMON is nominally
  "common") ⇒ a chosen interpretation, not a bare derivation.
- **Q6 — nonfatal resume-in-place is automatic, imp-1 not abandoned.** imp-1 is inline straight-line code; a nonfatal
  raise site (`EmitOverflow`, no throw) does nothing on `-1`, so the next inline statement runs = GR20's implicit
  CONTINUE (§14.6.13.1.4 #2). No block-`try` wraps imp-1.
- **GR21 transparency + nesting** — realized by `RunTopFrame`'s top-down walk with deferred `Handling`-clear (§9.2):
  the selected frame is `Handling` during its own imp-2..5 (transparent to its own re-raises), skipped inner frames
  stay `Handling` for the whole resolution (an EC in a selected outer handler is not re-caught by a suspended inner
  frame), and an inner frame that selects nothing (NoHandler) falls to the outer frame (GR17 for the outer PERFORM).
- **Q5 — FINALLY: inline, normal/EXIT paths only, NOT on fatal abnormal-termination (STANDARD DEFECT, record D12).**
  A fatal, unresumed EC throws `CobolFatalException` from the raise site; the host `catch` is `catch(HandlerExitSignal)`
  only, so it unwinds PAST the inline FINALLY. §14.9.28.4 **NOTE 8** ("the end of the PERFORM statement includes the
  statements in a FINALLY phrase") vs **GR20**'s fatal branch ("execution continues as specified in 14.6.13.1.3",
  abnormal termination — never re-entering "the end of the PERFORM") cannot both hold; chosen default = normal/EXIT
  path only. (NOTE 9 is NOT the authority — it concerns a programmer's explicit transfer out during WHEN processing.)

### 9.7 Staged-GAP boundary (each a loud COBOLNET0899 / dedicated diagnostic — never silent)
✅ **The open-mode WHEN operand form LANDED** (`WHEN EXCEPTION INPUT|OUTPUT|I-O|EXTEND` — GR3b, tier 1: matches an
EC-I-O whose file is currently open in that mode via `CobolFile.OpenModeOf(__f)`; an OPEN-failure's mode is
best-effort). ✅ **F3 PERFORM inside an OO method LANDED** (the pc-slice wiring, §9.10 IMPLEMENTED — the
`F3StagedInMethodStub` 0899 is lifted). The cross-CALL / cross-INVOKE reach is DECIDED, not staged (kb/Work PB442; docs/CONFORMANCE.md §3 D-F3S): the
WHEN stops at the activation boundary, which every frame records (the activation-boundary paragraph in §9.2).
✅ **`>>PROPAGATE` LANDED**: its EC-FLOW-USE half is kb/Work PB368 — §14.9.49.4 GR2 raises from the ONE
`__RunUse` guard through `EcDispatchExpr`, which is `__EcPerform` in an F3 unit, so the condition meets the active
frames under GR17 before the USE declaratives — and the directive itself is the "Automatic propagation" design in
`docs/CONDITIONS_EXCEPTIONS_DESIGN.md`. Remaining staged (kept explicit): exception-OBJECT raise inside
imp-1 (`ObjDispatchExpr`/`__EcObjDispatch` untouched). The single `EcDispatchExpr` funnel sweeps the `PtrEmitter`/`CallEmitter`
sibling raise sites through the frame as well.

### 9.10 F3 PERFORM inside an OO method — the pc-slice wiring (lifts the §9.7 `F3StagedInMethodStub` 0899)

> STATUS: **IMPLEMENTED** (the `F3StagedInMethodStub` 0899 is lifted — an F3 PERFORM inside an OO method compiles
> clean and runs; `PerformFormat3MethodBehaviorTests` exercises the imp-2..5 matrix, the method-local per-activation
> capture and the cross-INVOKE isolation). This section is the as-built record; the C1/C2/C3 corrections in §9.10.1
> are folded into the code.

**The two coupled problems** (both real; the second is the deeper one the §9.1-B comment under-states):
1. **pc-reachability.** A program's `__Dispatch` covers `[0 .. Paragraphs.Count−1]` — the whole pc space, so the
   handler pcs appended at `F3HandlerBasePc = mainCount` are ordinary `case`s it can reach via `__RunUse(id, pc, pc)`.
   A CLASS has NO class-level dispatcher: each METHOD emits its OWN `__MDispatch(startPc, exitPc)` local function whose
   `switch` carries cases ONLY for that method's contiguous slice `[m.Binding.EntryPc .. EndPc]` (`OoEmitter.EmitMethod`
   → `DispatchEmitter.EmitDispatchMethod(bound, w, "int __MDispatch(...)", EntryPc, EndPc)`). A handler pc appended above
   the whole class pc space falls outside every method slice → `default: __pc = __N` → the handler silently never runs.
2. **data-scope (load-bearing).** A method's `__MDispatch` is a LOCAL FUNCTION precisely so it captures the method's
   per-activation locals (LINKAGE formals-as-locals, LOCAL-STORAGE roots re-initialized each activation §14.5.3,
   method-local INDEXED-BY cells) BY REFERENCE — that capture is what makes PERFORM recursion and the implicitly-
   RECURSIVE-method rule (§11.7 / `:12032`) structural. A WHEN handler body (imp-2/3/4) references those same
   per-activation locals, so it MUST run inside the method-local `__MDispatch`. But the program-path handler-dispatch
   machinery — `__RunUse` (calls the instance `__Dispatch`), `__RunF3` (calls `__RunUse`), `__useActive` — are CLASS
   members. A class member can neither call a method-local function nor see its per-activation locals. **So the parts of
   the F3 machinery that reach the dispatcher must themselves be method-local.**

**The singular resolution — the SAME pc-range mechanism, re-scoped per context** (NOT a second mechanism; NOT
local-function-per-handler which would fork the EXIT-PERFORM/`HandlerExitSignal` + RESUME/`ResumeSignal` handling the
pc-range path already gives us). Exactly which generated artifact lives at which scope follows the "reaches
`__MDispatch`?" test:

| Artifact | Program | Method (F3) | Why |
|---|---|---|---|
| handler pc-ranges (imp-2/3/4) in `bound.Paragraphs` | appended `[mainCount..]` | appended `[classCount..]` | one allocation scheme (`AddF3Handler`) — the binder is IDENTICAL |
| the frame `Matcher` closure (`EmitExceptionPerform`) | inline in `__Dispatch` case | inline in `__MDispatch` case | emitted where the F3 PERFORM statement is — captures the enclosing local functions |
| `__RunUse`, `__RunF3` | class members | **method-LOCAL functions** | they call `__MDispatch` and their sole caller (the Matcher / `__RunF3`) is method-local |
| `__useActive` | instance field `bool[]` | **method-LOCAL `bool[]`** | per-activation re-entrancy guard (a recursive method needs its own; a local is per-activation by construction) |
| `__EcPerform` | class member | class member | body is `a = RunTopFrame(ec,f); a != NoHandler ? a : (UnitHasF3 ? __EcDispatch : NoHandler)` — reaches the handler ONLY through `RunTopFrame`→the Matcher, never `__RunF3` directly, so it is class-callable; a method has no F3 USE ⇒ its fallback is `−3`. **Emitted ONCE per class when `bound.Ec.HasF3Perform` (see §9.10.1-C1 — the class-level gate, NOT the per-method flag).** |
| `__IoCheckEc` | class member | class member — **frame-first branch present when `bound.Ec.HasF3Perform`** | its F3 branch routes through `ExceptionState.RunTopFrame` (`EcEmitter.cs:375`) + the class-member `__EcPerform` (`:336`); a class has no F1/F3 declaratives so its `EmitUseTiers` is empty. **The branch is gated on `ecState.UnitHasF3Perform` AT EMIT TIME — §9.10.1-C1 sets it from the class-level `bound.Ec.HasF3Perform` around the `:219` emission (the per-method flag is false there ⇒ WITHOUT this fix the branch is silently absent — the blocker).** |

The whole chain a raise resolves through: raise site in the method → `__EcPerform` (class) → `ExceptionState.RunTopFrame`
(runtime) → the installed frame's `Matcher` closure (method-local, captures the method's locals + `__RunF3`) → `__RunF3`
(method-local) → `__RunUse` (method-local) → `__MDispatch(hpc, hpc)` (method-local, runs the handler over its
per-activation locals). A handler GOBACK throws `MethodReturn` (`StatementEmitter.cs:254`) which propagates the whole
chain up to the method body's `catch (MethodReturn)` (`OoEmitter.cs:482`) — the exact mirror of the program path's
`ProgramReturn`→`__Activate` catch. Nothing in `RunTopFrame`'s try/finally (the deferred-`Handling` clear) swallows it.

**Binder changes** (small — the allocation is already unit-agnostic):
- `EcBindExceptionPerform` (`EcBinder.ExceptionPerform.cs:62-65`): DELETE the `ctx.CurrentMethodScope is not null` early
  return to `F3StagedInMethodStub`; a method binds the handler pc-ranges exactly like a program (the `AddF3Handler`
  block at `:71-90`). Retire `F3StagedInMethodStub`. The GR14 overlay / `InF3When` / cross-statement bans are already
  scope-independent. (`ctx.EcState.F3Perform=true` still fires — the gate.)
- `BindMethodRoster` (`StatementBinder.cs:242-253`): after the statement-bind loop, mirror the program path's
  `:163-168` — `int handlerBase = bound.Count; bound.AddRange(table.F3Handlers);` and pass
  `F3HandlerBasePc`/`F3HandlerOwners` to the class `BoundProgram` (null when `table.F3Handlers.Count == 0`, so a
  no-F3 class is byte-identical). CLASS `EntryPc` stays `0`, `Declaratives` stays `null`.
- **Per-method handler slice.** The second bind loop walks paragraphs in pc order, i.e. method-by-method, and a method's
  F3 handlers are all registered by `AddF3Handler` while that method's paragraphs bind — so the appended handler space
  `[classCount .. classCount+H−1]` is partitioned into CONTIGUOUS per-method sub-ranges in method order (PROVEN by the
  loop structure; assert it). Record each method's sub-range on `OoMethodBinding` as `HandlerStartPc` + `HandlerCount`
  (snapshot `table.F3Handlers.Count` at each method's first/again — simplest: in `EcBindExceptionPerform`, when
  `ctx.CurrentMethodScope` is set, stamp the owning method's `Binding` — but the Binding is reachable from the scope;
  ALTERNATIVELY, and preferred for zero coupling, add a parallel `List<OoMethodScope?> _f3HandlerMethod` filled by
  `AddF3Handler` from `ctx.CurrentMethodScope`, then in `BindMethodRoster` compute each method's `[HandlerStartPc,
  HandlerCount]` from it — a method with no F3 handler gets count 0). The contiguity assertion guards the design
  invariant loudly if a future reorder breaks it.

**Emitter changes** (`OoEmitter` / `DispatchEmitter` / `EcEmitter`, all gated so a no-F3 class stays byte-identical):
- `EmitTypeHalf` (`OoEmitter.cs:200-201`): keep `ecState.UnitHasF3 = false`; set `ecState.UnitHasF3Perform` PER METHOD
  (below), not for the class. If ANY method has F3 handlers, emit the class-member `__EcPerform` ONCE (a new
  `EcEmitter` entry that emits ONLY `__EcPerform`, not `__RunF3`/`__RunUse`) after the file/report members, alongside
  the existing `__IoCheckEc` emission (`:219`).
- `EmitMethod` (`OoEmitter.cs:474-484`), when `m.Binding.HandlerCount > 0`:
  - set `ecState.UnitHasF3Perform = true`, `dispatch.DeclCount = 0`, `dispatch.F3HandlerBasePc = bound.F3HandlerBasePc`
    (the CLASS base — used by `EmitDispatchMethod`'s region marking `:122` AND by `HandlerUseId = DeclCount + (pc −
    F3HandlerBasePc)`; sizing `__useActive` to the class total `H` keeps the ONE `HandlerUseId` formula — a method uses
    only its own contiguous sub-range of slots, the spare slots cost a few bytes/activation), restore after the method.
  - emit the method-LOCAL `__useActive`/`__RunUse`/`__RunF3` (a scope-parameterized `EcEmitter`/`DispatchEmitter`
    helper: same body text as the class-member form minus the `private` modifier and with `bool[] __useActive = new
    bool[H];` as a local) BEFORE the `__MDispatch` local function. **C3 CORRECTION:** the existing `__RunUse` body
    HARDCODES the literal `__Dispatch` (`DispatchEmitter.cs:203,215`) — it does NOT read `DispatchName`. The
    scope-parameterized helper MUST render `{dispatch.DispatchName}` (which is `__MDispatch` inside a method) in place of
    the literal, else a method-local `__RunUse` calls a non-existent class `__Dispatch` (C# CS0103). Generalize the
    literal to `dispatch.DispatchName` in the shared body (byte-safe: for the program path `DispatchName == "__Dispatch"`).
  - `EmitDispatchMethod` must emit the method's real slice `[EntryPc..EndPc]` AND the method's handler sub-range
    `[HandlerStartPc .. HandlerStartPc+HandlerCount−1]` (both contiguous) as `case`s in the ONE `__MDispatch` switch —
    generalize its signature to accept an optional second `(from,to)` handler range; the handler cases get the same
    `F3Region.Handler` marking (`:122-124`) the program path uses. The wall is unchanged: the method body's
    `try { __MDispatch(EntryPc, EndPc); }` bounds normal execution at the last REAL paragraph (`EndPc`); the handler
    cases sit above it, entered ONLY via `__RunUse(id, hpc, hpc)`.
- Raise sites inside the method already route through `EcDispatchExpr` (`EcEmitter.cs:39-42`) → `__EcPerform` once
  `UnitHasF3Perform` is set for the method.

**Edge cases / invariants:**
- **Multiple F3 PERFORMs / nested F3 in one method** — all handlers land in the method's contiguous sub-range; all use
  the method-local `__RunUse`/`__RunF3`. `PerformId` (`NextF3PerformId`, per-class-unit) stays unique within the class;
  the `__f3fin{n}`/`__f3end{n}` labels and `HandlerExitSignal.Id == n` guard are method-body-scoped, so even id reuse
  across methods could not cross-talk (distinct local scopes) — uniqueness is belt-and-suspenders.
- **F3 method that also has EC-I-O checking** — `__IoCheckEc` (class member) frame-first path (`:372-378`) works via
  `RunTopFrame` + `__EcPerform` (both class-callable), BUT ONLY if its frame-first branch is actually emitted — which
  requires the class-level gate of §9.10.1-C1 (the per-method flag is false at the `:219` class-scope emission). No
  method-local `__IoCheckEc` needed.
- **Cross-INVOKE / cross-CALL exception isolation** — an F3 method invoked (or reached via SELF/SUPER/factory/universal
  dispatch) during an outer element's imp-1 must NOT let its own unmatched raises be intercepted by the ACTIVATOR's
  frame (a method is a separate source element, §14.9.18.3 SR2/SR4a; ECs propagate up only via GOBACK/EXIT … RAISING).
  See §9.10.1-C2 — the per-activation frame-stack FLOOR.
- **A class with a mix** (method A: EC-I-O no F3; method B: F3) — A is byte-identical; B gets its method-local
  machinery; the class emits ONE `__EcPerform` + the existing `__IoCheckEc`. No cross-method interference.
- **Byte-identity** — a class in which NO method has an F3 PERFORM sets `F3HandlerBasePc = null`, appends no handlers,
  sets `UnitHasF3Perform=false` on every method, emits no `__EcPerform`/method-local machinery ⇒ generated source is
  byte-for-byte the pre-change output (the zero-scaffolding invariant).


### 9.10.1 Corrections folded into the method wiring

The C# emission model is sound (a field-stored lambda calling a method-local function compiles — C# promotes
the referenced local function to a closure method; per-activation ref-captured locals, the `__MDispatch`↔`__RunF3`↔
`__RunUse` mutual-local-function recursion, and the two-range switch all hold). Three defects were corrected:

- **C1 (BLOCKER — `__IoCheckEc`/`__EcPerform` frame-first gate scope).** `__IoCheckEc`
  (and the new class-member `__EcPerform`) are emitted at CLASS scope in `EmitTypeHalf` (`OoEmitter.cs:219`), where
  `ecState.UnitHasF3Perform == false` (set at `:201`; flipped true only PER METHOD, later, inside `EmitMethod`). The
  frame-first branches in `EmitIoCheckEc` (`:334` warning path, `:372-378` unsuccessful path) read
  `ecState.UnitHasF3Perform` AT EMIT TIME, so the class `__IoCheckEc` would emit WITHOUT them ⇒ an I/O WHEN (tiers 0-3:
  bare-file / open-mode / EC-I-O-name FILE) inside a method never preempts the (empty) USE tiers → the fatal-status
  default terminates the run instead of running imp-2. **FIX:** in `EmitTypeHalf`, gate the class-member `__IoCheckEc`
  + `__EcPerform` emission on the CLASS-level `bool classF3 = bound.Ec is { HasF3Perform: true }` (which is already true
  when ANY method has an F3 PERFORM — `EcBinder.ExceptionPerform.cs:29` sets `EcState.F3Perform` before the method-stub
  check, flowing into `BuildFeatures`), and set `ecState.UnitHasF3Perform = classF3` for the DURATION of those two
  emissions, then restore. Keep the per-method `UnitHasF3Perform` for the raise-site `EcDispatchExpr` gate (so a non-F3
  method's raises stay `-3`, preserving byte-identity) and for the method-local machinery. Byte-safe: a class with no
  F3 method keeps `HasF3Perform == false` ⇒ the flag stays false ⇒ `__IoCheckEc` renders byte-identically to today.
- **C2 (MAJOR — cross-INVOKE/cross-CALL frame-stack isolation).** `ExceptionState._perform` is one run-unit-wide stack
  and `RunTopFrame` walks ALL of it; `ProgramTable.CallProgram` only does a FINALLY-side `TrimPerformTo` (defensive
  cleanup — it does NOT hide the activator's frames DURING the callee). So an F3 method M2 invoked during outer element
  M1's imp-1 (M1's frame P1 live), raising an EC M2's own frame doesn't match (or raising OUTSIDE any imp-1 — M2's raise
  sites emit `__EcPerform` because `UnitHasF3Perform` is a per-UNIT gate), has `RunTopFrame` walk up into P1 → M1
  wrongly consumes M2's internal EC. The owner-stated default (design §9.2: "a called program's raise is not intercepted
  by the caller's frame") is the CORRECT reading; `TrimPerformTo` alone under-realizes it. **FIX (the singular, O(1),
  byte-safe mechanism):** add a per-activation FLOOR to `ExceptionEngine` — `private int _floor = 0;`,
  `RunTopFrame`'s loop becomes `for (int i = _perform.Count-1; i >= _floor; i--)`, plus `int RaisePerformFloor()` (sets
  `_floor = _perform.Count`, returns the old floor) and `RestorePerformFloor(int old)`. Raise the floor at **F3-method
  ENTRY** (emitted in `EmitMethod` for a method with `HandlerCount > 0`, gated — so byte-identical for non-F3 methods):
  `int __fl = ExceptionState.RaisePerformFloor(); try { <existing __MDispatch call + catch MethodReturn> } finally {
  ExceptionState.RestorePerformFloor(__fl); ExceptionState.TrimPerformTo(<depth-at-entry>); }`. This isolates an F3
  method from its activator's frames regardless of entry path (INVOKE/SELF/SUPER/factory/universal) — no per-INVOKE-site
  emission needed. Default `_floor = 0` ⇒ ZERO behavior change for programs and the CALL path (they never raise the
  floor). **SUPERSEDED (kb/Work PB442):** the floor under-realized the same default it was built for — only a method
  holding an F3 PERFORM raised it, so a CALLed program and an ordinary method still ran the activator's WHEN whenever
  their raise sites consulted the stack. Each frame now records its activation and `RunTopFrame` stops at the first
  foreign one (§9.2's activation-boundary paragraph); the floor and `TrimPerformTo` are deleted.
- **C3 (MINOR — see the emitter changes above):** the scope-parameterized `__RunUse` must render
  `dispatch.DispatchName`, not the hardcoded literal `__Dispatch`.

