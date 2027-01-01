# DESIGN — Edition / Version-Correctness Framework ("N per-edition compilers")

> Status: DESIGN — **IMPLEMENTED.**
> Scope: the four-compilers-in-one machinery — construct registry, reserved words, gating
> (introduction / removal / obsolete / behavior-variant), `EditionContext` threading, the version
> test matrix, and the version-gating audit. Upholds the HARD INVARIANTS (typed-native, spec-first,
> singular pattern, four editions in one).
> SSOT cross-refs: `docs/DESIGN.md` §16 (G0–G8), `docs/VERSION_TEST_MATRIX_DESIGN.md`,
> `docs/VERSION_CHANGE_REFERENCE.md`.

> **Consumer of these primitives.** This doc owns the version-gating FRAMEWORK PRIMITIVES (`EditionInfo`,
> `IDiagnosticSink`, `ConstructRegistry`, `constructs/`, `EditionSeverityPolicy`) — the single version table. Their
> main consumer is ONE `VersionConformancePass`: parse is a SUPERSET (§2.7), the gates that stand outside the pass are the
> DESIGN-version-conformance-pipeline §1.1 ledger, and emit runs only on a clean tree. ⚠ **NO `.Syntax` back-ref on
> bound nodes** — the pass is TWO-ARM (bound-node type/attribute + a presence-based parse-tree arm for syntactic
> introduction/removal gates); see
> `docs/rearchitecture/DESIGN-version-conformance-pipeline.md`.

## 1. What the framework rules out

Each of these is a way edition facts drift apart when they have no one home below the front end:

- **Edition metadata copied into the frontend** because the registry stands above it: a construct's name, year and citation written twice.
- **The severity decision written at each site** (`if (permissive) warning else error`).
- **Reverse-engineering a failed parse**: matching the offending token and the lookahead to guess which construct a closed grammar
  alternative refused.
- **A second gating mechanism**: an inline year comparison with a code of its own, which has no registry row and so never enters the version
  matrix.
- **An "edition" object that is also the diagnostic sink of string messages.**
- **A hand-ticked status** of what is gated, which goes stale and cannot be trusted as the gap list.

---

## 2. Design

### 2.1 One lowest-layer assembly: `WiseOwl.Cobol.Editions`

`src/WiseOwl.Cobol.Editions/` (namespace `WiseOwl.Cobol.Editions`) is referenced by **both** `Frontend`
and `Compiler` (and transitively `Cli`), and references only `WiseOwl.Cobol.Runtime`. The registry, reserved words, severity policy, and
edition value sit *below* the frontend, so every layer consumes the *same* metadata and the *same* policy.

```
WiseOwl.Cobol.Editions           (bottom of the compiler stack, above the runtime)
  EditionInfo.cs             immutable edition value + capacity (and its files by area: .Source, .DataDivision, .Files, .Procedure)
  EditionWindow.cs           the availability window of a construct, a function, an exception-name
  EditionSeverityPolicy.cs   the ONE severity decision, from `Acceptance`
  EditionDiagnostic.cs       structured diagnostic record
  IDiagnosticSink.cs         report channel (frontend + compiler both implement/consume)
  EditionCodes.g.cs          (generated) the edition-gate codes
  Constructs.g.cs            (generated) const id per the construct catalogue row
  ConstructDialectStatus.cs  one catalogue row
  ConstructRegistry.g.cs     (generated from the construct catalogue) Entries
  ConstructRegistry.cs       hand-written Find + VerdictAt + the Check() gating funnel (partial)
  ReservedWords*.cs, ContextSensitiveWords*.cs   the word tables (generated) and their questions
  NonstandardExtension.cs    the nonstandard-extension register (§2.11)
  Acceptance.cs              what is accepted beyond the standard (`--strict`, `--permissive`; §2.12)
  CompatibilityMode.cs       whose data and programs are read (`--compat`)
  RelaxedRule.cs             the register of the rules that need not be enforced (§2.12)
  Diagnostics/               the severity, the descriptors and the messages, generated from Diagnostics/Rows/
```

