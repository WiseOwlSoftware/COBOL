## Entry 4719 — 2026-12-12 14:53 PST — Design: eight god-class candidates of later census records get their §8.3 entries and step notes

The census lists eight god-class candidates that had no entry in DESIGN-architecture-review §8.3 and no Extract note:
`ControlFlowBinder`, `HtmlListingRenderer`, `DialectBehavior`, `PublishedRecordEmitter`, `DispatchEmitter`, `EmitBodyChecker`,
`IlBodyPrinter` and `ParseErrorDiagnoses`. This change designs each one from its members at origin/main d491e69e3f and records
the designs. No code changes.

**What landed.**
- §8.3 entries (14) to (21) in `docs/rearchitecture/DESIGN-architecture-review.md`.
- A second targets file, `docs/rearchitecture/evidence/arch-census/targets/ea506a02d2dedbc580a3fab85b1a6eee211ac680.json`, with
  fifteen `designed` records, and the fifteen Extract notes `file_census_notes.py` renders from it: PB7052 to PB7065 and PB7072.
- The decision note PB7051, and a dated addendum on PB2334 (its wave follows PB7072).

**The verdicts.**
- `ControlFlowBinder`: three steps (the VARYING phrase, the termination status, the PERFORM statement; the last waits for PB2347).
- `HtmlListingRenderer`: two steps (the link vocabulary and markup primitives, then the source section).
- `DialectBehavior`: not a god class. It is an enum and the table it indexes; no note.
- `PublishedRecordEmitter`: one step (the shape facts and the method surface); the emitter stays one type.
- `DispatchEmitter`: two steps (the program-class references, then the debugging members); its USE machinery is PB2334's.
- `EmitBodyChecker`: three steps (type rules, member-reference checks, flow state); the visitor stays one type through them.
- `IlBodyPrinter`: two steps (the frame and the places, then the expressions), the shape the C# printer already has.
- `ParseErrorDiagnoses`: two steps (the file move, then the report, two readers and the shared helpers); the arm table stays.

**Why a second targets file.** The R0 targets file names paths as they were at the R0 record, and the tool refuses a targets
file that names a path the tree lacks, so nothing added to it can be rendered. The new file holds `designed` records only and is
rendered with the R0 findings file, all of whose findings are filed. Evidence: the filing run printed `notes: 15  by kind:
{"designed": 15}`, a following `--rerender` printed `re-rendered: 0` once the records were final, `file_census_notes.py
--self-test` printed `self-test OK` and `self-test R2 OK`, and `python scripts/spec/work.py check` printed `6048 work items,
all well-formed`.

**The adversarial review.** One Opus refuter read the entries and the records against the code. It reported twelve findings.
Each was answered by changing the design:

1. *(14), blocker: "every moved member keeps its text, so no re-read is owed" is false.* The refuter compared each stored 1985
   read's member text at its pin with the tree: `BindPerform`, `BindVaryingLevel`, `BindVaryingOperand`,
   `CheckVaryingOperandRules`, `BindPerformControl`, `BindVarying`, `CheckInlineHeadCardinality`, `CountOperand` and
   `PerformNameRule` were edited after their pins, and step 1 edits `BindPerformControl`'s call. Fixed: the entry and PB7052 and
   PB7054 now say those rows owe their re-read on the wave's branch, which a plain implementer cannot do (PB6510).
2. *(21), blocker: the file move is not a pure move.* `UnownedScopeTerminator`, `GuessCobolIntent`, `FigurativeSpellingMessage`
   and `ClosedFormatResidue` were edited after their pins. Fixed: (21) and PB7064 state the re-read, and (11) keeps its blocker.
3. *(21), major: the readers call private helpers that stay.* `ResidueRefusal` calls `EditionOf`, `ClosedFormatResidue` calls
   `IsLiteral`, `BuildMessage` calls `Truncate`. Fixed: a fifth target, `FaultTokenFacts`, takes the three helpers, so no new
   type calls back into the catalogue; PB7065 drops the "text unchanged" claim and states the re-read.
4. *(18), blocker: the debug runner calls `BoundedDispatch`, which stays, so a collaborator built before `DispatchEmitter`
   cannot compile.* Fixed: a new first step, PB7072, moves `DispatchMethod`, `BoundedDispatch` and the program-class shorthand
   to `ProgramClassRefs`; PB7058 is blocked by it and takes it at construction.
5. *(18), major: PB2334's USE machinery calls `BoundedDispatch` too, and the field names are `DispatchState`'s.* Fixed: the
   PB2334 addendum says its wave follows PB7072; the entry says which names stay `DispatchState`'s; `PlaceRenderer`, which
   spells `__dbgItem` as a literal, is a site of PB7058.
6. *(19), major: `ModuleMemberChecks` needs `isLambda`; `ConstantProblem` calls the alias `T`; `AssignedId` reads three
   fields.* Fixed: the seam takes `isLambda`, `ConstantProblem` calls `EmitTypeText.Format`, and `BodyFlow` is constructed
   over the parameters and the fragment and lambda facts.
7. *(19), minor: "exhaustive only as one implementer of each root" contradicts (20).* Fixed: the claim is gone. The visitor
   stays one type through the three steps because the flow is its fields; after step 3 a cut by root is judged again.
8. *(17), minor: the method surface is built from the emitter's private type constants, and `EmitFamilies` assigns the file to
   a family.* Fixed: the constants move with the surface, and the two new files join the Repository family row.
9. *(15), minor: the prefixes, the class tables and `s_noColumns` were not in the moves, and the source writer takes five
   arguments.* Fixed in PB7055 and PB7056 and in the entry's seam.
10. *(14), minor: the seam renamed `BindVarying`; two members and three comments were missing.* Fixed: the member keeps its
    name, the two members are in PB7052's moves, and `ExpressionBinder` is a site of PB7053.
11. *(14), (21), minor: the inventory code-locations that name a moved member.* Fixed: every note that moves a member a
    register names says the code-locations are re-pointed in the same change.
12. *(16), minor: `DialectBehaviors` has a second reader contract, `All` and `Of`.* Fixed in the entry. The refuter could not
    break the verdict.

The refuter could not break (20), (15)'s layering, (16)'s verdict, (17)'s "one emitter" verdict or step 2 of (14), and found
no entry that adds a cross-layer pair.

**Two things the register's check required.** Every record is blocked by PB2417 (landed), the rule for an extract wave. The
frozen member index predates the Lowering and CIL back-end assemblies and resolves none of their members, so the eight records
over them carry no `moves` line and name their members on their site lines.

**Two gate reds, both in the text of this change, neither in a test.** Run 000001-20261212T192048Z stopped at COMMENT HISTORY
ADDED: the new §8.3 entries named the step notes by id, and a document that describes the current design may name only a
decision or adjudication note. The entries now name the decision record PB7051, which lists the steps
(`python scripts/comment_history.py added` → `COMMENT HISTORY ADDED: GREEN — 0 mark(s)`). Run 000002-20261212T193345Z stopped
at CITATIONS with 21 BARE findings: the records wrote the design document's sections (8.7, 8.3, 8.2, 8.1 and 4) as a bare
section sign and number, which the audit reads as clauses of the 2023 standard. Each now names its document (`DESIGN-architecture-review §8.7`),
as the tool's own text does; the fix is in the targets file and the fifteen notes are re-rendered from it.

