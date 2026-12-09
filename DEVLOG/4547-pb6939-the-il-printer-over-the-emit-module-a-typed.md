## Entry 4547 — 2026-12-08 21:01 PST — PB6939: the IL printer over the emit module, a typed evaluation stack, and the first COBOL program printed as IL

Plan r2 P3 (kb/Work PB6939, with PB6918, PB6867 and PB6877 riding it) reworks the interim CIL lowering into an IL
printer over the `EmitModule` the C# printer prints. This branch lands the printer and the builder's stack typing; the
re-probe found that no COBOL program can reach the printer yet, so the interim lowering stays and the wiring, the
deletions and the measurements are the next step.

**The re-probe.** A four-statement program (MOVE, MOVE, DISPLAY, STOP RUN and a DISPLAY after it) compiled with
`--emit-tree` on the base showed every pilot statement already a node, but each sentence's nodes stood inside an
`UnconvertedStatements` recording (the dispatcher's `[BeginStatement, Statement, EndStatement]`), and the program class
still held member runs of text (the NumProfile and data fields, the blank lines, the `Call` method) and the module header
unit (comments, usings, namespace and the repository attribute as text). `Admission` declines any raw-text node, and every
family is still `Unconverted`, so even with the families promoted the printer would refuse every program.

**The IL printer** (`src/WiseOwl.Cobol.Backend.Cil/Printing/`). `IlPrinter` defines the types, then every member in
declaration order, then the bodies; it synthesizes what C# synthesizes (the default constructor, field initializers in
the constructors and the static constructor, the implicit interface implementation as a virtual final new-slot method,
`RuntimeCompatibility(WrapNonExceptionThrows)`, the entry point). `IlBodyPrinter` lowers every statement and expression
kind the tree holds today to branches, `switch` tables, exception regions (a `goto` or `return` across one is a `leave`),
and sequence points (a `StatementScope`'s point, a resume point after a nested scope, a hidden point where control
joins). It prints no statement after an unconditional transfer until a label (PB6867) and emits `conv.r4`/`conv.r8` for
an identity conversion of a float (PB6918). `IlReferences` resolves each tree type and member through the runtime
catalogue; `IlLambdaHost` makes a lambda's method and, for a static one, its cache field.

**The typed stack (CIL0002).** `IlBodyBuilder`'s flow walk now carries each slot's verification type (`IlStackTypes`:
ECMA-335 III.1.5 Tables 2 to 6 and 8, III.1.8.1.2.3, III.1.7.5) and reports an ill-typed operand, store, argument,
return or join as `IlStackTypeException` (`CIL0002`). Two first-run false positives were fixed at the rule: a managed
pointer and a native int stored as each other (a pinned local) are valid, and `box` of a non-value type checks nothing.

**Each sentence as nodes.** `StatementRun.CloseAsNodes` returns a recording that holds only converted statements as those
statements, each mapping a `StatementScope`; the dispatcher closes every sentence this way. The C# is unchanged (the
probe's `.g.cs` is identical). The first oracle capture failed: 6753 checker findings, every one "the module declares no
type '_T_n'", a record struct the data emitter declares as text, named by a statement now outside every recording.
`EmitModule.TextRecords` (`CodeWriter.DeclareTextRecord` in `RecordStructEmitter`) names those structs for the checker.