### 2.2 `EditionInfo` — the immutable edition value

```csharp
namespace WiseOwl.Cobol.Editions;

/// The targeted ISO edition + what is accepted beyond it + compatibility mode. Immutable value — threaded, never a global.
public readonly partial record struct EditionInfo
{
    private EditionInfo(int year, Acceptance acceptance, CompatibilityMode compatibility) { … }   // refuses a year that All does not hold
    public int Year { get; }                                 // throws on default(EditionInfo)
    public Acceptance Acceptance { get; }                    // Permissive in a compatibility mode
    public bool Permissive => …; public bool Strict => …;
    public CompatibilityMode Compatibility { get; }          // None is the standard's rules
    public bool Relaxes(RelaxedRule rule) => …               // §2.12
    public static readonly EditionInfo Latest = new(2023, Acceptance.Default, None);
    public static EditionInfo Of(int year, Acceptance acceptance = Default, CompatibilityMode compatibility = None) => …;

    /// Fixed-point digit capacity: 18 at '85, 31 at 2002+ (ISO §2023:8.3.3.3.2 / §2023:14.7 / §2023:13.18.40).
    public int MaxDigits => Year < 2002 ? 18 : 31;
    // … one named property for each rule that differs by edition (DESIGN-version-conformance-pipeline §2.4.3)
}
```

`EditionInfo` is the **single source of the edition's year and severity**. `CompilerDriver.Options` holds the one value and every
stage is handed it: `FrontendOptions` and `EditionContext` require it, the parser's base class holds it
(read only by the predicates of word status and the forward-detects, e.g. `retryPhraseHere()` in the OPEN clause), the frontend preprocessor takes it, and the
compiler driver carries it into the `VersionConformancePass`. No component owns a second settable
`DialectLevel`.

### 2.3 `DiagnosticSeverity` + `EditionSeverityPolicy` — the ONE severity decision

```csharp
// Editions/Diagnostics/DiagnosticSeverity.cs — the ONE severity every stage records: the
// descriptor's column, an EditionDiagnostic's and an EditionVerdict's, the frontend bag's and the binder's records.
// The policy below produces only Error and Warning; the sinks record the severity as given, with no bridge.
public enum DiagnosticSeverity { Info, Warning, Error }

/// The single severity policy. Every site that reports a removed construct, a relaxed rule or an extension
/// asks HERE — never a local `if (permissive)`.
public static class EditionSeverityPolicy
{
    public static DiagnosticSeverity For(ConstructAvailability verdict, EditionInfo ed, bool withoutEffect = false) => verdict switch
    {
        ConstructAvailability.NotYetIntroduced => DiagnosticSeverity.Error,   // both axes: nothing to run
        ConstructAvailability.Removed          => ed.Permissive || (withoutEffect && !ed.Strict) ? DiagnosticSeverity.Warning : DiagnosticSeverity.Error,
        ConstructAvailability.Obsolete or ConstructAvailability.Archaic => DiagnosticSeverity.Warning, // always: still conforming
        _                                      => DiagnosticSeverity.Warning,
    };

    // A rule of the standard, by its row's class (§2.12); a refusal no row describes is an error.
    public static DiagnosticSeverity For(RelaxedRule? rule, EditionInfo ed) => …;
    public static DiagnosticSeverity? ForExtension(EditionInfo ed, bool flagged) => …;   // null: found, not printed
}
```

### 2.4 `IDiagnosticSink` + `EditionDiagnostic` — structured, not stringly-typed

