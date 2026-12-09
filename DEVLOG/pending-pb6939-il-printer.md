## PB6939 (first half): the IL printer over the emit module, a typed evaluation stack, and each sentence as statement nodes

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