**Tests.** `IlPrinterTests` print a hand-built module (a loop over a switch, a try/finally, a return before a dead store,
a float identity cast) through both writers, verify it with ILVerify, run it, and pin the two carried rules in its IL;
`IlStackTypeTests` pin one ill-typed body per rule with its well-typed twin. `EmitTreeSamples` reads a `StatementScope` as
the recording it replaced. The whole unit project then failed one drift test (`DiagnosticCursorColumnDriftTests`: the
printer's copy of the sequence-point end rule, `Column + 1`); the rule now lives once, `StatementSpan.PointEnd`, which both
the printer and the interim lowering read (`CilAdmissionCensusPins` pins the new member). Verdicts: unit filter
`DiagnosticCursorColumnDriftTests|Backend.Cil|Lowering.Tree|CodeWriter` 980 of 980; the whole unit project before the
dedupe 46010 of 46011 (that one); Conformance outside the two suite theories 9820 of 9820; the conversion oracle against
the base, `--conversion --families ProgramShell`: CONVERSION, 6807 of 24450 cases moved their tree, 0 their C#, 0 their
Roslyn IL or diagnostics.

**Self-review.** One mechanism per job: the printer decides nothing the lowering decides; the stack rules live in one
class the builder calls; the sentence lift is one method on the run. Siblings: the dispatcher is the one caller that
closes a sentence; `OpenStatements` runs elsewhere hold text and stay hatches.

**The second half (wave 20262399, group A): the pilot program is nodes alone.** The predecessor's seven commits were
cherry-picked onto the base (clean). The re-probe of the four-statement program on this build showed what still held it
out of admission: the program class's member runs (the record's data fields and `NumProfile`s, the blank lines, `Call`) and
the module header unit. Each is now a node: `CodeWriter.Member` places a member node inside a run of text, and the run's
`Close` splits at it, so declaration order holds and blank lines before a member become its `BlankLinesBefore`
(`EmitMember` trivia, with its `Comments`, which only the C# printer prints). `RecordStructEmitter` writes its fields,
profiles and index cells as `FieldDecl`s (an object-reference field declares its nullability, rule D10);
`ActivatedFormalEmitter.EmitCallMethod` returns `Call` as a `MethodDecl` (its try/finally a `Try` node when no copy-out
follows); the module header is `ModuleDecl.Namespace` and `ModuleDecl.Imports` (`ImportDecl`, from `CsNames`' named
namespaces), printed by the C# printer with the banner and directives; a unit that recorded nothing is an empty `Block`.
`hello.cob --emit-tree` then reported `# tree check: clean` and no `Unconverted` node.

**End to end.** `IlPrinterProgramTests` lowers the pilot program, admits it with its six families set `Converted` (and
shows today's statuses decline it), prints it with `IlPrinter` on both writers, verifies it with ILVerify, and runs it: the
output equals the Roslyn image's (`HELLO 0005 +00000000000000000005 [XY   ]`), and `NOT REACHED` after STOP RUN is not in
the image. Three printer defects surfaced and were fixed at their rule: a member of a primitive type (`string.Concat`) is
keyed by its base-library class; `null` of a `Nullable<T>` prints as its default (`initobj` in a temporary); an attribute
array's element prototype is the kind's typed zero, which the validator holds every primitive to.

**The conversion oracle** against the base, first run: 13 checker findings the new nodes exposed: D3 refused a COBOL
word of extended letters (a Roman numeral, Nl; a decomposed accent, Mn), which C# accepts, so D3 is now the C#
identifier grammar with Unicode (`D3_IsTheCSharpIdentifierGrammar`); and a record's object-reference field named BASE or
a carried class's interface, types declared as text, now listed in `EmitModule.OoTypes`. Rerun: `=== ARCH-ORACLE:
CONVERSION — 9541 of 24450 cases moved their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are
identical ===`. With the IL proven identical, the 14 emitted-C# snapshots were re-recorded (the C# presentation: the
using lines lose their comments, `Call`'s try/finally is a block, `Nullable<T>` prints `T?`):
`tests/WiseOwl.Cobol.Tests.Characterization/Snapshots/char_{arithmetic,call,conditionals,group_move,initialize,intrinsics,
move_basic,occurs,perform,redefines,renames,seq_file,string_ops}.85.g.cs.txt` and `char_typedef.2002.g.cs.txt`.

**Tests updated.** The tests that read the header as unit text now read the declaration (`EmitTreeLoweringTests`,
`EmitTreeDumpTests`, `ImportedTypeNameDriftTests`: the imports of a program reaching every conditional import are exactly
`CsNames.ImportedNamespaces`, and no string writes a using directive; `EmittedGlobalNameDriftTests`); `AdmissionTests` and
`AutoBackendTests` read the first decline, now the program shell's empty block; `CodeWriterTests` pins the member run's
split and trivia and the `Member` replay arm; the drift tests classify the named namespaces and `ImportDecl`'s names, and
the hatch ratchet prunes `RecordStructEmitter.Emit`. The whole unit project then failed two: the C# printer's unit-body switch
added a hand throw arm (`ThrowArmRatchetDriftTests`; the body is a recording or a block, read so), and the boundary-layout
fixture's token hash moved because the registrar's `returning:` now spells `BoundaryItem?` (`RuntimeAbiPinDriftTests`; a
spelling with identical IL, so `python scripts/abi_pin.py repin`, `src/WiseOwl.Cobol.Runtime/RuntimeAbi.pin`).

**What stays.** Every family is still `Unconverted`, so `--backend cecil`/`srm` would decline every program through the
explicit floor (`Converted`); the CIL back ends keep lowering the bound tree until the plan's P4 promotes the pilot rows.
The wiring, the deletion of the interim lowering, PB6877's decision and the measurements are the next step.

**Self-review (this half).** One mechanism per job: the member run's split is one method; the header is one node printed
by one printer; D3's grammar lives once and B8 reads it. Siblings: every `w.Member` caller writes inside the class's one
run; the other record-struct emitters' members stay text (their families are not the pilot's).

**Finisher: the imported carried class's interface.** The branch's whole gate at `17e0d8d68c` was RED in one case,
`ExternalRepositoryClassImportTests.AClassOfSeveralSuperclasses_IsImportedWithItsWholeLineage`: the tree's check refused
`global::Cobol.P5580LIB.__CLASSIF_P5580A`, the type of a record field `OBJECT REFERENCE P5580A` where P5580A is a carried
class imported from another group. Typing an object-reference field as a node (`CarrierTypes.Of`, a `ModuleType`) put the
name in front of the checker; `ProgramEmitter.Emit` admitted a carried class's interfaces for the group's own classes only.
The census is now one member, `OoClassSymbol.ReferenceClrNames` (the two halves, and both interfaces when the class is
carried), read for the group's classes and the imported ones alike; `OoClassReferenceClrNamesTests` holds every typed
reference shape (§2023:13.18.60.4 GR22 d), e): FACTORY OF, ONLY, ACTIVE-CLASS) to it. This is the interim kb/Work PB6947
names: a type of another assembly should be typed by that assembly, which needs a new tree type the IL printer can resolve
outside the runtime catalogue (PB6947's addendum of 2026-12-08), so PB6947 stays open. Two review leads rode along: the CIL
section of DESIGN-backend-abstraction.md now states the shell is nodes and the next package is wire, promote and delete;
`IlPrinterProgramTests` reads the pilot's PDB from both writers (one visible point per reachable statement at its line, lines
10 to 14), which a printer that stops marking `StatementScope` points fails (measured by removing the call: 2 red).