```csharp
public readonly record struct EditionDiagnostic(
    string Code,              // COBOL0900 … or a pinned 08xx
    DiagnosticSeverity Severity,
    string ConstructId,       // the construct catalogue row id (empty for non-registry diagnostics)
    string Message,
    string Where,             // "FD OUT-FILE", "paragraph P1" …
    string Citation,          // ISO §
    EditionFlag? Flag = null); // the obsolete, archaic or removed element, for the flagging options

public interface IDiagnosticSink
{
    void Report(in EditionDiagnostic diagnostic);
    DiagnosticCursor Cursor { get; set; }   // the position stamped onto what is reported while it is set
}
```

The frontend's `DiagnosticBag` (through `BagSink`) and the compiler's `EditionContext` implement or adapt `IDiagnosticSink`, so
`ConstructRegistry.Check` writes the **same structured
diagnostic** from both layers. Rendering to text (`error COBOL0900: …`) happens once, at the CLI
boundary.

### 2.5 `ConstructRegistry.Check` — the one funnel, sink-based and layer-neutral

```csharp
public static partial class ConstructRegistry
{
    // GENERATED half (ConstructRegistry.g.cs): Entries.
    public static ConstructDialectStatus? Find(string id);
    public static ConstructDialectStatus Row(string id);             // throws on an unregistered id
    public static bool IsAvailable(EditionInfo edition, string id);  // the quiet twin: the same row, no report
    public static EditionVerdict? VerdictAt(EditionInfo edition, string id);

    /// THE gating entry point. Layer-neutral: takes EditionInfo + a sink, so the FRONTEND calls it too.
    /// `where` localizes the diagnostic.
    public static void Check(EditionInfo edition, IDiagnosticSink sink, string id, string where)
    {
        if (VerdictAt(edition, id) is not { } verdict) return;
        // … the message of the availability, with the citation of the edition it names
        sink.Report(new EditionDiagnostic(verdict.Code, verdict.Severity, id, message, where, citation, verdict.Flag));
    }
}
```

The code is the row's own for a removal; for an introduction it is the 0900 band where the row also has a removal edge, else the row's
code (a pinned one, or 0900); an obsolete or archaic element is 0903.

**The window is one type for every catalog.** The verdict and its severity are not the registry's own: a
row's `IntroducedIn`/`RemovedIn`/`ObsoleteIn`/`ArchaicIn` columns are its `EditionWindow` (`src/WiseOwl.Cobol.Editions/EditionWindow.cs`),
whose `StatusAt` is the one availability rule and whose `VerdictAt(edition, codes, construct, display)` is the one report
verdict: the availability, the severity `EditionSeverityPolicy.For` dictates, the code the catalog passes for that
availability (`EditionGateCodes`), and the edition flag. `ConstructRegistry.VerdictAt` passes the row's codes; the
intrinsic-function catalog (`IntrinsicSig.Window`, the D8 window, code COBOL1502) and the exception-name catalog
(`EcInfo.IntroducedIn`, COBOL0878, through `ExceptionNameRule.Window`) pass theirs, and a catalog no edition has removed an
element of states no code for one. So a removed element is an error,
and a warning under `--permissive`, whichever catalog holds it, and a fourth windowed catalog writes no fourth
comparison. A row whose construct has no effect on the program says so in `WithoutEffect` (the text that follows "Accepted:" in the
warning); `ConstructRegistry.VerdictAt` passes the fact on, and the construct is an error only under `--strict` (§2.12).

### 2.6 The registry is generated FROM `constructs/`

`constructs/` is the **single source**. `ConstructRegistry.Entries`, the `Constructs.*` id
consts, and `ReservedWords.Table` are **generated**, not hand-maintained:

- `scripts/gen-constructs.ps1` reads `constructs/` and writes the committed `ConstructRegistry.g.cs` (the `Entries` list) and
  `Constructs.g.cs` (`public const string LabelRecordsRemoved2002 = "label-records-removed-2002";` … from the ids).
  `ConstructRegistryDriftTests` holds the generated files to the rows.
- A row carries the display name, the diagnostic code and the citation that the message prints.
- **A row's `citation` (and its `rule1985` and directive-block citations) names the ISO rule, said for the user,
  and nothing else.** `ConstructRegistry.Check` interpolates it into the edition-gate message and passes it as the
  diagnostic's citation, so a C# member, grammar rule, file, "LIVE"/wave status, DEVLOG/register id, diagnostic code,
  VCR row or register remark ("modeled at 85", "companion of <row>") in it is text a user reads and a refactor
  silently edits. The VCR row that records the edition change is the row's `vcr` field, and the register's notes are
  its `description`; `scripts/spec/audit_code_citations.py` (CONSTRUCT-CODE) refuses a citation that carries either. Where the code that gates a construct lives is found from the row's id and
  diagnostic code.
- A call site names a construct by its generated const (compile-checked;
  greppable to one definition): `Check(edition, sink, Constructs.DeleteFile2023, where)`.

### 2.7 Parse-layer: SUPERSET parse, no edition gate in the grammar

The grammar recognises the union of all editions. A version-gated rule never gates at parse time —
it *parses*, and the construct is diagnosed by the ONE `VersionConformancePass`
(`docs/rearchitecture/DESIGN-version-conformance-pipeline.md` §2), which recognizes it from its own parse context or
from the resolved bound fact. The grammar carries no annotation: a grammar action or predicate that recorded a construct would run
during ANTLR's speculative and failing predictions, and so would name constructs the program never wrote (an ordinary typo, `IF W = .`, would
be told "requires COBOL-YYYY").

- The only predicates that read the edition are those of a word's §2023:8.9 status and the two **forward-detects**, where a construct's
  token is a legal user-defined word below its edition: the OPEN clause's `{retryPhraseHere()}?` and the exception-checking PERFORM's
  `{performLocationPhraseHere()}?`. They resolve lexical ambiguity only; the edition diagnostic still comes
  from the pass. Fail-safe: a missed detect degrades to a neutral parse error, never a wrong edition
  claim.
- The vendor JSON/XML `COBOL0313` disposition is a token-keyed vendor hint of `ParseErrorDiagnoses` (a parse-error re-diagnosis of
  hard-reserved tokens, not an ISO edition gate).

### 2.8 A pinned code is a column, not a mechanism

A construct whose code is not of the 0900 band (`0803` ROUNDED MODE, `0810` ALTER, `0811` bare GO TO, `0816` END-ACCEPT and END-DISPLAY,
`0882` CALL ON OVERFLOW) is a `constructs/` row like every other, with its code in the row, and is asked through the same `Check`. It
is therefore in the version matrix.

### 2.9 The reserved-word funnel

The §2023:8.9 reserved-word funnel is part of the `VersionConformancePass` (`CobolWordGate`):

- `CheckedTokenTypes` and `IsProvableUserWordPosition` are grammar-coupled (legitimate for a syntax-facing check) and
  report through the pass's shared sink.
- The set it asks is the session's `ReservedWordSet`, which the `COBOL-WORDS` directive changes.

### 2.10 The version-gating audit

- **The VCR status is derived.** The gating status index of `docs/VERSION_CHANGE_REFERENCE.md` is what its `gate:` anchors and
  the construct catalogue render (`python scripts/doc_audits.py --write-vcr`; the audit refuses a difference), and the harness proves the
  rows, so a status is never hand-ticked.
- **Every row has a positive and a negative fixture**: `VersionMatrixTests` compiles the row's `source` at each edition and asks
  `expectDiagnostic` / `expectDiagnosticBelow` where the window says; `requires` names the older construct a source needs, whose
  gate refuses it below that construct's own introduction.
- **Behavior-variant gating** (rows that *change semantics* rather than accept/reject) has an
  explicit fixture kind: a `variant` field on the construct row carrying the expected *output*
  per edition, asserted by `VersionBehaviorMatrixTests`, which runs the program under
  each `--std` and compares stdout. A candidate not yet investigated is `confirmed: false`: it runs, and its output is not asserted.
  Most behavior edges are proven instead by the conformance suite's cases, each with its output per edition.

### 2.11 The nonstandard-extension register (ISO §2023:4.2.10)

`ConstructRegistry` answers "at which EDITION does an ISO construct exist". A nonstandard extension is the other
question — a construct ISO does not define at any edition — and §2023:4.2.10 owes the user an answer in three parts:
documentation that identifies the extensions for which support is claimed (and the reserved words added for them), a
user-invocable compile-time warning mechanism, and that mechanism flagging only syntactically distinguishable
extensions. All three are read from ONE table, `NonstandardExtensionRegister` (`WiseOwl.Cobol.Editions`,
`NonstandardExtension.cs`): a row per extension (id, display, support, origin, standard form, distinguishable, usage
spellings, reserved words). It is hand-authored C# and not generated JSON because nothing outside the compiler and its
tests reads it; `docs/CONFORMANCE.md` §3.2 is the documentation half. The table joins to `cobol-words.json` `extensionReserved`, to the
grammar's `usageKeyword` and to the binder sites. The warning is
`cobol --flag-extensions` → `CompilerDriver.Options.FlagExtensions` → `EditionContext.FlagExtensions` (the
`--sign-encoding` thread), emitted ONLY through `EditionContext.Extension` as COBOL2894; `--strict` makes it an error, and a use that is not printed is kept in
`EditionContext.UnreportedExtensions` (§2.12). A usage spelling is found by
row in the one usage funnel; a statement or phrase is one `Extension(ExtensionIds.X, …)` call at the one place its
binder accepts it. Not rows: constructs `--permissive` accepts (a violation of a standard rule, flagged
unconditionally through `EditionContext.Removed`), the relaxed rules (§2.12) and implementor latitude (`--sign-encoding`).

### 2.12 What is accepted beyond the standard: `Acceptance` and the relaxed rules (ISO §2023:4.2.2)

A rule of the standard that Wise Owl COBOL need not enforce is a **relaxed rule**. §2023:4.2.2 asks for a warning mechanism that indicates violations, not
for a refusal; here the warning is unconditional. It is a third question beside the other two: not "at which edition
does the construct exist" (the construct catalogue) and not "is this construct outside every edition" (§2.11), but "is this rule enforced".

- **The value.** `Acceptance` (`Default`, `Strict`, `Permissive`) is part of `EditionInfo`, so every stage that knows the edition knows it and no stage has a second
  setting. `CompatibilityMode` stands beside it: a mode is `Permissive` and chooses the default of an option the standard leaves to the implementor
  (`--compat gnucobol`: `--sign-encoding ascii`, `CompilerDriver.Options.SignEncodingInForce`; an explicit option wins). `EditionInfo.Of` is the one way to a value and
  refuses a strict mode. The value is part of `CompileState`, so an external repository and a copied definition remember it as they remember the edition.
- **The register.** `RelaxedRules` has one row per rule: its class, id, clause, the codes that refuse it, what is accepted, what the
  program then does, and the standard form. `docs/conformance/3.14` is its documentation, and `RelaxedRuleRegisterDriftTests` holds the two equal
  and refuses a row no compiler source names.
- **The class.** `Clear`: a reader has one reading of the source, the program does exactly that, and nobody is likely to have written it by mistake with a wrong
  result the warning would not make plain. `MayHideMistake`: everything else that has a meaning.
- **One decision.** `EditionSeverityPolicy` turns a class and an `Acceptance` into a severity: for a relaxed rule (`For(RelaxedRule)`), for an extension (`ForExtension`)
  and for a removed construct (`For(ConstructAvailability)`). No other code tests an option to choose a severity.

  | | relaxed, clear | relaxed, may hide a mistake | extension | removed, without effect | removed, any other |
  |---|---|---|---|---|---|
  | `Default` | warning | error | found, not printed; a warning with `--flag-extensions` | warning | error |
  | `Permissive` | warning | warning | as above | warning | warning |
  | `Strict` | error | error | error | error | error |

- **An option changes the severity, never what is found.** Every use of something the standard does not have is found in every compilation and has a name:
  the row of the relaxed rule, the extension or the construct, or the code of a refusal that `--permissive` tolerates. `CompilerDriver.Result.NonstandardUses()`
  lists them, those that were not printed too, so one compilation without an option answers what `--strict` would refuse. The conformance suite and the NIST run rest on
  it: they compile each accepted program once, and fail one with a use its expectation does not name. `NonstandardUseTests` compiles a sample of every row
  of both registers under every `Acceptance` and requires the same names from each.
- **The seam.** `EditionSeverityPolicy.Judge(rule, edition, refusal)` gives the severity, the message (a warning adds the effect to the refusal's own text) and the flag. The
  binder asks it through `EditionContext.Relaxed(rule, refusal)`, which reports and returns whether the source
  is accepted; a screen that reports a record uses `EditionDiagnostic.Under(rule, edition)`; the parse layer's `ScreenViolation` carries the
  rule. A rule table (`FileControlKeyRules`, `ClausePlacementRules`, `RecordClauseRules`, `StatementPosition`) names the relaxed rule in the row it
  relaxes. The rule a site passes is null where the relaxation does not describe the source.
- **`--strict` and extensions.** `EditionContext.Extension` records the use, and `WarningPromotion` makes the errors of a strict compilation when the last stage has
  reported: a stage in the middle never stops for one. `--suppress` and `--warning-not-as-error` do not weaken `--strict`.
- **One cause, one row.** A diagnostic can have several causes (COBOL2455: the item is numeric, it stands in a table, it is BASED), and a row relaxes the one
  whose meaning was established. The site tells the causes apart before it asks.
- **Forms the grammar does not read** (`LABEL RECORD ARE`, a literal program-name, `ALTERNATE KEY`, a second period, an empty inline PERFORM,
  `1,2` as two operands) are rewritten to the standard's form in the token stream, before the first parse, by `RelaxedTextReading`, and
  reported as COBOL3147. The grammar holds the standard's formats alone, and binder and lowering see one program.
- **The strict reading wins.** A row is asked only after the violation is found, and `RelaxedTextReading` matches only sequences that no format of
  any edition has. So no option changes what a conforming program means.
- **Adding a rule.** Establish what GnuCOBOL does by running it. Choose the class by the definition above. Add the row and its page, a sample to `NonstandardUseTests`, call the seam at
  the one place the rule is checked, and add two suite cases: one accepted with the warning (with the option `permissive` when the row may hide a mistake), its use named in
  `wiseowl/nonstandard/`, and one refused, which the suite compiles under `--strict`.

---

## 6. Settled questions

- **Q1 — Registry generation:** a committed PowerShell script. `scripts/gen-constructs.ps1`
  emits the committed `.g.cs` (as `gen-reserved-words.ps1` does), NOT a Roslyn source generator; the
  diagnostics use the same discipline via `scripts/gen_diagnostics.py`.
- **Q3 — Assembly boundary: no parser dependency.** `WiseOwl.Cobol.Editions` references no ANTLR runtime;
  `Check` takes primitives (`EditionInfo` + `IDiagnosticSink`), and any parse-context mapping stays in the
  frontend. Its one project reference is `WiseOwl.Cobol.Runtime`, the dependency-free
  foundation layer below it, for the Annex C fold (`CobolNames`) that keys its word tables.
- **Q5 — `EditionContext`** is the binder's sink: it holds an `EditionInfo` and implements `IDiagnosticSink`.
- **Q6 — One set of diagnostic rows**, `WiseOwl.Cobol.Editions/Diagnostics/Rows/`, generates every descriptor: `DiagnosticCatalog` and
  `EditionCodes` here, and the parse layer's `DiagnosticDescriptors` in the Frontend.
