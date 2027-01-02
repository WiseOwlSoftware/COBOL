# DESIGN — Runtime Library Organization (`WiseOwl.Cobol.Runtime`)

Status: §2 is the as-built runtime; §6 records the decisions. Scope: the organization and
API of the runtime `src/WiseOwl.Cobol.Runtime` that Wise Owl COBOL-generated C# programs call. Upholds the hard invariants
(typed-native only; spec-first; one mechanism per job; four editions in one; JSON/XML out of scope).

Cross-dimension dependency: the *compiler-side* references to this runtime are typed. A lowering names a runtime
member only through `RuntimeRefs`, the catalogue `Compiler.SourceGen`'s `RuntimeMembersGenerator` writes from the
runtime's `[GeneratedCodeCallable]` members (DESIGN-emit-tree.md section 4), and the namespaces a generated module
imports are the one list `CsNames.ImportedNamespaces`. So a rename or a namespace move below breaks the compiler's build,
never a generated compile.

---

## 2. The design

### 2.0 Guiding principles
- **ONE owner for run-unit-lifetime state**: a `RunUnit` context object. Everything that is
  *conceptually per-run-unit* is on it. Ambient access via `RunUnit.Current` (see §2.1) so the emitted surface
  need not thread a parameter.
- **ONE canonical mechanism per job** (singular pattern): one file-connector base + polymorphic dispatch; one `Pow10` table; one clock; one status machine.
- **Role-based folders, not word-based**: *value library* (elementary/aggregate value operations) vs *verb runtime*
  (statement implementations) vs *IO connectors* vs *control/inter-program* vs *exceptions* vs *intrinsics*.
- **Typed-native invariant preserved**: the only character-image (`string`) boundaries remain the on-disk file edge
  (`FileConnector`), the Tier-B/EXTERNAL `StorageCell`, and the CALL-ABI adapters. No new byte substrate.

### 2.1 The `RunUnit` context — state ownership and threading
```csharp
namespace WiseOwl.Cobol.Runtime.Control;

/// The single owner of all run-unit-lifetime state (ISO §2023:14.6.1 run unit).
/// One instance per run unit; the ambient current run unit is an AsyncLocal so a
/// host that thread-hops or runs run units concurrently each see their own (one uniform threading model).
public sealed class RunUnit
{
    private static readonly AsyncLocal<RunUnit?> _current = new();
    public static RunUnit Current => _current.Value ??= new RunUnit();

    public ProgramTable   Programs   { get; }   // the registered units, CALL and CANCEL
    public ExceptionEngine Exceptions { get; }  // checking, the raise, and the parts it owns
    public ExternalTable  External   { get; }   // the EXTERNAL records
    public ModuleStack    Modules    { get; }   // the activations now executing
    internal FileRegistry Files      { get; }   // the open-file table and its connectors
    public IClock         Clock      { get; set; } = SystemClock.Instance;   // every reading of the date and time
    public RandomSequence Random     { get; }   // FUNCTION RANDOM's sequence (§2023:15.75.3 AR4)
    internal SortFileTable SortFiles { get; }   // the sort-merge files (§2023:14.6.1 + §2023:14.9.40.4 GR10)
    // … and Switches, Locale, ReportFlow, Transactions, MessageControl, Messaging, Terminal, Screen, SlotImages

    /// A host's run unit for the duration of `body`; the generated Main begins its own with RunUnit.Begin().
    public static void Run(Action<RunUnit> body)
    {
        var prior = _current.Value;
        var ru = StartAfter(prior, serve: true);   // a NEW object; only HostConfiguration carries over
        _current.Value = ru;
        try { body(ru); }                       // an exception filter records how the body ended
        finally { …; _current.Value = prior; }   // the ONE §2023:14.6.11 epilogue (RunMain takes it too)
    }
}
```
**A new run unit is a new `RunUnit` object — on every path.** `RunUnit.Begin()` (the emitted driver's first
statement) and `RunUnit.Run` both construct one, so every member — program table, EXTERNAL store,
MODULE-NAME stack, files, switches, locale, RANDOM sequence, sort-merge file stores, report flow, exception status, the per-class FACTORY
OBJECTS (`RunUnit.FactoryObject<F>()`, ISO §2023:9.3.14.2: created before the first reference "by a run unit") and the
termination status — is fresh by construction. Only the declared HOST CONFIGURATION (`RunUnit.HostConfiguration`:
the clock seam, the object-time debug switch, the messaging settings and the terminal) is carried from the ambient run unit being replaced. The run unit's
use of its terminal's screen (`RunUnit.Screen`, DESIGN-screen-facility.md section 4.2) is fresh like the rest, while the screen itself belongs to the
terminal and is shared by the run units that have it; `Terminate` first leaves that screen, which takes the terminal out of screen mode when no other run unit uses it.

**Static storage belongs to the run unit.** The static items of a unit whose every activation has an instance of its own (a RECURSIVE program's or a FUNCTION-ID's
WORKING-STORAGE and FILE SECTION, §2023:13.5.4 GR1) are "one copy in a run unit" (§2023:8.6.4), so they are never C# statics, of which a process has one. They are the fields of
one object that the module's registrar creates when the run unit registers the module (INTERPROGRAM_DESIGN.md D4, "The static storage object"), reachable only from that
run unit's program table. A run unit of the same process therefore starts in the initial state (§2023:14.6.2.3.2 1)) and cannot see or reset another's, whether they are
active one after another or together. `RunUnit.Terminate`, the ONE termination epilogue `ProgramTable.RunMain` and `RunUnit.Run` both call, closes every file
(§2023:14.6.11 GR2); what a POINTER, OBJECT REFERENCE or dynamic item held (§2023:14.6.11 3), 4, 6) is released with the run unit object, because every COBOL item belongs to an
object of it.

**What the end of a run unit reports, and where it ended**. `RunUnitReport.Write` is the one way the runtime writes to standard error what no statement of the
program can say: the abnormal termination (§2023:14.6.12), the records an implicit CLOSE or commit, a SORT or MERGE transfer, an unconditional ROLLBACK or a RELEASE lost (`IO/LostRecords`, D-LOST-RECORDS), and a failure of the close at process exit. An abnormal
termination's report is the condition's line and then the place, from `Control/TerminationPlace`: the exception's own stack, read against the portable PDB every back end writes with one
sequence point for each statement (DESIGN-listing.md section 6.9). It is read at the outermost boundary (`ProgramTable.RunOnThisThread`, `CallFromHost`) and never before, so a run that does
not end abnormally pays nothing, and a failure to read it leaves the condition's line alone.
- An activation is the run of frames between two activation boundaries (`ProgramTable.Activate`, `ActivateMain`, a method body's C# method); its innermost frame at a sequence point is the statement
  at work. The program is found by its generated class (`ProgramNode.InstanceType`), a class and method by their repository attributes.
- The place is a true one or none. The CLR's compiler records the place of an instruction where the evaluation stack is empty, so a value the lowering holds across COBOL statements is marked
  (`LocalDecl.HeldAcrossStatements`), and the C# back end keeps it off the evaluation stack. In optimized code some instructions have no recorded place; a dispatcher's frame
  without one makes the report name the statement that executes the procedure, and say so.

**No run-unit state in a static.** A writable static field in `WiseOwl.Cobol.Runtime` is PROCESS-lifetime state
only (docs/DESIGN.md, "What the runtime keeps per process": caches, identities, records of the process, and the per-thread
overwritten-before-use subscript scratch cell).

**The run unit's thread and the activation resource check.** Every COBOL activation — a CALL, a
user-defined function reference, an INVOKE or inline method invocation — is a chain of .NET frames on the thread that
runs the run unit, so the depth a RECURSIVE program reaches (§2023:8.6.6) is that thread's stack. `Control/ActivationStack`
owns both halves of the rule:

- **The thread.** `ProgramTable.RunMain` runs the main program and the §2023:14.6.11 epilogue on a thread of its own
  (`ActivationStack.RunOnRunUnitThread`) whose stack is `RunUnitThreadStackBytes` = 384 MiB of reserved address
  space, committed only as deep as the run unit goes. The thread is transparent: the ambient `RunUnit` flows to it
  with the execution context, it takes the caller's culture, and whatever escapes it (the `StopRun` unwind the
  generated `Main` catches, or a defect) is rethrown on the calling thread. On the
  host's default stack (about 1 MB for a Windows main thread) a self-CALLing program would die of a CLR stack overflow at a
  depth of about 250 — no exception condition, no §2023:14.6.11 CLOSE.
- **The check.** §2023:14.9.4.4 GR3c, §2023:8.4.3.2.4 GR6c and §2023:14.9.23.4 GR7b give "the resources necessary to execute the
  program are not available" a defined outcome, and Annex A.1 items 14, 89 and 102 let the implementor say which
  resources are checked. The one checked here is the stack: `ActivationStack.IsAvailable` asks the .NET runtime's own
  margin (`RuntimeHelpers.TryEnsureSufficientExecutionStack`, 128 KB on 64-bit, valid on any thread) and, on the run
  unit's own thread, a larger `ActivationReserveBytes` (1 MiB) measured from the thread's start, so the deepest
  activation keeps room for its own statements and for the handler of the activation that fails. `ProgramTable.CallProgram`
  asks it first (before GR3d–f; a CALL and a function activation raise EC-PROGRAM-RESOURCES through the CALL
  carrier), and the emitted head of every method body asks it through `ActivationStack.RequireForMethod`
  (EC-OO-METHOD, before GR7 d). A PROPERTY clause's synthesized accessor executes no statement and is not checked.
- **A performed range.** Every execution of a range is one call of the unit's dispatcher, and one whose range a GO TO left
  stays active (§2023:14.9.28.4 GR5). The dispatcher asks `ActivationStack.RequireForRange` first: one comparison with a
  thread-static floor `RangeReserveBytes` (256 KB) above the bottom of the run unit's stack, below the activation reserve,
  which is the room of the deepest activation's own PERFORMs. The end is a `CobolImplementorFatalException`, because no
  exception-name covers it (D-PERFORM-ACTIVE-LIMIT).
- **No catch-and-rethrow on the activation path.** A catch block runs on top of the stack the exception was thrown
  from, so a `throw;` inside it starts a nested dispatch there: a condition crossing N boundaries would stack N dispatches, and the
  EC-PROGRAM-RESOURCES of an exhausted recursion would overflow the stack again while unwinding. The GR3i boundary mark
  in `CallProgram` is therefore an exception FILTER (`MarkBoundaryCrossing`),
  which runs in the dispatch's first pass in the same innermost-first order and declines the condition.

The size is chosen from measurement, not guessed. The target is the depth GnuCOBOL 3.2 reaches on its default 8 MB
stack with a minimal self-CALLing program — 74,687 activations, after which it dies of SIGSEGV with no message —
reached by the same program under its most expensive frame shape here. Measured per activation (deep recursion runs
mostly in the JIT's first-tier frames) and the depth at 384 MiB:

| program | KB per activation | depth at 384 MiB (Windows) | (Linux) |
|---|---|---|---|
| minimal RECURSIVE self-CALL | 1.5 | 256,126 | 143,146 |
| the same under `>>TURN EC-ALL CHECKING ON` | 3.9 | 104,585 | 92,137 |
| twenty statements and LOCAL-STORAGE | 2.5 | 156,190 | 139,121 |
| the same under `>>TURN EC-ALL CHECKING ON` | 12.4 | 32,566 | 66,029 |

(The Linux column ran the IL runtime without ReadyToRun code under WSL; fully optimized code — tiered compilation
off — costs 1.2 to 4.3 KB per activation for the same four programs.) A recursion through PERFORM is not an
activation and is not checked: §2023:14.9.28.4 GR2 makes it undefined, and its NOTE 1 names the stack overflow.

Rationale: `AsyncLocal` (not `ThreadStatic`) because the correct scope is the *logical* run-unit activation, and it
is correct across `await`/thread-pool hops. Hot
members read `RunUnit.Current` once and keep it in a local.

**One route to the run unit's parts, and no static type that repeats them.** Generated code and the runtime both name a part of
the run unit through the run unit: `RunUnit.Current.Programs.CallProgram(...)`, `RunUnit.Current.Exceptions.Set(...)`,
`RunUnit.Current.External.Cell(...)`, `RunUnit.Current.Modules.Name(...)`, `RunUnit.Current.Switches.Get(...)`. A static class that
forwards to a part is not written: it is a second name for every member, and each new member needs two declarations. The lowering
takes the receiver of every such call from `RunUnitNodes` (`Lowering/Emit/RunUnitNodes.cs`).

A statement that asks one part many times holds it: the checking scope of a statement sets a flag for each condition its line enables, some twenty
under EC-ALL, so the generated scope reads the engine once into a local (`CheckingScopeEmitter.GateScope`). A loop of five statements under EC-ALL runs
in 3.7 s with the held engine and in 6.0 s with a read of the run unit at each flag. A statement that makes one such call reads `RunUnit.Current` in place; a local for
the whole method would be read by every program, checked or not, for a cost that a CALL loop and an I-O loop do not show.

What the exception engine holds is divided by what it answers. `ExceptionEngine` decides whether a condition is checked, raises it
and keeps the statement context; `Exceptions.Last` (`LastExceptionStatus`) is the last exception status the EXCEPTION functions read;
`Exceptions.Propagation` (`ExceptionPropagation`) is what crosses to an activator; `Exceptions.Declaratives` (`DeclarativeActivations`)
the declaratives now executing; `Exceptions.PerformFrames` (`PerformFrameStack`) the active exception-checking PERFORM statements; and
`Exceptions.Arguments` (`ArgumentExceptions`) the argument rules of the functions and the value returned when one is not met. The
engine writes the parts together where one event concerns several (`Set`, `SetIo`, `SetObject`, `Clear`). The I-O status needs no part
of its own: `SetIo` is the whole of it. `ProgramTable.Addresses` (`ProgramAddresses`) is the same division for the program table: a
program's or function's address, apart from its activation.

`CobolFile` stays a static class, and so do the statement runtimes `AcceptSource`, `CobolSort`, `MessageControl`, `CobolScreen` and
`AsyncMessaging`. They are no such second name: `FileRegistry` and what lies under it are internal, so `CobolFile` is the public
boundary of the file system, and the others hold the statement's own logic and use several parts.

**The value library reads the run unit through the same route.** A numeric, text or table kernel that finds an EC condition asks
`RunUnit.Current.Exceptions`; it takes no engine argument. A kernel is often a C# operator, a conversion or an indexer
(`CobolDec`, `CobolTable.At`), which cannot take one, and compile-time folding depends on the read being ambient: a body that asks the
run unit is not folded, because it is evaluated under `RunUnit.TryRunAmbientFree`. The cost was measured: an unchecked test costs 1.1 ns through `RunUnit.Current.Exceptions` and 0.4 ns through a held engine, and the decoding of a nine-digit DISPLAY image that follows it 14 ns. Nearly every such
read is on the path that raises; the ones on the successful path (`IsChecked(DataIncompatible)` before a numeric image or an edited
picture is decoded) stand before the decoding of a whole character image.

### 2.2 IO — one `FileConnector` base, three organization subclasses, one registry
```csharp
namespace WiseOwl.Cobol.Runtime.IO;

/// Shared control logic for every organization (ISO §2023:9.1.13 status machine + §2023:14.9.30/§2023:14.9.35 read-position
/// state + OPEN/CLOSE/mode + host path). Organization-specific record SELECTION is abstract.
internal abstract class FileConnector
{
    public string Status { get; protected set; } = FileStatusCode.Success;   // §2023:9.1.13
    internal OpenModeMachine Modes { get; }                    // the open mode; §2023:14.9.49.4 GR6 USE-declarative mode scoping
    protected bool OptionalAbsent, LastReadUnsuccessful, PrevOpWasSuccessfulRead;   // the shared position pair
    public string HostPath { get; private set; }               // the physical file; an ASSIGN USING association replaces it

    public string Open(FileOpenMode mode);                     // shared preamble → OpenCore; returns the status
    public string Close();                                     // shared → CloseCore
    // The READ preconditions, written ONCE for every organization. Order IS the rule inside
    // SequentialReadGuard: §2023:14.9.30.4 GR2 '47', then GR21's '46' poison, then §2023:9.1.13.4 1c's '10' — which is
    // "first time" only BECAUSE its own arm arms the poison. Random side: §2023:9.1.13.5 3b's '23', never '46'.
    // The guards are PURE. A READ or START entry never assigns Status itself: a failure returns through
    // Unsuccessful, which applies §2023:14.9.30.4 GR18 / §2023:14.9.41.4 GR7 through the virtual InvalidateFilePosition;
    // a success through ReadSucceeded or StartPositioned.
    protected string? ReadOpenModeGuard();
    protected string? SequentialReadGuard();
    protected string? RandomReadAbsentOptionalGuard();
    protected string? StartOpenModeGuard();
    protected string Unsuccessful(string status);             // InvalidateFilePosition, then the status
    protected string ReadSucceeded(string status);            // re-arms the '43' gate, clears the '46' poison
    protected string StartPositioned();                       // '00', clears the '46' poison
    protected virtual void InvalidateFilePosition();          // keyed connectors also clear their FPI validity bit
    protected abstract string OpenCore(FileOpenMode mode, FilePresence presence);   // takes the ONE presence probe
    //   (Open also answers GR3/'37', GR10/'39' and GR16's write capability/'37' before OpenCore is reached)
    // The organization's body of each statement, each returning the I-O status: WriteOperation, RewriteOperation,
    // ReadStep(previous, …), ReadRandomOperation, DeleteOperation, StartFirstLast(last). Sequential adds ADVANCING / LINAGE.
}

internal sealed class SequentialConnector : FileConnector { … }  // record sequential, line sequential, print; LINAGE
internal abstract class KeyedConnector    : FileConnector { … }  // what the two keyed organizations share
internal sealed class RelativeConnector   : KeyedConnector { … }
internal sealed class IndexedConnector    : KeyedConnector { … }

/// The per-run-unit connector registry + the GC-finalizer deferred-close queue. ONE lookup keyed by COBOL
/// file-name; dispatch is polymorphic on FileConnector.
internal sealed class FileRegistry { … Enter/Open/Close/Read/Write/Status/CloseAll … }
/// The registrations of a program's SELECTs, which enter their connectors in that table, and the clauses that follow one.
internal sealed class FileRegistration { … Register/RegisterRelative/RegisterIndexed/RegisterCodeSet … }
```
**One presence probe, three answers (`HostFile.Probe` → `FilePresence`, in `IO/Host/HostFile.cs`).** "Is the
physical file there?" is asked in exactly ONE place in the runtime, and its answer has **three** states —
`Absent` · `Present` · `Unauthorized` — because the standard prices two of them differently: §2023:9.1.13.6 GR5
sets '35' when *"the physical file is not present"*, while §2023:14.9.27.4 GR3 sets '37' when *"the file … is present
and insufficient authority exists to open the file"*. `File.Exists` cannot express that — it swallows every
access error and answers `false` — so it is **banned** everywhere under `Runtime/IO` (with `FileInfo.Exists`; the probe is
built from the raw `File.GetAttributes`). `FileConnector.Open` takes the probe once per OPEN, answers GR3 there and hands the result to
`OpenCore(mode, presence)`, so an organization body sees only the two-state Table-18 question it is entitled to
and no two probes in one statement can disagree; `DeleteFileStatement.Execute` takes the same probe for §2023:14.9.10.4
GR14/GR16. GR3's short-circuit deliberately **excludes OUTPUT**: GR18 makes OUTPUT a creation that never
consults presence, and a directory the process may write but not list legitimately accepts a new file, so an
OUTPUT authority failure comes from the creating stream and the shared `catch` instead. OPEN and DELETE FILE both take
the one probe.

**One write-capability probe, asked in the OPEN contract (`HostFile.PermitsWrite`, same file).** Presence is not
capability: a read-only file is `Present` and perfectly observable, and §2023:14.9.27.4 GR16 still requires '37' —
*"If the I-O phrase is specified, the file shall support the input and output statements that are permitted for
the organization of that file when opened in the I-O mode"* — as does §2023:9.1.13.6 item 6 a) 1. for EXTEND and
OUTPUT. **Neither rule names an organization**, and Table 20 is why they cannot: REWRITE sits under the I-O
column for sequential, random *and* dynamic access. So `FileConnector.Open` asks the question ONCE, for
I-O/EXTEND/OUTPUT on a `Present` file, immediately before `OpenCore` — the second half of the same contract
that already owns GR3 and GR10 — and an organization added later inherits the answer instead of re-earning it.
The probe is a real write open (`FileMode.Open` + `FileAccess.Write` + `FileShare.ReadWrite`, nothing written),
because a read-only attribute, a Unix mode bit and a deny-write ACE are three mechanisms with one consequence
and only the host can rank them; opening without writing leaves content and last-write time untouched, which is
what GR25 (*"the file is not affected"*) requires of the open that is about to fail. Only
`UnauthorizedAccessException` is an answer — every other `IOException` propagates to `FileConnector.Open`'s
ONE catch, which asks the host ONE question first: `HostFaultClassifier.IsSharingRefusal` (Windows
`ERROR_SHARING_VIOLATION`/`ERROR_LOCK_VIOLATION`, Unix `EWOULDBLOCK` from .NET's `flock`). A sharing refusal is
§2023:9.1.13.9 GR1's '61' — another run unit's connector holds the file, and the host said so — and only the residue
is §2023:9.1.13.6 GR1's '30', *"no further information is available"*. DELETE FILE asks the same question of the host before it deletes (`HostFile.IsHeldByAnother`, an
exclusive read request, inside the RETRY loop) and answers §2023:9.1.13.9 GR2's '62', because a Unix unlink never
consults open handles and would otherwise destroy a file another run unit holds open. INPUT is excluded and the exclusion is load-bearing: a read-only file supports everything
Table 20 permits in the input mode, and item 6 a) 3.'s read-capability question is already answered eagerly by
the sequential reader and the keyed `Attach()`. `PermitsWrite` is asked once, in
`FileConnector`. A sequential connector's I-O and EXTEND streams *are* write opens, while the relative and
indexed arms only read their store, so only one ask in the OPEN contract gives every organization the same answer for the
same read-only file ('37').

**One host-path OPEN, one named role for each use of a handle (`HostFile.OpenConnectorStream` / `HostFile.OpenConnectorWriteStream` / `HostFile.OpenConnectorStore` / `HostFile.OpenAuxiliary` / `HostFile.CreateSortWork`, and the transient-file, RERUN-device and message-device roles, same file).**
The third question `HostFile` owns is *"what may every OTHER handle on this physical file do while this one is
open?"*, and it is not a per-call-site decision: §2023:9.1.15 puts the in-run-unit gate on the file connectors —
*"Before access to a shared physical file is allowed through an OPEN statement, the sharing mode and the open
mode of that OPEN statement shall be allowed by all other file connectors that are currently associated with
the physical file"*, arbitrated by §2023:14.9.27.4's Table 19 — never on the operating environment's handle.
(⛔ That sentence is §2023:9.1.15's, not §2023:14.9.27.4's.) The share mode is
therefore SPENT here and DERIVED in `FileLockPosture` (below).
`OpenConnectorStream(path, mode, access, share, options)` is a sequential connector's own long-lived read or
read-write stream, and `OpenConnectorWriteStream(path, mode, share)` its write stream; BOTH are UNBUFFERED in every
posture, because the connector above keeps exactly one buffer — its `StreamReader`'s or its `RecordWriter`'s — and can
invalidate or release only the one it owns (below). **That one buffer IS the connector's input-output
areas** (ISO §2023:12.4.5.14.3 GR1): `FileConnector.InputOutputAreas` (the RESERVE clause's integer-1,
registered by `CobolFile.RegisterReserve`, else `IoAreaSizing.ImplementorInputOutputAreas` = 1) × `IoAreaSizing.InputOutputAreaBytes`
(4,096), sized in ONE place, `IoAreaSizing.InputOutputAreaBuffer`. A connector whose file lock admits no
other connector (`SHARING WITH NO OTHER`) releases its records to the medium as its areas fill; one whose file lock
admits a reader or a writer (`AdmitsAnotherRunUnit`: READ ONLY or ALL OTHER) releases at every WRITE / REWRITE
(`SequentialConnector.ReleaseRecord`: GR12 puts the record in the physical file at the statement, and
§2023:9.1.15 GR2 admits the INPUT connector beside a READ ONLY writer), so the posture decides WHEN the areas are emptied,
never WHETHER they exist (the areas are one buffer owned by the connector, so RESERVE has one place to land).
**Only whole records leave the areas** (`RecordWriter`). A WRITE appends the pieces of its record (an advance, a frame head, the
data, a delimiter) and `ReleaseRecord` marks it whole; a record that would pass the areas' size first sends the whole records
before it, in one host write, and one as large as the areas goes out in one write of its own. So a process that dies leaves a
file that ends at a record boundary. A write the host refuses is cut off again where no other writer can be on the file, the
record of that WRITE is withdrawn, and the records promised before it stay for the CLOSE. **They leave** when the areas are
full, at a release another connector may observe, at COMMIT and CLOSE (every end of the run unit closes), and at
`FileRegistry.ReleaseWaitingRecords`: before every OPEN and DELETE FILE of the run unit, an ACCEPT from the console or the screen, a CONTINUE AFTER
and a RECEIVE that waits. A process that ends without unwinding (SIGINT, SIGTERM, SIGHUP, SIGQUIT or their Windows console events, an
exception no one handles) sends them through `RecordWriter.ReleaseAll`, from the signal's thread; what a kill or a crash of the
process takes is the records still in the areas (docs/conformance/7/DOC-A.1-164.md). **The other end of the rule is OPEN
EXTEND** (§2023:14.9.51.4 GR18, the first record written is the successor of the last): a fixed-length file that is no whole
number of records is refused with '39', because a wrong record description looks the same; a line sequential file whose last line
has no delimiter gets it from the first WRITE; and a RECORD VARYING file that ends in an unfinished record loses that
(`SequentialConnector.BehindTheLastRecord`).

**An unfinished record** is what a writer leaves that ends in the middle of its write: the beginning of a frame at the end of a
RECORD VARYING file. Its WRITE was never answered, so it is a record of nobody. `RecordFraming.EndOfTheRecords` is the one place
that tells it from damage for who adds records. All must hold:
- its head, as far as it is there, names a size that the file description allows (a size is a fixed file attribute,
  §2023:9.1.6), and the file ends before that size is reached;
- from no place behind the head does a whole frame end exactly at the end of the file. So a length word that is damaged in the
  middle of the file is never taken for the end: whole records stand behind it;
- a whole record stands before it, or a COMMIT that was decided has its records there. A few bytes of any file look like
  the beginning of a record, and nothing else shows that the file is one of these. A reader asks only the first two: it changes
  nothing, and there is no next record either way.

Everything else is damage, a `TornRecordException`, which every reader's medium-boundary catch makes '30'. Nothing is cut there,
and no record is added. A READ, a START, the record count and the REVERSED count find the end of the data at an unfinished
record: "no next or prior logical record exists" (§2023:9.1.13.4 GR1), and one report for the file tells how many bytes are left out
(`LostRecords.ReportUnfinishedRecord`). Beside a writer of another run unit they first read it again for about a second, because
that writer's append may be partly visible. Who adds records cuts it off, in one place (`EndOfTheRecords.Cut`). The append byte keeps the writers of this runtime away, but not another
tool that is still copying the file and has come to the middle of a record. So the file is watched for two seconds first, twice as
long as a reader waits, because a cut cannot be taken back. A file that grows is not cut: when its last record is whole by then the
new one goes behind it, and otherwise the statement is '30'. Where nothing is to be cut nothing is waited for.
- A writer that shares the end holds the append byte (2.2.2.10). Every writer holds it until its last byte, so a part of a record
  that is found under it has a dead writer. It is cut, the file is synced, and then the record is written: without the sync a
  power failure could bring the old bytes back behind a shorter new record. A COMMIT that may have left the part is finished
  first (2.2.2.6).
- Where the host has no such lock, or the process is ending and cannot wait for it, nothing proves the writer dead. The WRITE
  waits about a second for the end to become whole, and then it is '30'.
- OPEN EXTEND cuts too, under the append byte or with the file to itself. Under commit control the COMMIT does it.
- OPEN I-O cuts nothing: no statement of that open mode adds a record to a sequential file, and the READ ends there without it.

Limits: a writer that dies inside the very first record of a file leaves a file that takes no more records ('39' or '30') until an OPEN
OUTPUT or its removal. A tool that pauses for more than two seconds inside a record is taken for a dead writer. A part whose own bytes look as if a whole record ended with them is '30' (binary data only). A damaged length of the
very last record cannot be told from an unfinished one. Neither can a damaged record whose whole successors are followed by an
unfinished one within the largest record's length of it; the cut then begins at the damaged record. A record of more than 16 MB
is not recognized when it is unfinished ('30'). `UnfinishedRecordTests` cuts each form of record at each byte, before each kind
of writer and reader. `OpenConnectorStore(path, mode, access, share)` is a
RELATIVE or INDEXED connector's long-lived store handle (below), UNBUFFERED: the store is read and
written positionally, one 4,096-byte page per call, and every page passes through the run unit's
page cache for the physical file, whose capacity the OPEN that attaches the connector raises to at least the
connector's areas, one page each (`KeyedConnector.Attach` → `KeyedStore.AttachHandle`, 2.2.1.13; docs/CONFORMANCE.md
DOC-A.1-164). `OpenAuxiliary(path, mode, access)` is a short-lived
bookkeeping handle over a path a connector may already hold — the shared `OPEN EXTEND` write-base measurement,
the §2023:14.9.27.4 GR10 store-header read and the varying framing's parse check — and is **always**
`FileShare.ReadWrite`, because a handle's share mode has to admit the access every outstanding handle already
holds or the host refuses it. Every one of those runs BEFORE the connector's own handle for that OPEN exists,
which is what makes the permissiveness free: this role is never the handle a COBOL statement is served
through and never stands in for a file lock. **A keyed store's pages are not on this list**: they
travel only through the connector's own `OpenConnectorStore` handle, one page per positional call (2.2.1.8). A sharing-active `OPEN EXTEND` measures its write-ordinal
base inside `SequentialConnector.OpenCore`, before the writer exists, where the '30' mapping lives, never from a SECOND handle
on the path it has just opened for WRITE: such a handle (`File.ReadLines`, a three-argument `FileStream`, both `FileShare.Read`)
would be refused, and a refusal outside `FileConnector.Open`'s try would leave the run unit as an unhandled `IOException`, where
§2023:14.9.27.4 GR1 admits only an I-O status. The measurement carries no `HostFile.Probe` of its own, by the one-probe rule above.

**The third role, and the rule it serves: a release is positioned and numbered from the SHARED MEDIUM, at the
moment of the release.** `OpenConnectorWriteStream(path, mode, share)` is a connector's own write handle — `Create`
for `OPEN OUTPUT`, `Append` for `OPEN EXTEND` — and it exists because
.NET has no atomic append: `FileMode.Append` seeks to the end ONCE, at open, and every later write goes at that
stream's own position. For the connector holding the only writable handle there is that is right, and it uses the
plain handle. When the posture admits ANOTHER WRITER it is wrong, and silently: ISO §2023:14.9.51.4 GR19 says of two
connectors extending one shared file that *"the added records follow the records present in the physical file
when it was opened, but are otherwise in an undefined order"* — only their ORDER is undefined — but both
connectors would be anchored at the same offset, so the later flush would write over the earlier record while both WRITEs
report '00'. Such a connector therefore gets `SharedAppendStream`, which repositions at the physical end before
every write, over an UNBUFFERED handle; and `SequentialConnector.ReleaseRecord` — the ONE place a sequential
record is released, reached by all three write arms — flushes it there, because GR12 (*"The successful execution
of a WRITE statement releases a logical record to the operating environment"*) is what makes the '00' a promise
and because a record still in this connector's buffer is one the other connector cannot see, count, or avoid
overwriting. **The predicate is the POSTURE, not a clause**: a handle whose §2023:9.1.15 file lock
admits a writer takes the repositioning stream and flushes each release, which means a
connector declared `SHARING WITH ALL OTHER` (the only mode Table 19 admits a writing sibling beside); and a handle
whose lock admits a READER (`SHARING WITH READ ONLY` too) flushes each release over its plain stream.
Keying it on
"this SELECT wrote a clause" would leave a pair that shares a file without either having written one
writing through two independent buffers.

The same sentence settles the record's IDENTITY, which is the half that shows up in §2023:9.1.16 (*"While locked by a
given file connector, a record is not accessible to another file connector in the same or a different run
unit"*). The ordinal is minted from `PhysicalFileTable.State.ReleasedOrdinal` — one mint per physical file,
seeded by a shared `OPEN EXTEND` from the records already there and reset by a shared `OPEN OUTPUT` — rather than
from a per-connector base plus a per-connector count, under which both connectors would call their first appended
record by one ordinal. `FileConnector.Physical` is how a connector reaches that state and EVERY connector holds it —
Table 19 arbitrates every open over it, and two clause-less connectors may share one physical file,
so a rule about the MEDIUM cannot be gated on a clause. `SharedPhysical` is the §2023:9.1.16 RECORD-LOCKING view of
it, non-null only for a connector whose current OPEN can SET record locks (`ConnectorShare.RecordLocksSetUnder`: a
LOCK MODE clause under a sharing mode other than NO OTHER, §2023:12.4.5.9.4 GR1 and GR3), because the ordinal *is* the
lock identity: a SHARING clause alone (GR1 a), a SHARING or RETRY phrase on the OPEN (GR1 b) 1.) and a clause-less
connector (GR1 b) 2., this compiler's determination: none) set no record lock and so have none to identify.
The same predicate answers `LocksEffective` at every I-O statement. Both are written by ONE call, `AssociatePhysical`, immediately before the
OPEN body runs; the view is derived, never stored beside the state, and the medium question is separate from the
locking one without a second answer.

**The §2023:9.1.15 FILE LOCK is derived, in one place: `FileLockPosture` (`IO/Sharing/`), applied by
`OpenStatement.Attempt`.** §2023:9.1.15 addresses two audiences with one sharing mode and they need two
mechanisms. Inside the run unit — *"Multiple paths of access may exist in the same runtime element, contained
elements, separate runtime elements within the same run unit, or runtime elements in different run units"* — the
gate is Table 19, already run; outside it, *"The successful opening of a file establishes a file lock for the
applicable sharing rules, thereby preventing other run units from opening that file with incompatible sharing
rules"*, and the host's share mode is that lock. It cannot be both, because a share mode names no requester: it
cannot admit this run unit's second connector while refusing a foreign process. So:

- the BASE is §2023:9.1.15's three rules read literally — `NO OTHER` ⇒ `FileShare.None` (*"exclusive access"*),
  `READ ONLY` ⇒ `FileShare.Read` (*"restricts concurrent access … to input mode"*), `ALL OTHER` ⇒
  `FileShare.ReadWrite` (*"allows concurrent access … specifying input, I-O, or extend mode"*);
- a connector with no SHARING specification holds one of those three modes too, given by its open mode
  (`SharingPolicy.ImplementorDefaultSharing`, Annex A.1 items 77 and 131): `OPEN INPUT` is `READ
  ONLY` (⇒ `FileShare.Read`) and every other mode is `NO OTHER` (⇒ `FileShare.None`), so a clause-less updater
  protects its physical file from other PROCESSES exactly as `SHARING WITH NO OTHER` does;
- the registry hands the posture down ONCE per OPEN, ahead of the handle (`c.HostSharing = sharing`; `HostShare` is derived from it
  in `OpenStatement.Attempt`), and nothing re-derives it while the connector is open. **EVERY organization holds a
  long-lived host handle carrying its posture** — §2023:9.1.15 GR3 names none, so all three owe the lock. `KeyedConnector` is where RELATIVE and INDEXED hold theirs: `TakeFileLock` on each `OpenCore` arm that
  has a physical file and `ReleaseFileLock` in the CLOSE and on an unsuccessful OPEN. ⛔ **It is the SAME handle
  the store travels through** — the keyed store engine's pages are read and written positionally through it
  (`Store.RunUnitPageMedium` → `Store.HandlePageMedium`, 2.2.1.8) — because a
  second handle for a page read or write would ask for access the connector's own `FileShare.None` forbids. The handle's ACCESS is `FileConnector.HostAccess`
  (every organization opens its handle, `FileConnector.FileLock`, with it and spells none of its own),
  not the open mode's floor, because the keyed store engine reads the physical file before it writes it in every
  writable mode (the meta pages and the log, 2.2.1.6, point 8; §2023:14.9.51.4 GR29a's release number is a fact of the
  records already there).

There is NO widening and NO handle rebuild. Every pair of the three modes that Table 19 admits already has
mutually admissible base postures, over every *Normal open* cell and every access a handle may take, because a `READ ONLY` connector
admits only input-mode siblings and an `ALL OTHER` one admits every access. The implementor default determines the base of a clause-less connector, so no posture is widened and no handle is rebuilt.

**The whole of the above is the COBOL-2002 FILE SHARING FACILITY, and a COBOL-85 program has none of it; 1985's own rule
answers in its place (owner decision; `DialectBehavior.FileSharingFacility`, VCR
row 7.39).** File sharing and record locking is an optional module (Annex A.4.7), §2023:A.4.1 makes its rules and its I-O status
values optional with it, and its clauses are 2002 introductions, so at `--std 85` (`FileConnector.Edition`, baked into the
connector at registration) `FileConnector.SharingFacilityInEffect` is false. 1985 keys its status 41 to the PHYSICAL file: "file"
means "the physical file regardless of the file-name used in the COBOL program" (§1985:II.2), a second OPEN of it must follow a
CLOSE (§1985:VII.4.3.4 GR5), and status 41 is "An OPEN statement is attempted for a file in the open mode" (§1985:VII.1.3.5).
So `SharingPolicy.Refusal` answers `'41'` for an OPEN of a physical file another connector of the run unit holds open, in every pair
of modes, before the connector's body runs (the file is not affected), where from 2002 the same loop asks Table 19 (41 being keyed
to the file connector there, §2002:9.1.12.6, §2023:9.1.13.7 GR1). Two ASSIGN values name one physical file when they reach one host
path (Wise Owl's mapping, §1985:VII.2.3.3 SR3). Toward OTHER run units 85 promises nothing: the default mode
(`ImplementorDefaultSharing(mode, edition)`) is ALL OTHER, whose host share mode refuses no handle, `FileConnector.Open` takes no
`RunUnitFileLock`, and a host refusal by a process outside the run unit answers `'30'` (§2023:9.1.13.6 GR1), `'61'` being a status
the 1985 edition does not define. Since no sibling of the run unit can be open beside a connector, a COBOL-85 sequential writer
keeps its records in its input-output areas until the area fills, the CLOSE or a waiting point (`FileConnector.OtherConnectorsMayShare` is false
at 85; GR12 releases to the operating environment, as the 2002 clause-less OUTPUT does), and its reader compares only the release
generation. The keyed `StoreTable.AttachCreated` keeps its loud guard at every edition: an OPEN OUTPUT beside a holder of
the run unit is refused before it (Table 19 from 2002, 41 at 85).

**The §2023:9.1.15 FILE LOCK AGAINST OTHER RUN UNITS is Table 19 itself: `RunUnitFileLock` (`IO/Sharing/`), taken by
`FileConnector.Open`.** The share mode above is what a process that takes part in no protocol
meets, and it cannot be the whole of §2023:9.1.15's *"preventing other run units from opening that file with
incompatible sharing rules"*, for two measured reasons: .NET reaches `FileShare` on Unix through ONE advisory
`flock` whose only states are `LOCK_EX` (`FileShare.None`) and `LOCK_SH` (every other value), so rule 2's
*"restricts concurrent access … to input mode"* — admit a reader, refuse a writer — has no expression in it; and
on EVERY host a share mode refuses an open by its ACCESS, so it cannot refuse the truncation of an `OPEN OUTPUT`
when a sibling's posture admits a writer (measured on Windows with the share mode alone: a second run unit's `OPEN OUTPUT`
answers `00` against a file the first holds open `SHARING WITH ALL OTHER`, and empties it, where Table 19 prints
*Unsuccessful open* in every OUTPUT cell). The remedy is not to widen the posture to `FileShare.None`, which
refuses the reader rule 2 admits; it is a second expression of the same table:

- **Publish, then test (`RunUnitFileLock.Take`).** The OPEN publishes its Table 19 COLUMN
  (`Table19.Column(sharing, mode)`) as a SHARED region lock on one byte of the physical file at offset
  2^62 + the column's wire number (the five `ExistingSharingColumn`s; the numbers are a contract between run units
  and are spelled out in the class, not derived from an ordinal), and then asks whether any OTHER description holds
  a column its request ROW refuses (`Table19.Cell(row, column) == UnsuccessfulOpen` over the five columns). A
  refusal is §2023:9.1.13.9 GR1's `61`, the lock is given back, and §2023:14.9.27.4 GR25's *"the file is not affected"*
  holds because the test precedes `OpenCore`'s body on a file that exists. Publishing FIRST is what makes two
  simultaneous OPENs unable to pass each other; it needs a lock the asker's OWN description does not conflict
  with, because the classes that refuse their own kind (NO OTHER, an OUTPUT) would otherwise refuse themselves.
  The table is read, never restated: the cross-run-unit verdict and the in-run-unit verdict are ONE lookup.
- **The host primitive is `OfdRegionLocks` (`IO/Host/`): Linux open-file-description locks** (`fcntl`
  `F_OFD_SETLK`/`F_OFD_GETLK`, kernel 3.15; x86-64 and arm64). Classic `fcntl` locks and `FileStream.Lock` are
  keyed on the PROCESS and are dropped when ANY descriptor the process holds on the file closes, which this runtime
  does constantly for its own bookkeeping handles; an OFD lock belongs to the one descriptor that took it, conflicts
  with every other descriptor (this process's or another's) and never reports the asker's own. The descriptor is
  made with `open(2)` directly (`O_CLOEXEC`), not through `FileStream`, because .NET would take a `LOCK_SH` `flock`
  on it that a sibling's own `FileShare.None` handle would then be refused by. The lock is unlocked explicitly
  before the descriptor closes, so a `fork` holding a copy of it until its `exec` cannot make a CLOSEd lock outlive
  the CLOSE.
- **The connector's own handle is opened with `open(2)` too (`HostStream.Open`, `LinuxHostHandle`).** .NET takes the
  share mode of every handle as a `flock` and offers no way to leave it out for one. NFS, SMB and 9P (the Windows
  drives of WSL) carry a `flock` as a byte-range lock of the WHOLE file, the region map's bytes included, so there a
  connector's share mode and its own column refuse each other and every OPEN OUTPUT answers `61`. `LinuxHostHandle`
  asks the file system's type (`fstatfs`): on those it takes the share mode as an OFD range lock over the bytes below
  2^62, which meets every other handle's share mode, and an outside `flock`, and nothing of the region map; on every
  other file system it takes the `flock` .NET would. The modes, the failures and the order (share mode, then
  truncation) are .NET's, held to it by `HostStreamTests`.
- **Every native call of the runtime is declared once, in `Interop/`.** `LibC`
  (`open`, `close`, `fsync`, `fcntl`, `flock`, `fstatfs`, `ftruncate`, `posix_fadvise`, `statx`, `geteuid`) and `Kernel32` (`LockFileEx`, `UnlockFileEx`, `GetFileType`,
  `GetFileInformationByHandleEx`, `GetVolumeInformationByHandleW`, `CreateFileW`, `GetStdHandle`, `GetConsoleMode`, `SetConsoleMode`) and `NtDll` (`NtQueryVolumeInformationFile`)
  are source-generated `[LibraryImport]` bindings with their string
  marshalling and library search stated in the declaration (System32 for `kernel32` and `ntdll`; `SafeDirectories` for `libc`, which
  on Unix only leaves the application directory out of the probe); `HostAbi.IsLinux64` is the one statement of the
  process shape the Linux-specific bindings assume (`fcntl`'s fixed signature and `LibC.Flock`, the `F_OFD_*` numbers,
  `statx`). The bindings are the host's words only: `OfdRegionLocks`, `WindowsByteRangeLocks`, `HostFileIdentity`,
  `WindowsFileSizeLimit`,
  `HostFile.SyncDirectory` and `McsSocketDirectory` decide what an answer means. `LibC.Flock` states the native
  32-byte size (`Size = 32`): `fcntl` copies the whole `struct flock` back, so a shorter managed struct would be
  written past.
- **OUTPUT asks the host first where the share modes are the lock (`FileConnector.TakeRunUnitFileLock`,
  `HostFile.ShareModesAreMandatory` — Windows, pinned by the measured `HostCapability.Sharing`).** An OUTPUT open on
  a file that exists first requests `FileShare.None` (`HostFile.IsHeldByAnother`) — refused by every outstanding
  handle there is, which is what Table 19's OUTPUT rows mean — before the body truncates anything. This is what
  closes the Windows gap, where there is no region-lock expression and `FileShare` carries every other cell. A host
  with the region lock does not ask: the lock refuses an OUTPUT like any other cell, and a read open of a FIFO waits
  for a writer that is the program's own next statement.
- **Capability is measured.** `OfdRegionLocks.Open` answers null — and `Take` answers `Unavailable` — for a host
  that cannot hold the lock: an ABI it was not written for (the commands and `struct flock` are the Linux 64-bit
  x86-64/arm64 values), no `libc` (Windows, where `FileShare` is mandatory and per-access already), `EINVAL` from
  the kernel (no OFD locks), `ENOLCK`/`EOPNOTSUPP` from a filesystem without byte-range locks — and a path that is
  not a REGULAR file (read from the descriptor with `statx`, opened `O_NONBLOCK` so a FIFO answers at once): the lock
  lives on the inode, so a device node such as `/dev/null` would arbitrate every run unit on the machine that assigns
  it. An unavailable lock
  leaves the connector the file lock its `FileShare` gives, nothing more.
- **One policy, three hosts (`IColumnLockHost`).** `RunUnitFileLock.Take` is the POLICY — the
  column an OPEN publishes (`Table19.Column`), the columns its row refuses (`Table19.Cell`), the wire number of each
  (`RunUnitFileLock.WireNumber`) — and speaks to the host of the process through `IColumnLockHost.Establish`,
  chosen ONCE (`RunUnitFileLock.HostOfThisProcess`): `OfdColumnLockHost` where `OfdRegionLocks.Available` (Linux
  x86-64/arm64), `HandleColumnLockHost` where the share modes are mandatory (Windows,
  `HostFile.ShareModesAreMandatory`), `SidecarColumnLockHost` everywhere else. All three publish BEFORE they test and
  never count the asker's own publication, which is the whole of the race-freedom argument — and they do it because the
  protocol is written ONCE: `ColumnLockProtocol.Establish` (begin, publish, test, keep or abandon, every
  host failure `Unavailable`) is the one implementation of `IColumnLockHost.Establish`, and a host derives from it and
  supplies only a `ColumnRequest` — `Publish` (`Published`, `Conflict`, `Exhausted` or `Unavailable`), `OthersHold` (its own
  publications left out), `Keep` (give back what the superseded hold published that the request replaced) and `Abandon`
  (give back only what the request added). The supersede rule, the kept flag, the exhausted publication's test
  (`ColumnLockProtocol.Unpublished`) and the exception mapping are not restated per host (`ColumnLockProtocolTests`
  holds every arm of the mapping once). Adding a host is one `ColumnRequest` and one line in the choice. A hold can be REPLACED by a new request (`Establish`'s `supersedes`;
  `RunUnitFileLock.Amend`, `Revert`): the new column is published on the same hold (Linux: a second byte of the one
  description; sidecar: a second holder file; Windows: a second byte through the holder's own handle) while the old
  stays published, the test ignores both, and the old goes only when the request is admitted — the connector's re-OPEN
  after a CLOSE under commit control, whose kept lock must never be free (2.2.1.10, "A CLOSE under commit control");
  `RunUnitFileLockAmendTests` observes it on every host of the machine with a racing run unit sent in at the entry of
  every establishment.
- **The Windows host: a column is a byte RANGE (`HandleColumnLockHost`, `WindowsByteRangeLocks`).**
  Windows locks belong to a HANDLE and conflict with every other handle, the asker's own included, so one shared byte
  per column (Linux) cannot answer "does any holder OTHER than me hold this column" about a column the asker holds
  (READ ONLY beside a READ ONLY connector that writes, every OUTPUT). A holder opens a READ handle of its own
  (`HostFile.OpenColumnHolder`: share `ReadWrite`, so it refuses nobody the connector's handle admits) and publishes by
  holding exclusively ONE byte, chosen at random, of its column's 2^32-byte range (`RunUnitFileLock.ColumnRangeStart`,
  from 2^62 + 2^61 + 2^60, past the liveness region); it tests another column by a shared request over the whole range
  (released at once, conflicting only with an exclusive hold, so testers never exclude each other) and its own column
  by two shared requests either side of its own byte. A collision with a holder or a tester's instant costs a retry.
  There is no cap on holders. **The owed-writes byte.** A holder whose connector is an INPUT opener with a
  handle open for WRITING (the re-OPEN of a CLOSE under commit control while its transaction stands, 2.2.1.10; `FileConnector.OwesWrites`, `KeyedConnector.HandleAccess`) holds exclusively ONE byte more, of a sixth range of the
  same width right past the columns' (`HostRegionLocks.OwedWritesRangeStart`), published in the SAME `Establish` request as
  its column (`owesWrites`; both `RunUnitFileLock.Take` and `Amend` carry it, and `Revert` publishes the superseded state
  again). The column is taken BEFORE the OPEN body, so the connector says it from what the CLOSE kept
  (`WillTakeWritableHandle`: the one expression `Lock` opens the handle by), so a kept column is replaced by one that already
  owes, never an instant before; where the column is taken after the body (a CLOSE under SHARING WITH NO OTHER kept a
  `FileShare.None` handle that publishes no column, `KeptHandleExcludesEveryOpen`) the handle the body took says it
  (`FileLock.CanWrite`). It is tested as a column's range is, its own byte left out
  (`RunUnitFileLock.AnotherOwesWrites`). It is the one fact a share mode needs to yield to the right writer. The
  proxy "does any other INPUT opener hold a column" would be satisfied by an unrelated ALL OTHER reader, so
  a `SHARING WITH READ ONLY` OPEN beside a program outside the protocol that holds the file for writing would answer '00' with
  a reader open and '61' without one; the other two hosts have no share mode to yield and publish nothing for it.
  `SHARING WITH NO OTHER` publishes nothing (`Unavailable`): its own handle is
  `FileShare.None`, which refuses the holder's read handle and every other open, so the share mode already says all
  its column would; and a holder that meets a `FileShare.None` handle is `Refused` (every request row refuses the
  first column). A path that is not a disk file, is absent or is refused is `Unavailable`. Two consequences of the
  holder being a HANDLE: a re-OPEN under `SHARING WITH NO OTHER` that replaces a kept lock tests the NO OTHER row through
  the kept holder and, admitted, gives the holder handle way to the connector's `FileShare.None` one (a hold that
  publishes nothing; `Revert` publishes the kept column again through a new handle), the one instant this host leaves,
  the share-mode window of the kept handle (2.2.1.10); and the OUTPUT probe beside a kept holder is a READ
  request that admits only readers (`HostFile.IsWrittenOrExcludedByAnother`, `FileConnector.ProbeHeldByAnother`), which
  the holder admits and every writer or reader-excluding handle refuses, while the OUTPUT rows' columns refuse every other
  run unit's connector. Witness: `RunUnitFileLockAmendTests`, through the host of the machine.
- **The lock-file primitive (`SidecarLockFiles`) and its column policy (`SidecarColumnLockHost`).** macOS has no host
  primitive for the Linux bytes: its classic `fcntl` locks are process-owned, its open-file-description commands are
  private, and `fcntl` is variadic, which Apple's arm64 calling convention passes differently from a fixed P/Invoke
  signature — so the class makes NO native call. A holder's lock is a FILE — `.wolk-<16 hex digits>/<column>-<guid>`
  in a directory BESIDE the physical file (the digits: SHA-256 of the file's name under `HostFile.PhysicalFileKey`,
  the case rule that `HostFile.PhysicalFileComparer` also reads) — held open through `HostFile.OpenLockHolder` (an
  EXCLUSIVE `flock`: `FileShare.None` on Unix, `FileShare.Delete` alone on Windows, where share modes are mandatory
  and the open file must still be renamed) and tested by `HostFile.ProbeLockFile` (a read open under a share mode
  that admits every other reader and writer — a SHARED `flock` — refused only while a holder lives; the kernel drops
  the lock with the descriptor, so a killed run unit holds nothing). ⛔ HOLDERS EXCLUSIVE, PROBES SHARED, so two
  testers sweeping one dead file never read each other as a holder (exclusive probes would make the second
  tester's OPEN '61' for a connector that does not exist). The probe answers four states — `Live` (the sharing
  refusal), `Dead` (opened freely: the caller retires it, below), `Gone`, and `Unobservable` (the process may not open it,
  or it is not a file): an unobservable holder is neither free nor swept, and a request row that refuses its column
  is refused. A lock file PER HOLDER and not per column, because a request row can refuse its own column and a
  `flock` cannot say "anybody but me" about a file the asker holds: the tester skips only its own file. A holder
  creates and locks `pending-<guid>`, verifies the lock is in force (a host that does not refuse the probe — a
  network file system, `DOTNET_SYSTEM_IO_DISABLEFILELOCKING` — is `Unavailable`; a pending file a tester reaped in the
  meantime is retried, not `Unavailable`) and RENAMES it to its final name, so the testers, which read only final
  names, never see a half-published holder; a file they can open freely belongs to a dead run unit and is deleted. The
  CLOSE takes the file's name BEFORE closing the descriptor (a `fork` for `CALL "SYSTEM"` holds a copy of the description
  until its `exec`; a name nobody can see cannot refuse a successor) and the directory with its last file. ⛔ NO NAME A PROBER READS IS DELETED IN PLACE (`SidecarLockFiles.Retire`): where share modes are mandatory a file deleted while another handle has it open stays listed, delete-pending, and every open of it is "access denied", the unobservable holder's answer, which no bound on asking again tells apart; so a lock file there is renamed to `gone-<guid>` (a wire value no tester probes) before it is deleted, and "access denied" is always an answer. ⛔ THE SAME HOLDS OF THE LOCK DIRECTORY (`SidecarLockFiles.RetireDirectory`): the last holder's CLOSE removes the empty directory, and where share modes are mandatory the directory passes through delete-pending under its own name for as long as any other handle on it is open, so a publisher's `CreateNew` inside it and a tester's listing of it are "access denied" — read as a directory this user may not write, so that a waiting region hold would answer `Unavailable` and the store mutex go untaken (measured: 11 of 3,000 two-endpoint rounds under CPU load). So there the empty directory is renamed to `.wolk-gone-0` first (the next number up to 7 when another handle still has that one) and only that name is deleted; a directory with any entry, or one the host will not move while a holder's file is open, stays standing, and a publisher that resolved the old name finds it gone and publishes again (a kill between the rename and the delete leaves an empty `.wolk-gone-` directory; the names are few, so the next lock directory that is removed beside it takes it along, with no listing of the folder). Where an `rmdir` is atomic the same race meets a publisher one step earlier: its `mkdir` answers `EEXIST` because a sibling had just made the directory, the sibling's CLOSE removes it before .NET's own existence check, and .NET throws the `EEXIST` — so `HostFile.CreateLockDirectory` reads `EEXIST` with no FILE at the name as that race and returns (`HostFile.IsClosingSiblingRace`), as .NET on Windows does: with nothing left at the name the publication into the missing directory publishes again, and with a directory there again (a sibling's next publication made it after the CLOSE) the directory is another holder's (14 of 24,000 waiting two-endpoint rounds under CPU load on Linux answered `Unavailable` before it; the directory-again arm covers the closing sibling's race). ⛔ A DIRECTORY IN THE MIDDLE OF ITS `rmdir` IS NOT YET GONE: the kernel marks the inode dead and the name stays resolvable until the remover finishes unlinking it, so for as long as a preempted remover is off the CPU (measured up to 17 ms, 240 consecutive refusals, 8 processes beside 24 CPU burners) the directory answers `stat` and an empty listing while every creation inside it answers `ENOENT`; eight immediate tries in `SidecarLockFiles.Publish` all fell inside that window (1 waiting hold in about 500,000 answered `Unavailable`), so a lost race that repeats is paced by TIME instead — the first retry is immediate, every later one sleeps a jittered span up to twice the longest before it, to 128 ms (`SidecarLockFiles.RetryPauseCeiling`, 12 attempts, about 0.6 s at the ceiling), spent only when the race does not end. A directory
  the process may not write is `Unavailable`, never an exception — except that a user who may not WRITE the lock
  directory still LOOKS: a live or unobservable conflicting holder refuses it. A user who may enter the lock directory but not LIST it cannot look: every holder is unobservable to it, so a request row that refuses any column is refused (the other user of a `0711` parent, whose mode the lock directory copies). ⛔ THE CROSS-USER MODEL: the lock
  directory is created with the permissions of the physical file's directory (`HostFile.CreateLockDirectory`) and a
  holder's file takes the directory's read and write bits and always its owner's own (`HostFile.OpenLockHolder`: the holder probes its own file before publishing it), not the first holder's umask,
  so a second user of a group-writable shared directory can publish into it and read the first user's files (macOS
  gives a new directory the group of its parent). The determination is `docs/CONFORMANCE.md` DOC-A.1-75.
- **The region locks on the same primitive (`SidecarRegionLocks`).** The record locks and the store
  mutex of a shared keyed file (below) are held through a `RegionLocks` endpoint made by the host of the process
  (`IRegionLockHost`, `HostRegionLocks.HostOfThisProcess`): `HandleRegionLocks` where the lock belongs to the
  connector's own handle (Windows `LockFileEx`, Linux OFD), `SidecarRegionLocks` everywhere else. A held byte is a
  lock file in the SAME lock directory, `r<byte as 16 hex digits>-<S|X>-<guid>` (⛔ a wire value), published and
  probed exactly as a column file is (`SidecarLockFiles.Publish`, `Observe`): an exclusive hold is refused by any
  other live holder of the byte, a shared one by an exclusive holder, the asker skips only its own file, a waiting
  hold retries after a jittered pause, and an unobservable holder (or a lock directory the asker may enter but not list) is `Held` to a non-waiting hold and `Unavailable`
  to a waiting one (it cannot wait for a release it cannot see). Classic `fcntl` record locks cannot stand in: they
  belong to the process, and any second connector's CLOSE in the same run unit would drop the first's. A witness can
  run any connector on the lock-file host on any machine (`HostRegionLocks.Forcing`), so the cross-run-unit scenarios
  hold macOS's expression to the same contract as Windows's and Linux's.
- **Guards.** A file opened in one `FileRegistry` and then in a second — a second registry shares nothing with the
  first, neither the `PhysicalFileTable` nor a handle — answers, for every sharing spelling × open mode × sharing
  spelling × open mode × organization (768 pairs), `61` at the second OPEN exactly where `Table19.Conflicts` refuses and
  a success-family status where it permits, through the host of the machine. The lock-file host answers the same table
  over every (sharing × open mode) pair (`RunUnitFileLock.Take(host, …)`); it is plain managed code, so it runs on
  EVERY host (Windows, Linux and macOS) and needs no Mac to witness the macOS path. `RunUnitProcessBoundaryTests`
  is the witness with TWO REAL PROCESSES, which a second registry cannot be: compiled COBOL programs
  hold a file while another process asks for it. A refused OPEN is `61` in every open mode and a refused DELETE FILE
  `62`, each through a FILE STATUS item and a USE declarative alone, both, and neither, and through a RETRY that the
  holder outlasts (and a `RETRY FOREVER` that is released by the holder's CLOSE); the lock comes back with the holder's
  CLOSE while the holder lives, with its run unit's implicit CLOSE, with an abnormal end (a call of a missing program)
  and with a kill that runs nothing; and a child process started while the lock is held does not keep it past the
  CLOSE (the `O_CLOEXEC` guard of `OfdRegionLocks.Open`; the handle's non-inheritance on Windows). It runs on Windows
  and Linux, through the host of the machine; the macOS lock-file host is held to the same table by the other witnesses.

**⛔ DETERMINATION (Annex A.1 item 75, `docs/CONFORMANCE.md` DOC-A.1-75) — WHO IS BOUND.** §2023:9.1.15 binds other RUN
UNITS, and every Wise Owl COBOL run unit is arbitrated by Table 19 on every host: by the region lock (Linux
x86-64/arm64), by the byte-range columns of `HandleColumnLockHost` together with the connector's share mode (Windows,
with the OUTPUT probe above), by the lock files (everywhere else). A process that takes part in no protocol meets only
the share mode of the connector's own handle, whose strength is the host's:

- **On Windows** the share modes are mandatory and per-access: rules 1–3 are enforced as written against every
  process on the machine, with one yielding posture. A share mode refuses by ACCESS, and an INPUT
  opener can owe writes (2.2.1.10), so `SHARING WITH READ ONLY`'s `FileShare.Read` alone would refuse a request Table 19 admits
  beside it. A connector whose first attempt the host refused with its Table 19 column HELD (the table admitted it
  against every Wise Owl COBOL run unit) AND another run unit's connector OWES WRITES (an INPUT opener holding a handle
  open for writing, published with its column: `RunUnitFileLock.AnotherOwesWrites`) is OPENed again with
  `FileLockPosture.WhenOwedWritesAreAdmitted` — `FileShare.ReadWrite` — and the columns, not the share mode, keep out
  every request Table 19 refuses. **Determination:** a program outside the protocol that holds the file for writing
  refuses a READ ONLY request '61' whether or not an INPUT opener that owes no writes is open beside it (an unrelated
  ALL OTHER reader is no reason for the share mode to yield, and its presence changes no answer); and a READ ONLY
  connector's handle admits an outside writer only when its second attempt was made, because a share mode cannot tell
  the owing connector's writer from an outside one. That is the one consequence for an outside program that A.1 item
  75 leaves to the implementor: such a connector's handle stays `FileShare.ReadWrite` for the rest of the OPEN.
- **On Linux** the share mode is one advisory `flock`: rule 1 (`FileShare.None` ⇒ `LOCK_EX`) excludes an outside
  reader and writer that also take `flock`, and rule 2's refusal of an outside writer exists only against a run unit
  of this runtime (the region lock). A program that opens the file without locking is neither stopped nor
  detected. `HostCapability.Sharing` (tests/_shared) MEASURES the share-mode semantics of the host.
- **On macOS** (and every Unix that is not Linux on x86-64/arm64) the file lock is the LOCK FILE PER HOLDER of
  `SidecarColumnLockHost` (the bullet "The lock-file primitive" above), so every Wise Owl COBOL run unit
  is arbitrated by Table 19 there too; an outside program meets the share mode only, as on Linux. The classic
  `fcntl` locks macOS offers are process-owned and cannot be used for the reason above.


**The rule generalizes, and that is why it is written here rather than in the sequential connector.** Each
organization spells it in its own terms and each must read the shared medium at the release, never a base
captured at OPEN:

- sequential — the medium is the file, and the position is its current end (GR19);
- relative — the medium is the shared `RelativeStore`, and the number is one more than its highest record number
  (`RelativeStore.Edge`) at the write. GR29 a) says
  so twice: *"one greater than the highest relative record number existing in the physical file"*, and *"If the
  physical file is shared and the open mode is extend, the record numbers are not necessarily consecutive.
  Otherwise, they are consecutive"* — one expression yields consecutive numbers when nothing else is releasing
  and the ascending-with-gaps sequence GR31 describes when something is. The highest number is a seek to the tree's
  last key, so there is no high-water mark to go stale;
- indexed — the medium is the shared `IndexedStore`, whose release mint is the file's own (`PagedFile.ReleaseMint`). Its GR38
  high key is per-connector on purpose: the rule says *"when it was opened through that file connector"*.

**And the READ side of the same sentence: what a READ delivers is read from the shared medium AT THE READ.**
§2023:14.9.35.4 GR4 gives REWRITE the identical words GR12 gives WRITE — *"The successful execution of the REWRITE
statement releases a logical record to the operating environment"* — and §2023:14.9.30.4 GR21 c)/d) say what the
other connector then owes: the record selected is *"the first existing record **in the physical file** whose
relative key number is greater than the file position indicator if NEXT is specified or implied"*, and that
record *"is made available in the record area associated with file-name-1"*. The physical file, not a snapshot
of what it said when a buffer was filled. The keyed organizations satisfy this by construction — their medium is
the run unit's ONE store for the file (`StoreTable`, 2.2.1.7), so a sibling's change is visible instantly — and the sequential connector,
whose medium is the file system, needed the rule stating in two places at once:

- `PhysicalFileTable.State.ReleaseGeneration` counts the releases that have REACHED the physical file (both
  verbs; `SequentialConnector.NoteRelease` is the one place it moves, and it advances the releasing connector's
  own watermark in the same breath, because a sequential REWRITE targets a record at or before its own file
  position indicator and cannot invalidate its own read-ahead). `NextFrame` — the ONE physical framing walk —
  compares it before every frame and re-anchors the reader at the logical offset, discarding the read-ahead.
  A sibling OPEN OUTPUT's truncation moves it too (`OpenCore`'s OUTPUT arm calls `NoteRelease`): from COBOL-2002
  Table 19 refuses an OUTPUT beside an open connector, but at COBOL-85 the sharing facility is not in effect and the
  truncation is admitted, so an open reader's next READ re-anchors and meets the empty file (the at end condition).
- and the OS handle carries NO buffer of its own when the posture admits another writer, because
  `StreamReader.DiscardBufferedData` reaches only the reader's own characters: with the generation in place and
  a 4096-byte `FileStream` underneath, a sibling's REWRITE would STILL be invisible, since `FileStream.Seek` reuses
  its read buffer whenever the target offset lands inside it. One managed buffer between the connector and the
  medium is the most that leaves GR21 c) true.


⛔ **A probe of this rule must have SIBLINGS open at once, and only `SHARING WITH ALL OTHER` admits a rewriting or
appending sibling** (a connector with no SHARING specification is `READ ONLY` for `OPEN INPUT` and
`NO OTHER` otherwise, and Table 19 admits neither beside a writer). The matrix therefore runs its sibling shapes
over the `ALL OTHER` clause only, and the clause-less spellings over the shapes with no sibling (the lone I-O
connector rewriting its own records). A reader that took record 1 and goes on serving its snapshot after a sibling REWROTE record 3 would report '00' and let a concurrent
read/update pass compute from data the same run unit had already replaced; the invalidation rule covers a sibling's write, not only
the connector's own seek (`SeekToRecord`).

**And ACROSS RUN UNITS: the FILE is the truth, and every run unit's store follows its log (2.2.1.7).** §2023:9.1.15 GR3 admits concurrent writers in other run units — *"The sharing with all other
mode allows concurrent access to a physical file through other file connectors specifying input, I-O, or extend
mode"*, and *"Multiple paths of access may exist … or runtime elements in different run units"* — and §2023:9.1.16 binds
them to each other's record locks: *"While locked by a given file connector, a record is not accessible to another
file connector in the same or a different run unit, except by the execution of a READ statement with the IGNORING LOCK
phrase"*, answered by §2023:9.1.13.8 GR1's `51`. A run unit's `StoreTable` store is that run unit's alone, so the file has
to carry what the run units tell each other. Three pieces do it, and each lives in one place:

- **The LOG in the file (2.2.1.4).** Every statement that changes the file is one record of the log, and a coherent statement's entry (`PagedFile.Enter`) asks whether there is a record behind the last one it
  knows. None: nothing moved. Some: it applies them, as an OPEN does, so the statement reads only the pages it touches, O(log n) (`StoreCoherenceTests`). It is the cross-run-unit twin of
  `PhysicalFileTable.State.ReleaseGeneration` above, which can live in memory only because a sequential sibling is in the same run unit.
- **The coherent STATEMENT (`KeyedConnector.BeginStatement` → `StoreStatement`).** A connector whose sharing mode admits
  ANY other run unit's connector — every mode but `SHARING WITH NO OTHER` (`HostFile.AdmitsAnotherRunUnit`) —
  runs every record statement inside the store's cross-run-unit MUTEX (`HostRegionLocks.StoreMutexByte`; exclusive
  for a change, shared for a READ or START): it enters (taking the mutex, waiting for another run unit's
  statement to finish, and applying its record), the statement runs its record-lock check, its operation and its lock
  actions, and its change is ONE record that is in the log before the verb answers
  (`KeyedStore.Change`). `FileRegistry` wraps every keyed record entry point in one, so to every other run unit a
  statement is one step — which is what §2023:12.4.5.9.4 GR8's *"The setting of a record lock is part of the operation of an
  I-O statement"* needs, and why a check-then-act race between two run units cannot exist. The OPEN's recovery and the two ends of a checkpoint run under the same
  mutex. A `NO OTHER` connector cannot meet another run unit's connector (Table 19 refuses every other opener in every
  run unit), so it runs the same statement path without the mutex. Every page is read
  and written POSITIONALLY through a connector's own handle (`Store.HandlePageMedium`), never through
  the `FileStream`'s buffer, which would hand back a page another run unit has replaced; a write of a record that the
  medium refuses is the statement's own §2023:9.1.13.6 GR1 `30`.
  No whole-file read or write exists in `Runtime/IO`.
- **Published RECORD LOCKS (`RecordLockTable.Acquire` / `HolderOf`, `HostRegionLocks.RecordLockByte`).** Every
  lock the run unit grants through a connector that has `RecordLocks` (the keyed organizations) is also held
  as a region lock on that endpoint, on one byte of the record region (far beyond any record: the digits the record identity ends with, six at
  most, are the place in a block that a SHA-256 of the rest chooses, so consecutive records have consecutive bytes, which Linux keeps as ONE entry
  of the list it walks at every request; an identity with no such digits is hashed whole), and every release gives it back. `HolderOf` answers the conflict question once:
  this run unit's table for its own connectors, the host for every other run unit — and says WHICH, because only a
  holder outside the run unit can release while a statement waits (`RetryAttempt.HolderOutsideRunUnit`). A `RETRY` against such a holder waits OUTSIDE the mutex (`FileConnector.WaitOutsideStatement`),
  since the holder can only release by executing a statement of its own, and re-enters before its next attempt;
  `RETRY FOREVER` against it is therefore not DOC-A.1-109's deadlock. Two distinct records share a byte with
  probability 2^-59 (2^-39 when both end with the same digits), and the only consequence would be an over-cautious `51` across run units, never a missed one.
  **The host holds a bounded number of them (`BoundedRecordLocks`).** A transaction holds the lock of every record it reads (§2023:9.1.16), and Linux walks
  the locks of the file, the lock-file host a directory, at every request, so n scattered records would cost n² steps. `HostRegionLocks.Open` puts this endpoint in
  front of a host whose `HoldCost` says that it walks (not Windows, which keeps the ranges in trees): the host holds at most 256 entries for the records of one
  endpoint, and the locks beyond them are 8-byte entries (the record's byte, or its negative at the release) in the endpoint's LOCK LOG, `locks-<id>.log` in the
  lock directory. The log is in force while its holder `locks-<id>.live` is, so the locks of a killed run unit end with it, and it is announced by
  `LockLogByte` (2^62 + 0x105), so a file on which nobody has a log costs one more host question. An asker reads on in each log from where it stopped. Taking a lock is
  publish, then test, in the host and in the logs alike. The directory is derived from the path the host gives for the open handle, so a symbolic link reaches the
  same one; a file with a second name (a hard link) keeps every lock with the host; an announced log that cannot be found or read refuses the record.
  **A READ that sets a lock takes it BEFORE its retrieval** (`GovernedStatement.GrantReadLockBeforeRetrieval`):
  the grant is a test-and-set the host arbitrates, so it is the READ's last conflict test, and a refusal is the record
  operation conflict of §2023:14.9.30.4 GR9 — the RETRY phrase applies and GR10a's unchanged file position indicator holds,
  because nothing has moved. No other question comes before it, so the host is asked once (`GovernedStatement.GrantAnswers`). Only a connector
  that may set no more locks asks `HolderOf` first: a record another connector has locked is `51` for it too, and a free one `54`. A retrieval that then makes no record available
  gives the grant back (`ReleaseUnusedReadLockGrant`). A sequential READ asks for no lock, and whether none is set, before it knows that the record is there to stay
  (2.2.2.10). Only GR22's ADVANCING ON LOCK skip-scan grants after its retrieval,
  by its own model, and a refusal there is a locked record it skips.

**The host primitive is the `RegionLocks` endpoint (`IO/Host/`), and the byte map in `HostRegionLocks` is its one
table.** A connector holds one endpoint per handle, made by the host of the process (`IRegionLockHost`,
`HostRegionLocks.HostOfThisProcess`, chosen once): `HandleRegionLocks` — Windows `LockFileEx`/`UnlockFileEx` (per
handle, mandatory for the covered bytes, all of which lie at 2^62 or beyond) and Linux open-file-description locks
through `OfdRegionLocks` (classic `fcntl` locks are per process) — or `SidecarRegionLocks` (a lock file per held byte,
the bullet "The region locks on the same primitive" above) on every other host. Linux refuses an
exclusive lock through a descriptor not open for writing, so an `OPEN INPUT` connector holds the mutex SHARED (a
reader never changes the store) and, on Linux only, publishes a record lock shared and then TESTS it, giving it back
if another handle holds the byte — publish then test, as `RunUnitFileLock` does. A Windows reader publishes its record
lock EXCLUSIVELY (`RegionLocks.ExclusiveNeedsWritableHandle`): `LockFileEx` takes an exclusive lock through a
read-only handle, and its locks are per handle, so a test through the handle that holds the byte shared meets its own
hold and answers held with nobody else holding it; a lock file has no such limit and holds exclusively whatever the
connector's access. ⛔ **AN ENDPOINT GIVES EVERY BYTE BACK EXPLICITLY, NEVER BY THE CLOSE OF ITS HANDLE.**
Every host keeps the endpoint's own map of the bytes it holds (holds do not stack: a byte held at least as strongly already
is held at once, and one release gives it back), and the endpoint's disposal unlocks each of them through the handle while
the handle is still open; every owner of an endpoint (the keyed connector's CLOSE and abandoned OPEN, the sequential
connector's, a kept handle's give-back, `KeptFile.GiveBack`) disposes it BEFORE it closes the handle. The close is no release a
successor can rely on: a Linux open-file-description lock lives until every descriptor on the description is closed, and a
`fork` in another thread (a `CALL "SYSTEM"`, any child process the host program starts) holds a copy of every descriptor
until its `exec`; Windows documents that the time it takes to unlock a closed handle's locks *"depends upon available system
resources"*. A transaction's liveness byte left to the close would be read as a LIVE owner by the next writable OPEN, whose
dead-owner step would leave the abandoned transaction standing (reproduced
deterministically by a second handle on the same open file, `tests/_shared/DescriptionCopy.cs`). The Windows column holder
(`HandleColumnLockHost`) and the OFD column host unlock their byte before they close their handle for the same
reason. The model is `scripts/models/kept_liveness_model.py` (a hand-run model): the give-back under every
fork and exec interleaving, the probe's transient answers, a live owner never rolled back, and a watchdog of mutations (the
disposal that unlocks nothing, the close before the disposal, an interrupted or transiently refused probe read as unavailable,
an unknowable owner read as dead) each RED on the row it names. The region map: `RegionBase` = 2^62; the five
Table 19 column bytes at +0..+4 (`RunUnitFileLock`); the store mutex at +0x100; the APPEND BYTE at +0x109, held on a
sequential file while somebody adds at its end; the LOG LOCK at +0x10A and its line from +0x111 on, bytes of the file `turn` beside the data file, and the byte of a log's users at +0x10B (2.2.2.10); the turn to make a CHECKPOINT of a keyed store at +0x10A too, but of the store itself (`CheckpointByte`, 2.2.1.7); the LOCK-PRESENCE byte at +0x101,
held shared by every handle that holds at least one published record lock, and to the end of the statement in which it gives back its last
(`RecordLockTable.EndStatement`: under single record locking each READ changes one lock for another, and the byte stays), so it says that a record MAY be locked. A statement asks that one byte
(`RecordLockTable.AnotherRunUnitHoldsLocks`) before it pays for a record identity, a SHA-256 and a record byte; the
record region at 2^62 + 2^60 for 2^60 bytes. On macOS the same bytes are lock files (`SidecarRegionLocks`; the five Table 19 column bytes likewise, `SidecarColumnLockHost`): a byte offset cannot be
locked there without a native call whose ABI differs on Apple's arm64, but a held file can be named for the byte, the
mode and the holder. A host that cannot hold the lock at all (a directory the process may not write, a network file
system without `flock`) answers `Unavailable` and the run unit keeps only its own record locks and store
(docs/CONFORMANCE.md DOC-A.1-75). Between two run units sharing no table and no handle, on the host of the machine
AND on the lock-file host (`RegionHostKind`): `51` on `READ WITH LOCK` and
`REWRITE`, `IGNORING LOCK`, a sibling's `WRITE` visible at the next statement, every run unit's update surviving
every CLOSE, and a `RETRY` (n TIMES and FOREVER) that waits outside the mutex.

**The record-lock CEILING is the last check of a WRITE or REWRITE.** §2023:12.4.5.9.4 GR7's `54` / `53`
judge the lock a statement requests, and that lock is the statement's effect on success (§2023:14.9.51.4 GR11, §2023:14.9.35.4
GR12), so the registry does not ask the ceiling before calling the organization. It hands the connector a
`FileConnector.CommitGate` for the statement (`GovernedStatement.LockCeilingRefusal`, only when the statement requests a NEW
lock) and every organization's WRITE and REWRITE asks it once (`RefusedAtCommit()`), after its own rules and before it
first changes the file or its store: the sequential record, line and print arms, `RelativeConnector.Write`/`Replace`,
`IndexedConnector.Write`/`Rewrite`. A new organization or arm inherits the order by calling it at its commit point.

**The record is held from there through the change.** A REWRITE or DELETE of a record another connector has locked is
unsuccessful (`51`, the RETRY phrase applying, the file unchanged: §2023:14.9.35.4 GR11, §2023:14.9.10.4 GR6), and a test made before the
change is stale by the time of the change unless the record is held. §2023:12.4.5.9.4 GR8 makes the setting of a record lock part of the
statement's operation, so a WRITE or REWRITE WITH LOCK that answers success holds the lock. Both are one rule: after the ceiling the
organization takes a hold on the record it is about to change (`FileConnector.RecordHold`, an `IRecordHold`), and `GovernedStatement.RecordHold`
says what the hold is. For a statement that sets a new lock it is that lock, kept when the statement succeeds and given back when it
does not. For any other REWRITE or DELETE whose file another run unit can have open it is the record's byte alone
(`RecordLockTable.HoldForChange`), given back when the change is made: no lock, no ceiling, no presence byte. A keyed statement whose handle may write needs no hold where it found the
record unlocked: nobody else can lock it before the statement ends or waits, and a wait forgets what was found (`FileConnector.FoundUnlocked`, `ForgetFound`). A WRITE that sets no lock takes
none, because no connector can have locked a record that does not exist. A keyed statement is inside the store mutex, which a RETRY wait lets go
of: a statement that waited evaluates its conditions again and the hold is its last test. A sequential WRITE that shares its file takes the hold
with the end of the file held (`SequentialConnector.HoldTheRecord`, the append byte of 2.2.2.10), so the ordinal of the record it adds is known
before the record is in the file, and no other writer takes the place meanwhile. The interleavings are `WriteWithLockCompetitionTests`
and `CommitRollbackRuntimeTests.A_record_locked_while_the_statement_waits_for_a_holding_is_not_changed`.

**The SEQUENTIAL organization publishes its record locks the same way.** Its `RecordLocks` endpoint is made for
the handle beneath its reader or writer (`FileConnector.FileLock`, read through `HostFile.FileOf`), writable exactly
when the host granted that handle write access, and three facts make the published lock guard the
right record across run units. (1) A writer that registered a record-locking posture opens its handle READ-WRITE
(`SequentialConnector.HostAccess`): the presence byte is a SHARED hold, which Linux refuses through a write-only
descriptor, and a lock with no presence byte is invisible to every other run unit's hot-path test. The read half is
a PREFERENCE for OUTPUT and a NEED for EXTEND: OUTPUT creates the file and has no record to read,
so a host that refuses the read (a write-only file) still grants the write, `OpenWriter` falls back to the mode's
write-only handle, and that connector numbers its records by the in-run-unit mint (its `FileLock` cannot read) and
publishes no presence; EXTEND numbers the records already in the file and answers `37` without the read. (2) A sharing
writer's released record is NUMBERED OFF THE MEDIUM (`ReleaseRecord` → `PhysicalOrdinalOfRelease`): the record lands
where `SharedAppendStream.ReleaseStart` says, and its ordinal is one more than the records starting before that
offset, counted incrementally by the one framing-aware count (`CountRecords`). The in-run-unit mint
(`PhysicalFileTable.State.ReleasedOrdinal`) serves only a writer that is the file's only writer, where it agrees with
the medium. (3) A reader whose file lock admits another writer RE-ANCHORS AT EVERY FRAME
(`EnsureReaderCoherent`): the release generation is one run unit's memory, so another run unit's REWRITE would
otherwise be served from the read-ahead, in the fixed, line and varying framings alike.

**Emptying a keyed store is its CREATION, done in ONE place: `StoreTable.AttachCreated` and `PagedFile.Create`.** An `OPEN OUTPUT` creates the file (§2023:14.9.27.4 GR18, *"After the creation of the file, the file contains no
records"*), and emptying a store is a change every attached connector sees instantly, so the creation attaches a NEW
empty store and refuses, loudly, to create one another connector of the run unit still holds — Table 19 has already
refused that OPEN (§2023:9.1.13.9 GR1e), so reaching it is an arbitration defect. Its one truncation is `PagedFile.Create`
(three meta pages), reached only through `KeyedStore.Create`. The absent-OPTIONAL creation arms (§2023:14.9.27.4 GR17) attach
normally: the file of no bytes the file lock created is adopted as the empty store. A store holds no records in memory,
so no connector clears one.

**The SORT/MERGE work store is an external merge sort in bounded memory.** The owner's ruling on the
keyed stores ("Reading the entire file into memory as a design requirement is a fatal flaw") applies to
the sort-merge store as well: a SORT of a multi-gigabyte file is ordinary COBOL work. `CobolSort` keeps the statement
API and the procedure phase (`SortStore`), and the records live in ONE engine, `SortWork` (`IO/SortWork.cs`), owned by
the store for the statement's life:
- **The limit** is `SortMemory` (`IO/SortMemory.cs`), read once per run unit at its first SORT or MERGE
  (`SortFileTable.Memory`; a limit that is not a size stops the run):
  `WISEOWL_COBOL_SORT_MEMORY` (bytes, with an optional `K`/`M`/`G` suffix; default 128 MiB, GnuCOBOL's `COB_SORT_MEMORY`
  default; floor 64 KiB) and `WISEOWL_COBOL_SORT_TMPDIR` (else `Path.GetTempPath()`), both registered in `RuntimeConfig`.
- **The release phase** appends to one in-memory chunk and charges each record its resident estimate (image,
  frame, extent table and the decoded key columns the chunk's sort will build). A record that would pass the limit
  first SEALS the chunk: a SORT sorts it (`SortKeyColumns` decoded once per record, an index sort whose tie is the
  release order) and writes it as a run; a MERGE appends each USING stream's part to that stream's run, after the
  §2023:14.9.24.4 GR6 order check, which `Merge` raises when checking is enabled. F runs of one level merge into one run
  of the next level (`SortMemory.FanIn`: the limit over four 64 KiB read buffers, between 2 and 16), always the last F
  and so always consecutive.
- **The sequence phase** sorts or merges from memory when nothing was written (no disk cost for a file that fits);
  otherwise it writes the last chunk and merges runs until at most F remain. The return phase is `SortMergeCursor`, a
  k-way merge whose tie goes to the earliest run — the one rule that gives both §2023:14.9.40.4 GR3 and §2023:14.9.24.4 GR4.
  `Rewind` restarts it for each GIVING file.
- **Run files** are a fifth `HostFile` role (`HostFile.CreateSortWork`, `IO/Host/HostFile.cs`): a new file in the work
  directory, delete-on-close on Windows and unlinked at creation elsewhere, one handle per run, read back through the
  same handle (`SortRunFile`). `SortWork._files` is the ONE owner of every open run file: `NewRun` registers a file
  before its first record is written, a merge closes its inputs (`SortWork.Close`) only once its output is complete,
  and the run lists and `SortMergeCursor` only refer to files, so `SortWork.Dispose` (the statement's `finally`)
  closes every one after a failure as after a normal end. A record is its character count, its extent table (with an interned layout index,
  since `RecordExtents.Layout` is an object the fixed form of a GIVING file needs), then its UTF-16 code units
  unconverted — private to the process, so no file coded character set applies. An I/O failure of a work file is an
  implementor-defined fatal stop (`CobolImplementorFatalException`) naming the directory and the host's reason.
- **Memory**: at most the limit (or one record, when a record alone exceeds it) in the release phase; F read buffers
  and F head records in the return phase. There is no record collection in the store
  but the chunk.

The static `CobolFile` is the public boundary over the internal `RunUnit.Current.Files` (§2.1).
Every statement reaches its connector by one polymorphic call. `RecordFraming` is the ONE framing helper used by all
three organizations (sequential varying framing and the keyed frame have the same 4-byte LE prefix). File **sharing/locking**
is `IO/Sharing/`, over a `PhysicalFileTable` owned by the run unit's `FileRegistry`. `CobolSort`, `ReportWriter`,
`AcceptSource` and the clock (`IClock`/`SystemClock`) are in IO.

#### 2.2.1 The keyed store engine — a record-level, crash-consistent, page-granular format for RELATIVE and INDEXED files

⛔ **In one paragraph.** A relative or indexed file is one paged file. Its records and keys are in B+ trees, a relative file's records in slots
(2.2.1.20), and the trees are changed in memory. A statement is complete when its one record is whole in the STATEMENT LOG, which is part of the file.
A CHECKPOINT writes the changed pages to free places, many statements at once, and then one meta page. An OPEN takes the newest meta and repeats the log
from there. There is one engine, one statement path and one kind of checkpoint, for a file held alone, a shared file and a transaction. The code is
`IO/Store/`, `IO/KeyedStore.cs` and the keyed connectors (2.2.1.14); `scripts/models/keyed_log_model.py` and `keyed_replace_model.py` search the protocol, and
`tests/WiseOwl.Cobol.Tests.Unit/Store/Proof/` runs the product against a model with faults at every operation (2.2.1.12).

**2.2.1.1 What the surveyed engines do (sources; copied nothing).**

| Engine | Storage shape | Duplicates | Crash model | Source |
|---|---|---|---|---|
| GnuCOBOL 3.2 RELATIVE | one fixed slot per record number: `relsize = record_max + sizeof(size)`, `off = relnum * relsize`, read/written in place with `lseek`; an empty slot is a zero length word (`relative_read` 3048-3092, `relative_write` 3199-3260, `relative_delete` 3300-3334 of `libcob/fileio.c`) | n/a | in-place, no log | the extracted tarball at `scratchpad/gnucobol-src/gnucobol-3.2/libcob/fileio.c` |
| GnuCOBOL 3.2 INDEXED | one Berkeley DB `DB_BTREE` per key (`indexed_open`, 4612-4625); the environment, when `DB_HOME` is set, is `DB_CREATE \| DB_INIT_MPOOL \| DB_INIT_CDB` (3527) — a page cache and concurrent-data-store locking, no `DB_INIT_TXN`/`DB_INIT_LOG` | `DB_DUP` on a key declared WITH DUPLICATES (4612) | Berkeley DB's: none without a transactional environment | same file |
| Berkeley DB Btree | pages of 512 B to 64 KiB, a power of two, defaulting to the filesystem block size capped at 16 KiB; items over `page_size / (minkeys × 2)` go to overflow pages; the finest lock is the page | unsorted duplicates "in the order in which they were added"; `DB_DUPSORT` orders them by a comparator | write-ahead log, checkpoints that write dirty pages so older logs can go, recovery that undoes unfinished and redoes committed transactions; `DB_TXN_WRITE_NOSYNC` keeps ACI and loses only transactions since the last OS flush on a SYSTEM failure | docs.oracle.com/database/bdb181/html/programmer_reference/{general_am_conf,bt_conf,transapp_checkpoint,transapp_recovery}.html, api_reference/C/envset_flags.html |
| IBM VSAM KSDS / RRDS | control intervals (the unit of transfer; e.g. 4 KiB) grouped in control areas; a CI holds records from the low end, a CIDF and one RDF per record from the high end, free space contiguous; an insert that does not fit splits the CI (half the records move to a free CI of the CA), a CA without a free CI splits; a KSDS is a B+ tree (sequence set over the CAs, index set above); an RRDS is a string of fixed-length slots addressed as `slot size × RRN`, an insert into an occupied slot is an error, an RRN never changes; an alternate index is itself a KSDS whose record maps one alternate key to one or more prime keys, maintained by the base only when it is in the upgrade set | non-unique alternate keys: one AIX record, several prime keys | not COBOL's: VSAM RLS takes record-level SHARE (CR) or no (NRI, "dirty read") locks | en.wikipedia.org/wiki/Virtual_Storage_Access_Method; www.ibm.com/docs/SSGMCP_5.5.0/applications/designing/dfhp3mk.html; www.ibm.com/docs/SSLTBW_2.1.0/com.ibm.zos.v2r1.idad400/d4340.htm; www.ibm.com/support/knowledgecenter/SSLTBW_2.1.0/com.ibm.zos.v2r1.idad400/mod9.htm; support.sas.com/documentation/cdl/en/vsamref/61644/HTML/default/a001273101.htm |
| Micro Focus | IDXFORMAT 1 C-ISAM, 2 Level II, 3 (default), 4 (optimized for duplicate keys), 8 (large files), 12 (a separate `.idx` side file holding the key information, otherwise as 8); `rebuild -n` reports the format, `rebuild /q` rebuilds from the `.idx` file | per format | a crashed file is "corrupt" and is REBUILT by the utility | community.rocketsoftware.com/rocket-net-express-server-express-30/how-does-rebuild-report-various-idxformat-settings-19451; the IDXFORMAT and Rebuild pages as summarized by the search engine (the hosts `10252761.microfocus.com` and `cabs.microfocus.com` do not serve them) |
| ACUCOBOL-GT Vision | block size 512 to 8192 bytes in 512-byte steps (versions 2-4 at most 1024), BLOCK CONTAINS sets it; version 3 keeps keys and data in one file capped at 2 GB; versions 4 and 5 split data and keys into segments of up to 2 GB each; version 6 uses 64-bit offsets | per version | a damaged file answers status 98 and is repaired by `vutil -rebuild` (per key, `-k n`) | community.rocketsoftware.com/rocket-acucobol-29/vision-filesystem-how-do-i-fix-a-corrupt-file-22582; the "Indexed Files - Vision" and "Other Vision Features" pages as summarized by the search engine (every microfocus.com host redirects to an opentext.com 404) |
| Informix C-ISAM | a `.dat` and an `.idx` file "always used together as a single, logical ISAM file"; B+ tree indexes with compressed keys; duplicate and unique keys; transaction management, logging and recovery; a `bcheck` index-integrity utility; 2 GB file limit before 7.25 | yes | a transaction log, replayed by recovery | public.dhe.ibm.com/software/data/informix/pubs/pdfs/cisam.pdf (the technical brief; text extracted locally) |

Three facts of the survey decide the shape below. Every production engine is PAGED (VSAM's CI, Berkeley DB's page, Vision's
block, C-ISAM's node), indexes keys in a B+ tree whose leaves carry the records or point at them, and keeps a relative file as
slots addressed by record number. Every engine that survives a crash without a rebuild utility does it with either a log
(Berkeley DB, C-ISAM) or by never overwriting a page a committed state still references; the ones that overwrite in place
without a log (GnuCOBOL's RELATIVE, Vision, Micro Focus) ship a rebuild utility instead. And duplicate alternate keys are kept
in release order by the ENGINE (`DB_DUP` insertion order; an AIX record's list), never recomputed from a record list — the
per-key ordinal vector is the same fact.

**2.2.1.2 What the host costs (measured, Windows 11 26300 on NTFS, ext4 in WSL 2).** A written page of 4,096 bytes is about 3.5 µs on Windows, a small read or write
about 3 µs there and 1 µs on Linux, a sync 2 to 15 ms. A statement that only changes memory and stores a record through a shared mapping is under 1 µs. So a statement
makes no call to the host where it can, pages are written many at a time, and only COMMIT and CLOSE wait for a sync. A record stored through a shared mapping is the
host's the moment it is stored: it is in the file after the process is killed, on both systems.

**2.2.1.3 The decisions, in one place.**

1. **One paged file, nothing beside it, one engine.** The data file is the store (owner decision: "No sidecar of any type"). A file of store format 6 is read by OPEN INPUT as it
   is and converted by the first OPEN that may write (`Store/FormatSix.cs`). Any other layout is `StoreFormat.Foreign`, and the OPEN answers '39'.
2. **The page size is 4,096 bytes**, a constant of the format (`PageHeader.PageSize`), not the input-output area of §2023:12.4.5.14.3 GR1, which is an implementor's tunable.
   Page numbers have 32 bits: 16 TiB (2.2.1.9).
3. **Records and keys.** INDEXED: a prime tree (prime key to the record's frame) and one tree for each alternate key ((value, release ordinal) to prime key). RELATIVE: slots, and a tree
   that says where the slots of a range of numbers are (2.2.1.20). The frame is `RecordFraming`'s, the one codec.
4. **A statement is one log record, and a checkpoint never writes over a page that a meta on the medium may need** (2.2.1.6). Recovery repeats the log with the code that the
   statement ran. What a crash can do is lose nothing (the process), or lose the last statements that no sync has covered (the machine).
5. **Coherence between run units is the store mutex and the log** (2.2.1.7): whoever gets the mutex applies the records the others wrote.
6. **The boundary of the file is the host's** (2.2.1.9).
7. **A transaction is in the file** (2.2.1.10): its before-images and holdings are in trees, so they outlive the run unit that dies. COMMIT is one record and one sync.

**2.2.1.4 The on-disk format (paged store format 8).** Integers are little-endian. Every page has a header of 32 bytes (`PageHeader`): its CRC-32C, its own number, its kind and its
GENERATION, the number of the checkpoint that wrote it. A POINTER is 12 bytes, page number and generation, so a stale or torn page is recognized when it is read.

| Pages | Content |
|---|---|
| 0, 1 | the two META slots, used in turn |
| 2 … | tree pages, overflow pages, free lists, the page of a second content, segments of the log, extents of slots |

- **The meta** (`MetaPage`; the offsets are its constants): the magic `CBNFSTR` with version 8 at offset 32; the organization, the record type and sizes, the keys (§2023:9.1.6); the store's random id; the
  generation; the number of pages; the release and transaction mints; the roots of the prime, alternate, TRANSACTIONS, UNDO, HOLDINGS and long-frame trees; the free and the waiting list; the list of
  dropped trees; the log's segments with the place where the log starts; for slots the place from which their images are repeated and the spare extents; the number of the content and the page of the new one (2.2.1.21).
- **Free lists** (`FreeList`) are runs of pages, first page and count, sorted.
- **The log** (`StatementLog`, `LogRecord`) lies in at most 16 segments. The first has 4 pages, each next one twice as many as the last, up to 16,384. A segment begins with 16 bytes that
  name the record that leads to it. A record has a length, a kind, a sequence number, its payload and a CRC-32C that begins with the CRC of the record before it: a record left from an earlier use of the
  place never fits. The first record that a run unit writes after its OPEN has 8 random bytes, because a job that is run again would otherwise write the same chain.

| Kind | Meaning |
|---|---|
| `S` | one statement: the two mints, then each edit of a tree or a slot |
| `N` | the log goes on in the segment named here. Where a segment ends with a `B`, no record leads on: the meta says where the log goes on (2.2.1.6, rule 3) |
| `C`, `F` | a sync of the log begins; it was answered well |
| `B` | the sync of a checkpoint begins |
| `E` | a checkpoint was made: its generation and slot |

**The size of a file.** The trees and slots, and beside them: at most three times the pages that may be changed when a statement waits (3 × 16 MiB: the pages of a checkpoint, those it replaces, those the one
before it replaced), the log, and what the file grows by at once (12 to 256 pages). The log since the last checkpoint is at most 32 MiB, and 16 in a relative file. Its segments grow from 16 KiB, each as large as all before it, to what makes a
checkpoint due, 4 to 16 MiB, so together they are at most 64 MiB; their place is used again after the next checkpoint. None of it grows with the file. Of 1,000,000 records of 120 bytes loaded in random order, the trees take 149 MiB, with leaves 62 % full as random insertion leaves them, and
the whole file about 1.5 times that.

**2.2.1.5 The code set and the character set.** The frame payload and the key bytes are the channel bytes of
`FileCharacterSet.ToChannel` + `Medium.GetBytes` (one byte per character position; a character with no byte image is refused at
the WRITE with '91', DOC-A.1-110, before any page is touched), and a READ decodes them with `FromChannel` (§2023:13.18.13.4 GR6a:
the frames come back in the native character set). The meta page, the page headers, the key lengths and the ordinals are the
§2023:9.1.7.2 information *"the implementor may add to the record on the physical storage medium"* and are never converted. A declared COLLATING SEQUENCE orders the tree through the
weighted key order; its fingerprint in the meta page is what makes a file created under one sequence refuse an OPEN under
another ('39', §2023:14.9.27.4 GR10 — *"The implementor defines which of the fixed-file attributes are validated during the
execution of the OPEN statement"*), because an index ordered under one sequence cannot be searched under
another.

**2.2.1.6 Crash consistency.** The rules, each with a mutation of the model and a fault scenario of the product that fails without it:

1. **A statement is one record of the log.** What it can be refused for is decided first, and the space it needs is taken first (a full medium is that statement's status). Then the record is
   stored, and then the trees change in memory, which cannot fail. A record that a kill cut short fails its checksum and is no statement. A write of a record that the host refuses is read back: whole means
   the statement is complete.
2. **A record reaches the log in one of two forms** with the same bytes. MAPPED: a store into a shared mapping of the segment, which is allocated on the medium first. WRITTEN: one write. The written form is used
   where the file system is not known to be local (a network drive, 9p, FUSE), and on Windows for a file that others may have open, because `FlushViewOfFile` does not write pages that another process stored. `WISEOWL_COBOL_STORE_LOG` chooses it everywhere.
3. **A checkpoint** (`Checkpoint`, `PendingCheckpoint`) gives every changed node a free page, writes the nodes and the lists, writes `B`, writes the slots whose images are due, and asks for the sync outside the store mutex.
   The statements go on. The first statement that finds the answer writes the meta into the slot that does not hold the current one, and `E`.
   In a file held alone the nodes and the lists are written behind `B` by the thread that waits for the sync (`CheckpointPages`). Until they are written a statement that needs one of them gets it from memory, and
   no array of theirs is used for another page; an edit copies a node, so their bytes do not change. A page the host refuses there puts nothing in doubt, for no sync was asked for: the next statement writes them all
   again, and answers '30' with nothing done when it is refused too. In a file others may have open the pages are written before `B` in the same hold of the mutex, because whoever meets `B` takes no free page.
   **A checkpoint needs no room of the log**, because it is what gives the log its room back. Every other record leaves the last 40 bytes of its segment, which an `N` needs; the `B` may take them, and where there is not
   even room for a `B` the last record is one already. Nothing leads on from there. The checkpoint is then made in one go under the mutex and its meta says in which segment the log goes on (`TryJump`), or a later one does when no segment
   can be had yet; who stands at such an end asks the metas. From the sync of the log to a checkpoint and back there is no way: `Sync` makes a checkpoint when the log has no room for a `C`, and a checkpoint calls only
   `SyncLog`, which calls neither. So no state of the log keeps a file from being opened once the disk has room: four checkpoints bring it on from any state (`StatementLog.CheckpointsToGoOn`). Witness: `FullLogTests`,
   `SeveralFilesProof`.
   It is due when 2,048 pages are changed (or a quarter of a smaller memory, 2.2.1.13), when the log since the last one
   has a quarter of the file's size, at least 4 MiB and at most 16 MiB, and for slots at 32,768 changed records or 8 MiB of their images.
4. **A statement waits for a checkpoint under way** only when 4,096 pages are changed, when the changed pages of all stores are more than the memory and it has 256 of them, or when the log is full at twice its cap.
   Where the file cannot grow, a statement makes up to two checkpoints to get back what was given up, and up to four when the log has all its segments in use, before it is refused (rule 9).
5. **Three sets of pages.** FREE may be written. WAIT was given up by the newest checkpoint and is still needed by the meta before it. GIVEN was given up since. A checkpoint makes WAIT free and GIVEN waiting. It is the next
   checkpoint's sync that proves this one's meta, so a page is free one checkpoint after it was given up, and so is a segment of the log. One sync for each checkpoint is enough.
   `PageSpace` holds these sets, the spare extents (2.2.1.20) and the count of the pages, and a page is in one state and no more: every way into a state first takes the page out of the one it has. A recovery
   needs that. A power failure can take the newest meta and leave the log behind it, and the log then puts pages in use of which the older meta says that they wait. A run of pages that the log puts in use
   behind the counted ones is remembered until the count has passed its end.
   A checkpoint that statements run beside makes room ahead for the pages they can change until it ends: three times the nodes changed now and 64 more, at most the 4,096 of point 4 and, in a small file, half as many as it has pages. So the
   file of a program that changes the same few records again and again has little more than its log.
6. **The file's length says what it grew to.** Growing is in no record: whoever grows the file asks for its length under the mutex, and at an OPEN the pages behind the meta's count that are no segment are free.
7. **After a refused sync the store is given up** by its run unit: every later statement answers '30' until the file is opened again, because a host may forget what it did not write and then say "done".
   Whoever finds a `C` without `F`, or a `B` without its meta, or stands at the end of a segment that had no room for a `B`, is IN DOUBT: before its own next sync it writes the meta it stands on and the log since the last `F` again, the same bytes.
8. **An OPEN** takes the readable meta of the highest generation and repeats the log up to the first record that does not fit. Two zero meta slots are a file that was never made durable, which is empty.
   No readable meta otherwise, and a page that fails its check, are '30' (§2023:9.1.13.6 GR1). OPEN and a CLOSE that changed nothing write nothing and wait for nothing; a CLOSE after changes makes a checkpoint and one sync.
   The first CLOSE or COMMIT of a file that this run unit created also syncs its directory on Linux.
9. **A full medium.** Before its record a statement has an extent for each new one of its records, its place in the log, and a free page for each page it can add to the next checkpoint (`PagedFile.MakeReady`, `BTree.Prepare`:
   every page of its path that is not changed yet, and one more on each level). When the file cannot grow for them, two checkpoints make free what the trees and the log gave up, and the spare extents with it; they are
   made only when they bring enough. Then the log goes on in free pages when it has no segment left. **A transaction can always be ended where its statements could be made:** while one is open, every statement leaves as
   much room as it takes. Its end is made in steps of at most 32 edits, each with room of its own, and of fewer where there is less room, so it changes pages that the transaction had changed and the file does not grow with the number of
   its records. An extent that it emptied stays until no transaction holds a record of it (2.2.1.20). An end that the host refuses all the same is made by the next COMMIT, ROLLBACK or OPEN that finds room. Witness: `FullMediumTransactionTests`.

**2.2.1.7 Coherence across run units.** A statement that may meet another run unit (`StoreHandle.Coherent`, `HostFile.AdmitsAnotherRunUnit`) runs under the store mutex: shared for READ and START,
exclusive for a change, a checkpoint's two ends and the settling of a dead owner. A file held alone takes no lock.

1. **Catch up.** First the header of the segment where this run unit's next record would go. When it is the one it knows, the records there are the others' statements: they are applied as at an OPEN.
   When it is another, the segment was used again meanwhile, and the metas are read as at an OPEN. In the mapped form this asks the host nothing.
2. **One checkpoint at a time.** The checkpoint byte is held from the first page to `E` (`CheckpointTurn`); a run unit that dies gives it back by dying. Whoever takes it reads both metas again, because the one
   before it may have died between its meta and its `E`. The others take the new meta at the `E`, and keep the clean pages in their cache, whose generations say whether they still hold.
3. **A failed sync of another run unit** between the two ends of a checkpoint can have lost this checkpoint's pages. It shows as a `C` without `F`: the checkpoint is dropped and made again from the metas.
4. **The COMMIT's sync is made under the mutex.** Otherwise another run unit could read what was committed and make it part of a COMMIT on another file that is durable before this one.
5. **The order of the locks.** The record lock's question comes before the store mutex, and no lock of another file is asked for under it. RETRY waits outside the mutex (`RetryLoop`).

**2.2.1.8 Where the locks live.** In the region map of `HostRegionLocks` — the five Table 19 column
bytes at 2^62, the store mutex at 2^62 + 0x100, the lock-presence byte at 2^62 + 0x101, the append byte, the log lock and the byte of a
log's users at 2^62 + 0x109 to + 0x10B (2.2.2.10), the hashed record region at 2^62 + 2^60
— held through the connector's own handle (`HandleRegionLocks`: Windows `LockFileEx`, Linux OFD locks) or the lock files
of `SidecarRegionLocks` on every other host, and the Windows locks are harmless because every one lies beyond 2^44, the format's largest file
(`PagedFile.FormatPages` pages of 4 096 bytes, which the comment on
`HostRegionLocks` cites). **A transaction's locks are not in the region.** The records a transaction changed and the unique alternate key values its
changes freed are its HOLDINGS, pages of the file (the HOLDINGS tree, 2.2.1.10), not bytes of the region: a region lock dies
with its holder's handle, and a holding must outlive it. The region's record locks are the record
identity a READ locks (under commit control too, §2023:12.4.5.9.4 GR4) and the explicit postures' locks, and `PhysicalFileTable`
tables only those. **The TRANSACTION-LIVENESS region at 2^62 + 2^61, one byte per transaction id (`OwnerLivenessByte`
= base + (id mod 2^60)), held EXCLUSIVELY through the owner's writable handle for the life of the transaction** (2.2.1.10): the
operating environment releases it with the handle when the owner dies, and the lock-file host already deletes a dead holder's
file (`SidecarLockFiles`: *"delete it when its holder is dead"*), so "is this transaction's owner alive" is one test of one
byte on every host, by the same primitive and with the same liveness the record locks have. **On Windows, the Table 19 COLUMN region at `ColumnRegionBase` = 2^62 + 2^61 + 2^60, one 2^32-byte range per column (`ColumnRangeStart`: base + wire
number × 2^32), the OWED-WRITES range at base + 5 × 2^32 (`OwedWritesRangeStart`), and a range that nothing takes at base + 6 × 2^32 (`UnusedRangeStart`),** each published as one random exclusive byte of
its range through the holder's own read handle (`HandleColumnLockHost`; the owed-writes byte only by an INPUT opener that holds a handle open
for writing, 2.2.1.10). A sequential file's transaction has no liveness byte (2.2.2.6): `OwnerLivenessByte` is the keyed engine's. `PhysicalFileTable` (the run
unit's lock table, `LockRecord`/`HolderOf`/`Unlock`, the ceilings 54 and 53), the presence-byte shortcut, the publish-then-test
discipline for a reader on Linux, `RetryAttempt.HolderOutsideRunUnit` and the wait outside the mutex (`WaitOutsideStatement`)
have their witnesses (`StoreCoherenceTests` holds the adoption cases of 2.2.1.7 and 2.2.1.12, and `ReadOnlyKeyedWriterStoreMutexTests` the rule that a
`SHARING WITH READ ONLY` or `ALL OTHER` writer makes every write of a statement inside the
mutex and gives it back when the host refuses one, on the machine's region host and on the lock-file host; the file helpers every one of these tests uses (all three organizations, and the temp host path `Tmp` and the best-effort `TryDelete`), and the store-mutex probe, are written once, in
`FileHarness`, which lives in `tests/_shared` and so reaches every test project, the Conformance witnesses included; only the store-mutex probe, which needs the runtime's internals, is that class's Unit-project half). The
§2023:9.1.15 file lock is the handle the store travels through, and every page read and write goes through
that handle positionally (`RandomAccess`), so no second handle is ever taken.

**2.2.1.9 The size limit, and the DOC-A.1-107 text.** *"The boundary of a
physical relative or indexed file is the host file system's maximum file size, capped by the format at 2^32 pages of 4 096
bytes (16 TiB). A WRITE or REWRITE whose record would take the store past that boundary is unsuccessful with I-O status '24'
(§2023:14.9.51.4 GR33b relative, GR42 d) indexed; the invalid key condition exists, the INVALID KEY phrase runs, no record is
released and the file is unchanged); the host's answer that the file cannot grow further (`EFBIG`, `ERROR_FILE_TOO_LARGE`, and on an
NTFS or ReFS volume `ERROR_INVALID_PARAMETER` for a page past the largest file of the volume) is the same boundary. An NTFS volume
with clusters of 4 KB has files of at most 17 592 185 978 880 bytes, 64 KB less than the format's cap. The '24' is a record WRITE's or REWRITE's alone: a DELETE, an OPEN or a CLOSE whose pages meet the boundary
answers §2023:9.1.13.6 GR1's '30', since §2023:9.1.13.5 GR4's condition is an attempt to write a record outside the boundaries and
§2023:14.9.10.4 gives DELETE none. A medium with no room for the statement's pages (`ENOSPC`, `EDQUOT`, `ERROR_DISK_FULL`, `ERROR_HANDLE_DISK_FULL`,
`ERROR_DISK_QUOTA_EXCEEDED`) makes THAT statement unsuccessful with §2023:9.1.13.6 GR1's '30' and leaves the file as the previous
statement left it; nothing is deferred to the CLOSE. A record's own size is bounded by the host, not the format (overflow pages).
The relative key's own range is separate: a key less than 1 or greater than 2 147 483 647 (the highest relative record number
permitted) answers '34' from 2014 (§2023:14.9.51.4 GR29 b, first in §2014:14.9.47.3 GR26b; below 2014 the same attempt is the write beyond the boundaries, '24': `DialectBehavior.RelativeWriteKeyOutOfRangeIsPermanentError`), and a sequential-access release whose number has more digits than the relative
key item answers '24' (GR33 c)). Same in every edition except the key range's status."* The page layer answers both halves as `StoreStatus.Boundary`, never
an escaping exception: a changing statement takes the pages it may need before its record, so one whose growth would pass 2^32 pages (`PagedFile.FormatPages`) changes nothing, and the production medium
reports the host's "the file cannot grow further" as `MediumSizeLimitException` (`HostFaultClassifier.IsFileSizeLimit`). The page layer does not know which statement it serves, so the connector answers by the statement:
`KeyedConnector.RecordWriteFailed` for a WRITE or REWRITE, '24' with the invalid key condition, and `KeyedConnector.Failed` for every other, '30'. §2023:14.9.10.4 GR3 and GR4 give a DELETE the invalid key condition only when the file does not contain the
record. What a checkpoint needs was taken by the statements before it, so a CLOSE meets no boundary of its own.
`RelativeConnector.HighestRelativeRecordNumber` is not the format's limit: the
table of extents would hold numbers of 63 bits, but the number is the §2023:12.4.5.13 key item's domain, a determination apart from the
format. The meta page's kind and key descriptors are the file's §2023:9.1.6 fixed
file attributes (*"A physical file has several attributes that apply to the file at the time it is created and cannot be changed
throughout the lifetime of the file"*), read by `FixedAttributeConflict` from the committed meta through `HostFile.OpenAuxiliary`; where that says something else than the program, the log is asked too, inside the store mutex (`KeyedConnector.Asks`),
and `SequentialConnector` asks the same reader whether the file is a keyed store: an OPEN I-O or EXTEND of one through a
sequential description is the conflict '39', an OPEN INPUT is not validated.

**2.2.1.10 APPLY COMMIT, COMMIT and ROLLBACK.** With no active APPLY COMMIT clause in the run unit, COMMIT and ROLLBACK have the effect of a CONTINUE statement (§2023:14.9.7.4 GR1, §2023:14.9.36.4 GR1).

- **The scope.** §2023:14.9.7.1: the COMMIT statement *"makes permanent all changes to all files subject to active APPLY COMMIT clauses in the run unit"*. The rollback of §2023:14.9.36.4 GR3 restores those files *"to the state they were in at the
  execution of the last COMMIT statement or the start of the run unit if no COMMIT statements had previously been executed"*. §2023:9.1.17's unit of work is protected *"from the activity of other run units that wish to access any of the same
  records and data"*, and Annex D.2.5 has run units with their own units of work on one file. So a transaction is the run unit's own changes through its connectors under commit control, and no other run unit's change is
  committed or restored by it. Micro Focus Fileshare has the same scope; GnuCOBOL 3.2 has no commit control.
- **Where it is.** A transaction begins with the run unit's first change of the file. Its id is the mint's next one whose liveness byte (2.2.1.8) it can take. Three trees hold it (`Store/Transactions.cs`): TRANSACTIONS, id to its state; UNDO, (id, kind,
  identity) to the record's before-image or the mark that there was none; HOLDINGS, (kind, identity) to the id. Kind R is a record, kind V a unique alternate key value that a change freed. The change, its UNDO entry and its
  holding are ONE log record: they are there together or not at all. Only the first image of a record is kept. Every key names the content it is of (2.2.1.21).
- **COMMIT** (§2023:14.9.7.4 GR3) removes the transaction's entries, in one log record or several (2.2.1.6 rule 9), all in one hold of the store mutex, and makes one sync. The first of several says that the transaction is committed, and whoever finds
  the rest undone goes on. It answers by that sync: refused before the first record, the transaction is as it was; a refused sync is '30' and the store
  is given up (2.2.1.6 point 7), and the next OPEN says which it became. Then the liveness byte and the record locks go, and the handles that a CLOSE under commit control kept (§2023:14.9.7.4 GR4).
  A COMMIT that the host refuses raises EC-I-O-PERMANENT-ERROR for the file, and §2023:14.6.13.1.3 GR8's ROLLBACK follows.
- **A COMMIT over several files is all or nothing** (owner decision, kb/Work PB3454). Each store is PREPARED: a record with the id of the COMMIT and its first participant, and a sync. Then one durable write decides, and each store gets its record (`RunUnitCommit`; 2.2.2.8).
  A prepared transaction whose owner is dead is settled by what the decision says, and never by a guess: a decision that cannot be read is '30'.
- **ROLLBACK** (§2023:14.9.36.4 GR3) puts every before-image back, with its old release ordinals, and removes its entry with it, in one log record or several, as COMMIT does. It needs no sync: a rollback that the power takes is made again from the same entries. It tests no key and no lock, because every
  identity it restores is held until it has run.
- **What is held, and until when.** Every record that the transaction changed, read or not, and every unique alternate key value that it freed, until COMMIT or ROLLBACK. Commit control implies WITH LOCK for a WRITE (§2023:14.9.51.4 GR11); §2023:14.9.10.4 GR7 releases the lock of a
  deleted record only when *"the file is not subject to an active APPLY COMMIT clause"*. The freed value is one of §2023:9.1.16's *"circumstances other than a locked logical record that result in the return of a locked record status"* (DOC-A.1-152).
  The holdings are in the file, not among the host's locks, so a death releases none before the rollback has run. The locks of READs are the host's (2.2.1.8).
- **The test.** READ, WRITE, REWRITE and DELETE look their identity up in HOLDINGS, and a WRITE or REWRITE each unique value it inserts, after the invalid key conditions, which ignore locks (§2023:14.9.51.4 GR33, GR42). Another's entry: its owner's liveness byte is asked at that
  moment. Held: '51', and RETRY applies. Free: the owner is dead, and it is settled there, before the statement goes on, whose conditions are then asked again.
- **A dead owner** is also settled at every exclusive entry and at every OPEN, a reader's too, so nobody is shown the changes of a dead transaction as they were. Several dead ones are settled one after the other.
- **The ceilings** of DOC-A.1-154 and DOC-A.1-155 are not asked of a connector under commit control (`RecordLockTable.ExemptFromMaxima`): Annex D.2.5's deferred commits make its locks as many as the records.
- **A CLOSE under commit control** keeps the connector's handle and locks until COMMIT or ROLLBACK (§2023:14.9.7.4 GR4): the transaction has still to be written, and its liveness byte is held through the handle. The run unit's next OPEN of the file takes a new handle first
  and gives the kept one back then, so the file lock is never free between them; where the share mode of the kept handle refuses the new one (Windows), the kept one is given back first and taken again if the OPEN is refused. While a transaction stands, the new handle is open for writing also when
  the OPEN is INPUT, and the connector publishes that it OWES WRITES (2.2.1.8).
  Between the two handles nobody holds the liveness byte, and another run unit that enters the file then rolls the transaction back. So a COMMIT, and its preparation over several files, first looks for the
  transaction's entry: one that is not there is refused, never taken for a COMMIT that was made.
- **Abnormal termination** (§2023:9.1.18.5) rolls back where the runtime still runs, and by the dead owner's rule where it does not.

**2.2.1.11 Performance targets, and how a test measures them without a clock.** `IoCounters` counts a store's reads and writes of pages, syncs, log records and cached reads; a test asks those, not the time (`CostProofTests`, `KeyedStorePerformanceWitnessTests`, `KeyedStoreStatementCostTests`):

- a READ, START or changing statement of a file whose pages are in memory asks the host nothing when the file is held alone; on a shared file it takes and gives back its lock, and in the written form reads the log twice;
- a load in key order writes each leaf once; twice the records cost twice as much;
- a walk with READ NEXT searches from the root once for each leaf;
- an OPEN reads a few pages and waits for nothing; a COMMIT is one sync and writes no page;
- a statement that changes a leaf that is changed already allocates no page.

**2.2.1.12 How the engine is proved.** `PagedFile` is written over an `IPageMedium`, so a test can refuse an operation, end a run unit at it, or take what a power failure takes.

- **The models** (`scripts/models/keyed_log_model.py`, `keyed_replace_model.py`) search every interleaving of a few statements, checkpoints, deaths and power failures, and each rule has a mutation that loses a statement.
- **The product against a model** (`tests/WiseOwl.Cobol.Tests.Unit/Store/Proof/`, its README has the commands): `compare` runs random statements on both, `faults` adds a fault at a random operation, and another in the recovery after it (a death, a power failure, a refused
  sync, a refused write, a full medium), `kill` ends real processes that write one file.
- **`TransactionFaultMatrixTests`** has the steps of a transaction with each fault at every operation, and `KeyedReplacementTests` and `CommitOverSeveralFilesTests` those of 2.2.1.21 and 2.2.2.8.
- **After every OPEN each page has one owner** (`PagedFile.Account`): a tree, the log, a list, an extent, free, waiting, given up or dropped. It finds most mistakes of a checkpoint at once.

**2.2.1.13 The coherence predicate, the codecs and the page cache.** The keyed connector's coherence
(`StoreHandle.Coherent`) asks `HostFile.AdmitsAnotherRunUnit` (2.2.1.7). `HostFile.AdmitsAnotherWriter` is the sequential
organization's question, "may another WRITER exist": `HostFile.OpenConnectorWriteStream` (the unbuffered shared append stream),
`EnsureReaderCoherent` (the reader's re-seek), `ReleaseRecord`'s ordinal (counted off the medium)
and the EXTEND's mint seed ask it.
`SequentialConnector.ReleaseRecord`'s per-record flush is NOT among them: it asks `AdmitsAnotherRunUnit`, because the INPUT reader §2023:9.1.15 GR2 admits beside a `SHARING WITH READ ONLY`
writer must find in the physical file every record a WRITE answered '00' for (§2023:14.9.51.4 GR12), exactly as it does beside
a RELATIVE writer; a flush per record for such a writer is the price of that, and `SHARING WITH NO OTHER` keeps its
buffered load. The rule is a
property of the ENGINE, not of the posture: a per-statement-writing engine must serialize against any other run unit, a
streaming writer only against another writer (its append position); so the predicate each connector asks follows the engine
it drives. The key descriptor codec is `MetaPage`'s, the one format that records a key, and so is `StoreFormat`. The frame codec
(`EncodeFrameHead`, `ReadFrame`, `ReadStreamFrame`, `CountFrames`, `StreamFramingParses`, `IFrameMedium`, `StoredFrame`,
`FrameHead`, the extent-table codec) is `RecordFraming`'s, shared with the sequential connector and `CobolSort`. The input-output areas of
§2023:12.4.5.14.3 GR1 (*"If the RESERVE clause is specified, the number of input-output areas allocated is equal to the value of
integer-1"*) are the page cache's floor: the cache for a physical file holds at least the attached connectors' areas (one
page each) and at least 16 pages, a path of each tree; `IoAreaSizing.InputOutputAreaBuffer` sizes the areas in the one place it
sizes every connector's.

*The memory of a process* (`StoreMemory`). All stores of a process share one memory with one limit: the smaller of 256 MiB and an
eighth of `GCMemoryInfo.TotalAvailableMemoryBytes`, or what `WISEOWL_COBOL_STORE_CACHE` says. The limit is for every page held: those of the caches, and the changed nodes, which no page on the medium has.

- *A cache grows with need.* It takes pages as it reads them, up to 1,024 (4 MiB). Beyond that it grows only when a page is read again that left the cache recently, for only then does more memory save reads: a pass over a large file
  leaves it as small as it was. Under memory pressure (`GCMemoryInfo.HighMemoryLoadThresholdBytes`) nothing grows beyond the 1,024. At the limit 64 pages at a time come from the store whose oldest page was used longest ago, which is the least
  recently used page of all stores. Each open store keeps 16 pages and the connectors' areas, whatever the limit.
- *The pages with slots of a relative file* (2.2.1.20) are pages of the same cache. A READ at random takes the one slot from the medium. An extent that more than eight such READs came to, or as many
  as have its bytes together, is read whole with one call when the cache has room for it under the process's limit without pushing anything out (`PageIo.TryReadSlot`). It is one entry of the cache, in one array that the medium reads into: nothing is copied, each of its pages is found in it, and they
  leave together. Fewer READs do not pay: the host's first touch of new memory for an extent costs more time than the few calls it saves. While a cache may not grow, only a page that left it recently and is asked for again is kept. So a random pass over a file larger than the memory costs one short read a record and displaces nothing. A page moves to the front of the
  order of use only when an eighth of the cache has been used since it did, which saves a hit three writes to memory.
- *Changed nodes* make a checkpoint due at 2,048 (8 MiB), or at a quarter of a smaller memory. The number grows neither with the cache nor with the file: a checkpoint's length is what a statement and the OPEN after a failure wait for, and
  a share of the file (a sixteenth, and a sixth for the wait) made files of 1,000,000 records half as large again and no statement faster. A statement waits at 4,096, or at three quarters of a smaller memory, or when the changed nodes of all
  stores are more than the memory and its store has 256 (1 MiB).
- *What a checkpoint does before its sync.* Windows holds up every call that makes a file longer or maps it until the sync on its way has ended, and a random load spent most of its time so. Before the sync a checkpoint therefore takes the room
  for every node the statements can change until one of them waits for it, and makes and maps the log's next segments. Then its pages are written out on eight threads (`PageWriteOut`), for a sync hands pages that lie here
  and there to the device nearly one after the other: on Linux with `sync_file_range`, which takes 4,000 pages on ext4 from 21 to 11 ms, and on Windows through a view of the file, for a file held alone on a local NTFS or ReFS disk.
  The sync follows all the same, and it alone promises.
- *What a checkpoint works with is kept for the next one*: the list of its pages, the sets of free pages it copies, the list of what was written. Each has thousands of entries, which makes it an object of the collector's large heap,
  and a few of those bring on a full collection: 47 of them, of 30 ms each, in a load of 1,000,000 records.
- *The arrays of the pages belong to the memory.* A cache that gives a page up, a node that is split and a store that is closed leave their arrays there, and the next page of any store takes one. There are two lengths, for a page and for the pages of an extent that are read together. They are pinned for the life of the process, so the collector
  neither moves nor keeps them twice. One that is thrown away leaves a gap until the next full collection, so none is, but for those of a length nobody asks for when the memory is full and the other length is needed (`StoreMemory.TakeArray`). Only the root of a tree is held beyond an operation (`BTreeNode.Hold`), and a cursor keeps its key and no page, and finds its
  place again when a page of its path has left the cache.
- *Beside the limit* are the changed slots of a relative file between two checkpoints (at most 65,536 images), the log's segment in use and the next one, which are mapped and are the host's memory, and the ordinary objects of a statement, which the collector keeps in a
  generation the size of the processor's cache. Loading, reading, rewriting and deleting records of an indexed file of 1,000,000 in random order, a process has at most 146 to 162 MB of its own with a limit of 16 MiB, 173 to 198 with 64 MiB and
  293 to 312 with 256 MiB; with three alternate keys 200 to 205, 251 to 261 and 441 to 450. With an indexed file and a relative file of 1,000,000 records changed in turn it has at most 216 to 270 MB with 16 MiB, and 300 to 500
with 256 MiB, half of the time 134 and 237 to 325. What is beside the limit is mostly that generation, which comes and goes.

**2.2.1.14 Where the engine lives.** `src/WiseOwl.Cobol.Runtime/IO/Store/`, which uses the host adapter `IO/Host/` and no type of `IO/`: `PagedFile` (the statement, the checkpoint, OPEN and recovery), `StatementLog` with `LogRecord` and `SharedLogView` (the log in both forms), `Checkpoint` and `CheckpointTurn`,
`MetaPage` and `MetaSlots`, `PageSet` and `PageSpace` (the sets of pages, and which one a page is in), `BTree`, `BTreeNode`, `BTreeCursor`, `KeyOrders` and `OverflowChain` (the trees), `PageIo`, `PageCache` and `StoreMemory` (2.2.1.13), `SlotLayout`, `RecordSlots`, `ChangedSlots` and `SlotWrites` (2.2.1.20), `StoreContent`, `ContentPage` and
`DroppedTrees` (2.2.1.21), `Transactions` and `DecidedTransactions` (2.2.1.10), `FormatSix` (the conversion). The organizations are `RelativeConnector` and `IndexedConnector` over `KeyedStore`, and their life is written once in `KeyedConnector`. `RunUnitPageMedium` is the medium of a run unit, `PageMediumObserver` the tests' way into it.

**2.2.1.15 Who writes what.**

| What | Who, and when | Under |
|---|---|---|
| a log record | the statement | the store mutex, exclusive |
| `C`, `F` | COMMIT, Prepare, a CLOSE that leaves the checkpoint to another run unit | the same hold |
| pages, slots and lists of a checkpoint, `B` | the run unit that has the checkpoint byte | the mutex, and the byte until `E` |
| the sync of a checkpoint | a thread of that run unit | the byte alone |
| the meta and `E` | that run unit's next statement, or its CLOSE or COMMIT | the mutex and the byte |
| the file's length | the statement that needs room | the mutex |
| the conversion of a file of format 6 | the first OPEN that may write | the mutex |

A run unit that opened the file INPUT writes nothing, with one exception: it settles a dead owner (2.2.1.10).

**2.2.1.16 Every crash point.** What the next OPEN finds after the process dies, or the machine loses its power:

| Where | Process | Power |
|---|---|---|
| in the store of a record | every statement before it | a prefix of the statements, at least those before the last answered sync |
| between `B` and the meta | every statement: the older meta and the log | the same prefix; pages written are free, and no meta names them |
| in the write of the meta | the torn slot fails its checksum, the other one and its log stand | the same |
| between the meta and `E` | the new meta; the others take it with the checkpoint byte | the new meta or the older one: the same statements |
| in a COMMIT before its record | the transaction is open and its owner dead: rolled back | the same |
| after the record, before the sync is answered | committed | committed or rolled back: nobody was told that it committed |
| after Prepare | the decision says (2.2.2.8) | the decision says |
| in a ROLLBACK | rolled back, or open with a dead owner: rolled back | the same |

**2.2.1.17 Two run units over one file.**

| A | B meanwhile | Outcome |
|---|---|---|
| has a checkpoint's sync under way | writes, reads, commits, closes | nothing waits but another checkpoint; B's CLOSE syncs the log and leaves the meta to A |
| dies between `B` and the meta | makes the next checkpoint | it is in doubt and writes the meta and the log again before its sync |
| idle while the log's segments are used again | makes two checkpoints | A finds another header in its segment and reads the metas |
| meets a refused sync | committed on the same file before | B's answered COMMIT stands; A gives the store up |
| has a transaction open | changes other records, commits | B's COMMIT makes A's uncommitted changes durable too, with the images that take them back |
| dies with a transaction open | reads or writes | B settles it first |
| holds a record | WRITE, REWRITE or DELETE of it | '51', and RETRY waits outside the mutex |

**2.2.1.18 What an answer promises.** '00' for a statement: it is in the file after any death of the process, and after a power failure when a sync has covered it. '00' for CLOSE after changes, and for COMMIT: it is on the medium. '30' for a statement: it changed nothing, or, after a refused sync, every later
statement of the run unit on the file is '30' too, and the next OPEN finds a state after one of the completed statements. A record that is lost or damaged is never answered with a successful status: every page and slot that is read is checked.

**2.2.1.19 The engine has a second client: the message store, and the statement core both clients share (DESIGN-communication-facility.md §8).** The first client is `KeyedStore`, behind a file connector. The message control
system's store (`mcs.store`, DESIGN-communication-facility.md §6) is the second, with no connector, no record frames, no FD and no
transactions, and it takes the engine whole, with no second path. Five things serve both:
- **The store KIND.** The meta page's organization byte (offset 40) is the store's `StoreKind`: `R` and `I` (a file of §2023:9.1.6's
  organizations, whose `FixedFileAttributes` the meta records) and `M`, the message store, which has none. `PagedFile.Create` takes a
  `StoreKind`; `MetaPage` carries it in place of the attributes. An `M` page writes `M`, record type `F`, the minimum (42) and maximum
  (46) record sizes 0 and the key count (50) 0, so it has no key descriptors and no alternate roots; `MetaPage.Decode` reads `M` with
  any other value in those four fields as a slot that does not validate (null), as it reads an unknown organization byte. `MetaPage.Describes`
  answers `StoreFormat.Message` for a committed `M` slot (a keyed OPEN reads it as a conflict, a sequential I-O or EXTEND OPEN as a paged store), so a RELATIVE or INDEXED OPEN of it other than OUTPUT, and a sequential OPEN I-O or EXTEND, answer '39' (§2023:14.9.27.4 GR10's conflict); a sequential
  OPEN INPUT reads bytes and OPEN OUTPUT replaces the file; `PagedFile.Open(..., messageStore:)` adopts only a store of its own family and answers '30', writing nothing, for the other
  (a keyed file someone put at `mcs.store`; the MCS answers it 92 until `cobol mcs reset`).
- **The statement.** `PagedFile.Execute(StatementEdits)` takes the edits of the trees as one record of the log (2.2.1.6). A keyed store adds its transaction's entries to the edits, and the message store has none to add.
- **One medium seam.** `Store/PageMediumObserver` is the per-flow wrapper of the medium every client opens its store through
  (`Observe`, read by `KeyedStore`'s constructor and by the message store's), the one seam the fault-injecting media
  (`DyingPageMedium`, `RefusingPageMedium`) reach both clients through.
- **The mutex's answer.** `HostRegionLocks.HoldStoreMutex` returns the `RegionLockResult`: a keyed connector reads anything but `Ok`
  as "no protection" (DOC-A.1-75), and the message store reads `Unavailable` as status 92. Still the one way the mutex is taken.
- **A presence byte.** `HostRegionLocks.McsPresenceByte` (`RegionBase + 0x103`), held shared by every open message store session and
  tested exclusively by `cobol mcs reset`. `HostRegionLocks.McsStartByte` (`RegionBase + 0x104`) is the 2023 messaging facility's
  activation lock (DESIGN-message-control.md §5.4.5), held through `start/<N>.lock` of its socket directory and never on `mcs.store`.

What the message store does NOT need and does not get: `RunUnitPageMedium` (its one handle is a `HandlePageMedium`), record frames,
release ordinals, alternate trees, the TRANSACTIONS and HOLDINGS trees and the dead-owner step. Where the host refused the write of a record and nobody can say whether it is whole (`PagedFile.IsStatementInDoubt`),
the message store is opened again inside the same hold of the mutex, and what it holds says it. Witnesses: `unit:StoreKindTests` (the `M` layout and its refusals, `Describes`, `Open`'s family check) and the keyed stores' tests.

**2.2.1.20 Relative records in slots.** (`Store/SlotLayout.cs`, `ChangedSlots.cs`, `RecordSlots.cs`; the store's side in `PagedFile`.)
A random statement of a relative file costs what it costs in a flat file, and does not grow with the file: a READ is one read of the
slot, a change is one record of the log.

- **The slot.** Its size is fixed at the creation from the maximum record size (`SlotLayout.For`): a head of 28 bytes, the frame's
  length word and the longest record, rounded up to a multiple of 8, and 64 KiB at most. The head has the record number (8), the
  extent's birth (8), the length of what is stored (4), what the slot holds (1), how it is stored (1), two zeros, and a CRC-32C (4) over
  all of it that begins from the store's id: a torn slot, another record's and another store's are '30', never a record.
- **The birth of an extent** is the number of the log record that made it. The extent's entry has it, and every slot repeats it, for 8
  bytes a record (an 80-byte record's slot has 112 bytes). An extent can lie where another one lay, whose slots are whole and have right
  numbers and checks; the birth tells them apart. So a READ answers '30' for such a slot, should the table of extents ever be wrong, and a
  repair that builds the table again from the slots can leave out what an older extent left behind. A statement does not know the number
  of its record while it is built: the store puts it into the entry when it applies the record (`RecordSlots.TakeExtentEdit`), and a recovery
  does the same. An extent that the conversion made has birth 0.
- **The extent.** The slots of neighbouring numbers, 64 KiB or fewer, on whole pages anywhere in the file. The prime tree has an entry
  for each extent with a record in it, or with one that a transaction took out of it and may have to put back where no neighbouring pages are left (`RecordSlots.Finish`): its first page, its birth and one bit a slot. **Only the bit says that there is a record**: a new extent can
  have whole slots of old records in it. A gap of any length is one step in the tree.
- **A frame longer than its slot's room** is the value of the record's number in a tree of its own (`TreeId.LongFrames`), and its slot
  says `Elsewhere`. So no WRITE is refused for the table of a record's variable components: nothing says at the OPEN how many there can
  be, for the file's attributes have the record's size alone, and another program, or a WRITE FILE, can have more of them.
- **Slots in memory.** A page with slots that a READ has brought in answers the next READ without the host. It stays true without a stamp, because only a checkpoint writes slots: this store's own one puts
  into the pages what it wrote (`PageIo.Settle`), and a store that meets the checkpoint of another run unit in the log begins anew from that and forgets them (`PageIo.ForgetSlots`). A changed record is found in the table of
  changed slots before any page is asked. The second READ NEXT in a row reads the whole extent at once.
- **When a slot is written.** A statement puts the slot's bytes, the bit and the long frame into ONE record of the log, and changes the
  table of changed slots and the trees in memory. A slot is written by a checkpoint, before its one sync, and only from a record that the
  meta the checkpoint stands on has proven. So a slot that a power failure tears always has its record in a log that is durable. A meta
  therefore has two places in the log: `SlotState.From`, from where a recovery takes the edits of slots alone, and `LogState.Start`, from
  where it takes all. An OPEN after a CLOSE reads what is between them: at most what makes one checkpoint due, 32,768 slots or 8 MiB of
  log, whatever the size of the file.
  This is also why a busy file with few records keeps a log of about three and a half times what makes a checkpoint due: the log of two intervals, because slots are written one checkpoint after their records are
  proven, the segment in use and the one made ready. Less log would mean more checkpoints, and so more syncs for the same statements.
- **An extent that is emptied** is given up like the pages of a tree when a meta can lead to it: one on the medium, or the one of a checkpoint on its way, whichever run unit makes it. Its birth says so, a
  number below the log's place where the newest checkpoint began (`PagedFile.GiveUp`). An extent made since then is in no meta and no slot of it was ever written, so it is spare at once and the next record that
  needs an extent gets it. A program that fills and empties a file again and again therefore stays in the same few extents, and a window of records that moves through the numbers has the room of the window.
- **Spare extents and the checkpoint of another run unit.** What one store has as spare can be free for another, whose checkpoint may write pages there. So a store that meets the record of such a
  checkpoint counts its own spare ones as free, and takes none of them until it stands on the new meta.
- **Version 6** (`FormatSixRecords`). The first OPEN that may write walks the old tree in order and writes each extent once, whole, on
  pages the old state does not need; the new meta is written when all of it is durable. That OPEN can be one of a run unit that has the file open to read already, through the same connector or another one
  (`PagedFile.BecomeWriter`): the store it has goes on in the new form, as the stores of other run units do at their next statement. An OPEN INPUT reads the old tree as it is, for
  relative files as for indexed ones, so a file on a medium that cannot be written stays readable.

**2.2.1.21 New content inside the store.** (`KeyedConnector.Replace.cs`, `KeyedStore.ReplaceContent`, `Store/StoreContent.cs`, `Store/ContentPage.cs`.) An OPEN OUTPUT under commit
control gives a file that stands a new content, and the old one has to come back with a ROLLBACK (§2023:14.9.27.4 GR18, §2023:14.9.36.4 GR3). Both are in the one file.

- **Two contents.** A content is a number, the attributes, the record trees and, for a relative file, the slots. `PagedFile.Current` is the one everybody works in, `PagedFile.New` the one that a
  transaction is going to give the file. One record of the log begins it, and its number is in the transaction's entry. The COMMIT's record makes it the current one and drops the other; a
  ROLLBACK, or the step that settles a dead owner, drops the new one. What is dropped goes back to the free pages behind a checkpoint. So the COMMIT is one sync, however large either content is.
- **Who sees what.** The connectors under commit control see the new content, everybody else the current one. The run units that Table 19 admits beside an OPEN OUTPUT go on in the file as it was,
  and a record that one of them writes meanwhile goes into both contents, with its key in the tree `TreeId.Since` of the new one: it is in the file after the COMMIT and after the ROLLBACK. A REWRITE or DELETE
  of such a record is done in both as well. A number or key that either content has is taken for everybody.
- **A file that the transaction created** has no content before the new one, which is marked so (`StoreContent.IsOnlyOne`): everybody sees it. The transaction holds its records there like the ones it adds to any file, '51'
  for another connector (DOC-A.1-152), but has no entry for each of them: a record there that is not in `TreeId.Since` is the transaction's (`KeyedStore.GiverOf`). An empty file that was there before is no created one,
  and the others see that it has no record.
- **Other attributes.** A new content with other attributes than the current one refuses every other OPEN with '39' until the transaction ends, for a record of one content could not be put into the other. A program
  that does not know the collating sequences of a content passes over its edits; the content is then behind (`StoreContent.IsBehind`), and the log keeps them until somebody who knows the
  sequences has made a checkpoint. The order of record numbers needs no description, so slots are never passed over.
  A run unit that was killed can have left such edits, and nobody else may come: the transaction of an OPEN OUTPUT that finds them (`PagedFile.IsLeftBehindFor`) then does not begin a content in that store, whose log
  would grow until the OPEN OUTPUT's transaction ends, but puts another file in its place, as it does for a file that holds no store. Where the file is open elsewhere, that run unit makes the checkpoints.
- **A file that is not there** is made with an empty store first and noted as made by the transaction. Its store's part of the COMMIT or ROLLBACK is the whole of it (`StoreCreation`): the directory is synced before
  the COMMIT, and a ROLLBACK removes the file unless it is another program's now or has a record of one (`PagedFile.HasNoRecords`). The death of the run unit does the same at the next entry, unless the store
  has the transaction prepared for a COMMIT over several files and the log that decides does not say that it was refused (`DecidedTransactions.AreAwaited`): then the OPEN commits it.
- **After a DELETE FILE** in the same transaction the OPEN OUTPUT takes the removal back and replaces the content.
- **A file that holds no relative or indexed store**, or a damaged one, has no room for a new content. An OPEN OUTPUT without commit control makes the file anew (`PagedFile.Create`). Under commit
  control the transaction does what a DELETE FILE and a creation do (`KeyedConnector.PutsAnotherFileInPlace`): it notes the old file as removed, which stays where it is, held against everybody, and
  makes a new one, `new-<transaction>` in the file's lock directory (`LoggedChanges.NewFile`). `FileConnector.StoredAt` is the one place that says where the file is for a connector of the
  transaction. Nobody else sees the new file, so its store's own COMMIT decides nothing: it comes first, then the lock directory is synced, and the record of the file's log decides, for both
  files and for all others of the COMMIT. What is left is one step that can be done again, by the owner or by whoever opens the file next (`LogKeeper.BringTheNewFile`): the new file gets the path, in the place
  of the old one, and keeps its open handles. The log forgets it when both directories are synced. A file that another program put there meanwhile stays, and the new one is kept for the user with a message.
  A ROLLBACK removes the new file, a DELETE FILE too, and that of a dead transaction goes with its note (`TransactionNote.EndTheDead`), after the logs are finished.

**2.2.1.22 The DELETE FILE of a relative or indexed file, and its creation, have the sequential file's notes (`DeleteFileStatement.DeleteCovered`, `RunUnitChanges.Create`).** An OPEN OUTPUT of such a file
needs none: its new content is in the store (2.2.1.21). A DELETE FILE
(§2023:14.9.10 format 2) removes the whole physical file, and 2.2.1.10's transaction cannot undo that, because
its before-images live IN the file the verb removes, and §2023:14.9.36.4 GR3 restores the file *"to the state they were in at the
execution of the last COMMIT statement"*; and a DELETE FILE after the CLOSE must not read its own kept handle as another
holder's, where the NOTE under §2023:14.9.10.4 GR15 says *"Such files can still be deleted, however if they are, then in the event of a
rollback they will be restored to the state they were in at the last commit or, if none, the start of the run unit"* and GR15's
own conflict is a file *"locked by another file connector"*, which the connector's own kept handle is not. **The NOTE settles
what the DELETE FILE does** (refuse, roll back and delete, or delete and keep the transaction): the delete
proceeds and the transaction stands, so a ROLLBACK restores the file and a COMMIT keeps it deleted. **The shape:** the transaction's log
notes the removal (`FileChanges`, `Removed`), the file stays at its path, held by the transaction alone, and the COMMIT removes it: the store part of the same transaction ends with it. A ROLLBACK forgets the removal and rolls the
store's part back. An OPEN OUTPUT after it takes the removal back (2.2.1.21). **A CREATION** (2.2.2.2 (e): an OPEN OUTPUT of an
absent relative or indexed file, an OPEN I-O or EXTEND of an absent OPTIONAL one) is noted before the
handle creates the file (`RunUnitChanges.Create`), so its ROLLBACK removes the file (`StoreCreation`, 2.2.1.21). Every covered
connector that opened it was opened since the last COMMIT and is closed first (2.2.2.7), and every handle of the run unit on it is
given back (`StoreCreation.TakeBack`), the Table 19
column with it, which on Windows is a handle on the file that would refuse the removal (witness
`unit:SequentialCommitControlTests`' `A_file_under_all_other_a_rollback_removed_is_closed_and_an_open_output_creates_it_again`). The
file is created again by an OPEN and by nothing else: a file another run unit makes at the path meanwhile is that run unit's
(witnesses `A_file_another_run_unit_makes_after_a_rollback_removed_this_ones_is_untouched` and its keyed twin). A keyed connector
of the run unit that no APPLY COMMIT clause names and that is open on the file is no file of an active clause, so GR3 does not
close it: it leaves the file (`KeyedConnector.LeaveTheRemovedFile`: the store left, the handle given back, the Table 19 column
suspended) and stays open on no file, holding the absent OPTIONAL file's placeholder store: a READ or START answers as for an
absent OPTIONAL file ('10', '23'), a REWRITE or DELETE finds no record, and a WRITE is '30'.
**An unsuccessful OPEN** that made the file removes it and its note again (`KeyedConnector.OpenEnded`; §2023:14.9.27.4 GR25, *"the file is not affected"*), and the
kept transaction stands as the CLOSE left it. **An OPEN that creates the
file**: OUTPUT of an absent file and I-O or EXTEND of an
absent OPTIONAL one (§2023:14.9.27.4 GR17, GR18) take the handle `FileMode.CreateNew` when the one presence probe said Absent (not when
it said Unauthorized: the file may be there and OUTPUT replaces it) — `SequentialConnector.OpenCore` / `HeldWriteStream` /
`OpenReader(creates)`, `KeyedConnector.LockCreating(FileTaking)`. A file another run unit's OPEN OUTPUT made between the probe and
the handle is refused (`HostFile.IsAlreadyExists(e, path)`: the host's EEXIST on a path that names no directory; a directory at the
path, which the probe answers Absent for, is `HostFile.IsDirectoryInTheWay` and '37' on every host), and `FileConnector.Open` makes
the OPEN again from its entry step (at most two such retries, counted apart from the one share-mode retry): the unsuccessful attempt withdrew its journal, the new probe finds the
file, and the OPEN is that of an EXISTING file — OUTPUT captures and replaces it, I-O and EXTEND open it ('00', not '05'); the
attempts running out answer '30'. Witnesses `unit:SequentialCommitControlTests`' `An_open_creating_the_optional_file_meets_*`,
`A_covered_open_output_meets_*`, `An_open_whose_creation_is_met_by_a_new_file_at_every_attempt_*` and
`unit:CommitRollbackRuntimeTests`' `A_keyed_open_creating_the_file_meets_*` interleave the second run unit through the test
medium's `BeforeOperation` seam. **The opposite direction is the same decision**: an OPEN that found the
file PRESENT takes the handle `FileMode.Open` in every organization and never a creating mode (`KeyedConnector.FileTaking`:
`Existing` and `Replacing` are `Open`, `Creating` is `CreateNew`, and only an OUTPUT whose presence the host could not tell is
`OpenOrCreate`; `OpenReader(creates)`; `HeldWriteStream`, where `Append` is the EXTEND of a file found present; `HostFile.WriteStreamOf`,
whose `Append` is host mode `Open` plus a seek to the end), so a file another run unit REMOVED between the probe and the handle is
refused (`HostFaultClassifier.IsRemoved`: `FileNotFoundException` / `DirectoryNotFoundException`) instead of being created empty and adopted,
and `FileConnector.Open` makes the OPEN again (`OpenAgain.FileRemovedMeanwhile`, one bound with the made-meanwhile retry,
`MaxPathChangedRetries`): the new probe finds the file gone, and the OPEN answers what the removal, run first, would have given —
'35' for a non-optional INPUT / I-O / EXTEND, '05' for an OPTIONAL file (a creation for I-O and EXTEND), an OUTPUT's creation
journaled with no file at its start. Witness `unit:FileRemovedMeanwhileTests` (every organization, covered and uncovered, through the
host's column request, which runs between the probe and the body). **A file that was REPLACED is the third case**: the association
with the physical file, its file lock and the connector's handle are each had by the path, so the OPEN that has all three asks whether they are
of one file and the path still leads to it (`FileConnector.IsOfOneFile`, by `HostFile.IdentityOf` and `HostFile.LeadsTo`), and is made again from the
association on when not (`OpenAgain.AnotherFileMeanwhile`, the same bound, then '30'). An OUTPUT asks before it takes a record out (`RequireOneFile`):
the file that came to the path may be another run unit's. An association whose file is gone starts again at the probe, before
anything is created, so that an OPTIONAL file is '05'. A host that gives files no identity is not asked. The COMMIT of new content for a relative or
indexed file asks `HostFile.LeadsTo` before its decision, because the connector goes on at the path after it; changes in a store's own pages are committed in the
file that has them, wherever it is named (2.2.1.10). Witness `unit:FileReplacedMeanwhileTests` (the replacement before and after the lock). **The entry
step of 2.2.2.8** runs at every writable OPEN of either organization (`FileConnector.EnterPhysicalFile`, one listing) and at
every DELETE FILE, a covered one's and an uncovered one's (`DeleteFileStatement.JournalHoldsAgainstDelete`), so a dead owner's
capture is settled before 2.2.1.10's dead-owner step reads the restored store and before an uncovered DELETE FILE removes a
file a later settle would otherwise bring back. **The removal gives the Table 19 file lock back with the kept handle**
(`GiveBackForRemoval`, both organizations): where the host publishes the column through a handle on the file
(`HandleColumnLockHost`, a covered connector under `SHARING WITH READ ONLY` or `ALL OTHER`, or a keyed INPUT re-OPEN's READ ONLY
default) that handle refused the removal, and from the removal on the journal's (ALL) holding is the lock. **What the DELETE
FILE gives back it TAKES BACK unless the removal lands** (`FileConnector.GiveBackForRemoval` returns a `KeptHandleGiveBack`, whose base owns the file-lock half over the
`KeptFileLockSlot` and whose organization's subclass only the handle half): the kept handle goes for each attempt's probe of GR15's conflict and the file lock is suspended
(`RunUnitFileLock.Suspend`) just before the capture, and an attempt answered '62', GR14's '05', or a capture or removal the
medium refuses ('30', '37') retakes the handle — for a keyed file the transaction's liveness byte with it — and resumes the
file lock, under the entry mutex, so an unsuccessful DELETE FILE leaves the file and the transaction on it as the CLOSE left
them: the COMMIT promotes it and no dead-owner step reads it as a dead one's (witnesses `unit:CommitRollbackRuntimeTests`'
`A_refused_delete_file_after_a_close_leaves_the_transaction_for_the_commit`, `unit:SequentialCommitControlTests`'
`A_refused_delete_file_after_a_close_keeps_the_file_lock_until_the_commit`). Witnesses:
`conformance:cases/14.9.36-ROLLBACK/pb3492_keyed_file_replaced_or_removed` and `unit:CommitRollbackRuntimeTests`'
`A_keyed_capture_or_creation_refused_at_every_journal_operation_leaves_the_last_commit_or_the_committed_change` (every
operation of the journal's medium refused), `A_delete_file_after_a_close_is_not_refused_by_the_kept_handle_and_holds_the_file_until_the_rollback`,
`A_dead_run_units_keyed_capture_is_settled_by_the_next_entry` and `A_keyed_file_created_since_the_last_commit_is_removed_by_the_rollback`;
a death and a power loss at every journal operation are `unit:SequentialJournalTests`' sweep of the same `Capture`, `Rollback`
and `Settle`. The journal's types keep their first client's names (`FileJournal`, `FileJournals`). **The DIRECTORY SYNC** (2.2.2.5 R1 and R4, 2.2.2.6 (1) and (3), 2.2.2.7 (2)) is `HostFile.SyncDirectory`, one role of the
`IHostMedium` seam, since .NET has no API for it: on Linux and macOS it is `open(dir,
O_RDONLY)` and `fsync` (the two-argument `open` is safe to declare, since the mode argument is read only with `O_CREAT`; on
macOS `fsync` orders the directory's metadata without forcing the drive's cache, because `F_FULLFSYNC` goes through the variadic
`fcntl` that `SidecarLockFiles` avoids for Apple's arm64 ABI), and on Windows there is nothing to call: NTFS and ReFS journal every
creation and removal of a name, and the next `FlushFileBuffers` of any file on the volume carries it. The determination per host is
recorded in DOC-A.1-75.

#### 2.2.2 Plain files under APPLY COMMIT — the transaction log

A PLAIN file is a sequential file: fixed-length records, records with a length word, lines, a print stream. This section is the
transaction on such a file (`IO/Sharing/`: `RunUnitChanges`, `RunUnitCommit`, `TransactionLog`, `PlainFileCommit`,
`PendingCommits`, `PowerFailureRedo`; `IO/TransactionCoordinator.cs`; `IO/SequentialConnector.CommitControl.cs`) and the one
COMMIT over every file of a run unit, keyed files included. What happens inside a keyed file's own pages is 2.2.1.

`scripts/models/commit_model.py` executes the protocol: every order of steps, with two to four faults (a kill, a refusal, a
power failure) and the steps of other programs at any operation. The tests run the real code over the fault-injecting medium
(`FaultHostMedium`) in the same way.
`CommitProofTests` runs several run units over it, each stopped before every write, sync, cut, rename, removal and lock, and
searches the orders in which they go on, with deaths, refusals and the disk states that a power failure permits.
The medium numbers the files in the order in which it met them and gives these numbers as their identities
(`HostFile.IdentityObserver`), so a run goes the same way on every host.
`FileLifeProofTests` does the same with files that a transaction creates, replaces or deletes, with symbolic links and with
records of varying length. A test run makes a few runs of each case and repeats those in which a wrong rule was once wrong. A
change of the protocol runs both with `WISEOWL_COBOL_TEST_WHOLE_SWEEP` set to the number of runs of each case.

**The idea.** Until the COMMIT nobody else sees a change and nothing is written to the file. The COMMIT writes all changes of one
file as one section into a log beside the file and syncs the log. That sync is the decision, and the only one an ordinary COMMIT
waits for. Then it writes the changes into the file without a sync. Whoever comes next finishes what a dead run unit left, and
after a power failure he compares the file with the log place by place.

**2.2.2.1 What the standard requires, and what it leaves to the implementor.** §2023:9.1.18.2 admits every file but these:
*"Apart from sort-merge files and report writer files, any type of file on a mass storage device may be specified"*.

| The rule | What it asks |
|---|---|
| §2023:14.9.7.4 GR3 | COMMIT *"permanently applies any changes made to the files specified in all the active APPLY COMMIT clauses and releases all record locks associated with those files"* |
| §2023:9.1.18.3 | the changes *"will remain in that state even in the event of subsequent abnormal termination"* |
| §2023:14.9.36.4 GR3 | ROLLBACK restores the files *"to the state they were in at the execution of the last COMMIT statement or the start of the run unit if no COMMIT statements had previously been executed"* |
| §2023:9.1.18.5, §2023:14.6.11 GR1 | abnormal termination rolls back, normal termination commits |
| §2023:14.9.6.4 GR9, §2023:14.9.7.4 GR4, §2023:9.1.15 | a CLOSE keeps the file lock until the COMMIT or the ROLLBACK |
| §2023:14.9.10.4 GR15, its NOTE | a DELETE FILE is allowed, and a rollback undoes it |
| §2023:14.9.51.4 GR19 | records added through several connectors in extend mode all stay, in an order the implementor defines |
| §2023:14.6.13.1.3 GR8 | a fatal condition on such a file executes a ROLLBACK |

The scope is the run unit's own changes through the connectors that an APPLY COMMIT clause names. Left to the implementor and
decided here: where the changes wait, what others see of them (nothing), what they lock (a rewritten record, §2023:9.1.16),
whether a COMMIT over several files is one decision (it is: kb/Work PB3454), and who finishes the work of a dead run unit (the
next to come).

**2.2.2.2 Before the COMMIT.** `FileChanges` holds a transaction's changes of one file: the records it adds, the records it
rewrote with their bytes before and after, and whether it created, replaced or deleted the file. They are in memory; over 1 MiB
they go into a private file (`spill-`). `FileViewStream` gives the run unit its own view: the file with the changes laid over it.

| Statement | What it does to the file before the COMMIT | What others see |
|---|---|---|
| WRITE | nothing | nothing. They add records beside it and never wait; their records keep their place, and the transaction's come behind them |
| REWRITE | nothing; the record stays locked until the COMMIT or the ROLLBACK | the committed record when they ignore the lock, else '51' |
| OPEN OUTPUT of a file that exists | nothing; a note `out-` says that a replacement waits | the old content, in which they read, rewrite and add, as the OPEN's sharing allows |
| OPEN that creates the file | the empty file, then a note `made-` with its identity | an empty file |
| DELETE FILE | nothing; the transaction has the file alone | '61' |

So a ROLLBACK drops the changes and writes nothing. It removes a file that the transaction created, when the file at the path is
still that one, is empty, and nobody has it open. A run unit that dies leaves its notes and its spill file, which the next one
removes. A run unit that reads a file whose content another COMMIT replaces goes on by record number (§2023:9.1.11). Its REWRITE
of a record of the old content is '00' and writes nothing, as if it had come a moment before the COMMIT.

**2.2.2.3 What is beside the file.** The directory `D(F)` = `.wolk-` and 16 hex digits, hidden, made when it is first needed and
removed when it is empty.

| Name | What it is | How long it lives |
|---|---|---|
| `turn` | the file that the log lock is taken on | as long as the directory |
| `log-<volume>.<file>.<birth>` | the log of one physical file, for all run units that commit to it. Its name is the file's identity, so a file that another tool puts at the path has a log of its own | to the last CLOSE |
| `made-<id>`, `out-<id>` | the notes of an open transaction: it created the file, it will replace the content | to the COMMIT or the ROLLBACK; `made-` to the log's removal |
| `new-<id>` | the new content of a relative or indexed file that an OPEN OUTPUT replaces; the COMMIT puts it in the file's place | the same |
| `spill-...` | changes of an open transaction that are too long for memory | the same |
| `orphan-...` | the log of a file that is gone and that nobody can finish, kept for the user; a message names it | until the user removes it |

**2.2.2.4 What is in the log** (`TransactionLogFormat`, version 2). A row of units: kind, length, payload, CRC-32C. Each check sum
starts from the one before, so the log ends at the first unit that is not whole.

| Unit | Meaning |
|---|---|
| `G` | the first unit: magic `WOLT`, version, a random name, the file's identity, and how much of the file was on the medium when the log was begun |
| `A`, `W` | records that the transaction adds; a record it rewrote: place, record number, bytes before, bytes after |
| `Z` | closes the section of ONE COMMIT: the transaction's id, the machine's boot id, the place of the added records and their tag, a creation, replacement or removal, and the other files |
| `O` | records of others that were found behind replaced content |
| `X`, `V`, `v`, `S` | the space for the added records: was made; is given back; is given back and cut on the medium; has a new place |
| `m` | the mark behind the old content is on the medium (OPEN OUTPUT) |
| `C`, `U` | the answer of the file that decides: committed, not committed (several files) |
| `Y` | everything of this section is in the file |
| `?` | somebody's sync was refused |
| `K` | the CHECKPOINT: everything before it is on the medium and is never done again |

A section also repeats what others added since the last one. A power failure can take their records and leave ours, and a hole
before our records would damage them. With more than 1 MiB of them the COMMIT makes a checkpoint instead.

**2.2.2.5 The COMMIT of one file** (`LoggedCommitPart`, `PlainFileCommit`). Under the log lock, then the append byte:

1. Finish what the last section left without `Y` (2.2.2.6).
2. No log yet: sync the data, make the log, sync its directory. The file is shorter than the last section left it: checkpoint
   first.
3. The changes hold a REWRITE and others may write to the file (`SHARING WITH ALL OTHER`): sync the data, because the "before"
   bytes can be what another run unit wrote.
4. Measure the end of the file and what its last record lacks (a line end; zeros up to a whole fixed-length record), write the
   section and **sync the log. This is the decision.**
5. Apply. One write makes the space for the added records: a tag of up to 17 bytes at its end. The records are filled in from the
   front and the tag's place last, so what stands there says at any time whether the space is there and whether it is full. A
   rewritten record is written where its "before" bytes stand, and left where another program has changed it. Then `Y`. No sync.

*Refused before the decision:* the section is cut off again, the COMMIT is '30' and the transaction is rolled back. *Refused after
it:* the transaction is committed and the rest is OWED. The COMMIT is '30' with a message that says so, and each later statement
on the file, by any run unit, tries again. Nothing is taken back.

*A refused sync.* After it the host may count the bytes as written, and the next sync says "done" for bytes that are nowhere. So
the run unit writes them again before its next sync, and `?` tells the others to.

*The checkpoint:* sync the data, then `K`. It is made at the last CLOSE, at the end of the run unit, when the log is over 16 MiB,
and after a COMMIT that created, replaced or removed the file. On a volume of another machine, and on a host that gives no boot
id, it is made at every COMMIT, because nobody here would notice that machine's restart.

*A log of more than 16 MiB begins anew* (`LogKeeper.BeginAnew`). The answers that files of a COMMIT over several may still ask for
have to outlast it. When such a file cannot be told now, because its directory is gone or not mounted, the ids of the decided
COMMITs go to a log of their own in the same directory, `log-answers-<guid>`, which is synced first and to which nobody adds.
So no answer is given up, and the log that grows keeps its limit. Who asks reads every log of the directory; an OPEN that reaches
the file again tells it and removes that log.

*New content (OPEN OUTPUT).* The records that others added since the OPEN join the transaction's. A random mark goes behind the
old content and is synced, then `m`. The file is cut to 0 and synced, then filled as above. The mark tells a later run unit
whether the cut was made. *DELETE FILE* removes the file at the COMMIT, when the one at the path still has the log's identity, or the symbolic link by which the statement came to it (2.2.2.12).

**2.2.2.6 The entry step: the next one finishes** (`PendingCommits.Enter`, called by `FileConnector.EnterPhysicalFile`). Every
OPEN and DELETE FILE of a file that has a directory `D(F)`, and every fill of a file that others may write, looks at the log
first. A COMMIT holds the log lock from its section to its `Y`. So a section without `Y` that is found under the lock belongs to a
dead run unit, or to one whose write was refused, and nobody has to be asked whether he lives.

| The last section | What the entry step does |
|---|---|
| has `Y`, this boot | nothing |
| no `Y`, this boot | applies it again. A record that is there is left, and so is one that another program has rewritten since |
| from another boot | 2.2.2.7 |
| names a first file that decides, and has no answer | asks that file's log (2.2.2.8) |

It removes the notes of dead run units, and a created file whose transaction never committed: one that still has no record, under a lock or a handle that lets nobody open it
between the question and the removal (`CreatedFile.Remove`). When nobody uses the log it makes
the checkpoint and removes the log and the directory. It answers `None`; `Held`, when another run unit keeps the lock for more
than one minute ('61'); or `CannotBeFinished` ('30', and the message names the file), which loses nothing: the log stays. A
program that may not write to the file reads it as long as nothing has to be finished.

A WRITE in extend mode outside a transaction does the same when it finds the last record incomplete (`LastRecord`): it finishes a
dead run unit's COMMIT first. Then it ends the record with a line end or with zeros, or cuts off what is left of a record with a
length word (`EndOfTheRecords`). Whoever gives the records of a COMMIT their place cuts it too: the COMMIT itself, the one who
finds no space of a dead COMMIT and measures a new one, the redo after a power failure, and the checkpoint. So a section and the
log's base always begin where a record does.

**2.2.2.7 After a power failure** (`PowerFailureRedo`). The section's boot id is not this one's, so any write since the last
checkpoint may be missing. The log knows the place of each record since then. In pieces of 512 bytes, the unit that a medium
writes whole:

1. A place that is empty, or holds one of the values the log has for it, gets its last value. Empty is zeros or a tag's bytes.
2. Any other bytes are another program's. If records of ours follow behind them, somebody rewrote that record after the COMMIT,
   and it stays.
3. If none follow, somebody appended there while the file was short, and his record stays. Ours from that place on move behind
   the end: they go into a new section that stands for all sections before it and is synced before it is applied.
4. Checkpoint.

A failure in the middle begins the work again from the start, or from the new section.

**2.2.2.8 Several files, one decision** (`RunUnitCommit`, `CommitAnswers`). The first plain file in the order of the log
locks (2.2.2.10) decides, and its section lists the others. Each other plain file writes its section with the path of the first one; each keyed
file brings its transaction to PREPARED (2.2.1.10). All of them are synced, then the first file's section. Its sync commits every
file, and before it none. With keyed files alone the deciding log stands beside the first of them. One keyed file alone commits in
its own pages.

After a death, a file that was prepared asks: is this transaction's section in the first file's log? Found: committed. Not found,
and the directory of the first file is the one the section was written for: not committed. Cannot be reached (an unmounted
volume): '30', and everything stays until it can. So the first file's log is kept until every other file has the answer on its own
medium.

Who asks does not take the first file's log lock: he may hold a lock that its holder waits for. So he only reads. A log has two
types. `TransactionLogView` reads a log and has no member that changes one. `TransactionLog` is made with the locks that are held
(`LogLocks`), and each of its changes throws when the log's lock is not among them (`TransactionLog.Held`). What the reader may
conclude rests on this: he holds what the run unit of the COMMIT held of his own file, so that run unit has ended the COMMIT or is
dead, and its section is whole in the log or never will be.

- A torn end says nothing about that COMMIT. It may be the section that a living program writes at this moment, and only the holder
  of the lock may cut it.
- A section that is there stays. To remove it somebody must first bring the answer to the asker's file, and for that he needs the
  lock that the asker holds.
- An answer is synced before it is acted on, through a handle of its own that writes nothing (`MakeDurable`). When the host has
  refused a sync of this log before, its sections must be written again, which needs the lock. The asker takes it if it is free
  (`LogLocks.TakeIfFree`), and never waits. If it is not free: '30', and the next OPEN asks again.

The holder of the first file's log who brings the answers to the others has his log as their decider (`LogKeeper.CatchUp`) and does
not ask.

`LogKeeper.Finish` applies the one section it is given, and requires that the log has it, before the work and after it
(`TransactionLog.Has`: the check sum of its last unit still stands at its place). If the log has lost it, because a tool has cut or
removed the log, the COMMIT is unsuccessful ('30' and a message) and the transaction is not told as done. Another program can have
finished the section and emptied the log only when the run unit had to let go of the lock in between. So a run unit that lets go
before its section is in the file holds a shared byte of the log (`LogOwedByte`, +0x10C), and nobody begins the log anew meanwhile.
`CommitAnswersTests` and `LogLockHolderTests` hold all this, and `commit_model.py` has a second program that asks in the middle of a
section.

**2.2.2.9 What each COMMIT costs.** In syncs, which `SharedLogTests`, `RunUnitCommitTests` and `ReplacedContentTests` count. None
is for a kill, because what is written is in the host's cache. All are for a power failure.

| COMMIT | Syncs |
|---|---|
| one plain file, the second COMMIT and later | 1 |
| the same with a REWRITE, on a file that others may write | 2 |
| the first COMMIT on a file | 2, and 2 directories on Linux and macOS |
| the last CLOSE | 2 |
| k plain files and m keyed files | (k − 1) + m, then 1 |
| m keyed files, m > 1 | m, then 1 |
| one keyed file | the store's own (2.2.1.10) |
| after an OPEN OUTPUT of a file with records | the log, 4 more, and the checkpoint |
| after a creation | 1, the directory, and 1 for the data |

The work of a COMMIT depends on what it changes, not on what came before or what else is open:

- `LogSections` keeps the last section and what those before it add up to: the known end of the file, the last section that says
  where its records are, and the other files that may still need an answer. So no COMMIT goes through the sections since the
  checkpoint, and the run unit does not hold them. What needs each of them, the work after a power failure and the writing again
  after a refused sync, reads the log anew (`ReadWithEverySection`). `CommitOverManyFilesTests` counts the sections that are alive
  after 200 COMMITs.
- A COMMIT visits the changed files and the files closed since the last one (`RunUnitChanges`), and the connectors on which a
  statement has run since (`FileConnector.HasRunSinceTheCommit`). `TransactionCoordinator.ConnectorsOn` finds the connectors of a
  file by its path and its identity. The same tests compare what a COMMIT allocates beside 3 open files and beside 300.

A program that names no file in an APPLY COMMIT clause pays one look for the directory at each OPEN, DELETE FILE and fill of a
shared file. `HostFile.SyncDirectory` is the directory sync: `fsync` of the directory on Linux and macOS; nothing on Windows, where
NTFS and ReFS journal a name and the next flush of any file of the volume carries it (DOC-A.1-75).

**2.2.2.10 The locks.** The LOG LOCK is a byte of `turn`, which a run unit waits for at most one minute. The APPEND BYTE is a byte
of the data file past its contents: whoever adds at the end, in a transaction or not, holds it from the measure of the end to his
last byte. It is waited for at most one minute too (`HostRegionLocks.HoldTheEnd`), then the statement has '30'. Every run unit that commits to a file holds a shared byte of the log, which says that the log is in use. The order is
the log locks of all files, then the append byte of each. No path decides it, because a hard link or a mount gives a file several:
the log locks go by the identity of the file's directory and the name of `D(F)` (`LogLockPlace`), the append bytes by the identity
of the file. A COMMIT in which two parts have one identity would wait for itself, and is refused at once. The log of a file whose section asks another file's log takes that lock second. Where that is against the order it
waits a tenth of a second, and the question stays open until the next time (`LogLockTimeoutException`). Whoever takes `turn`
looks whether the name still leads to the file that he has (`HostFile.LeadsTo`), because its last user removes it. Record locks and the use of a whole file are
asked for with a bounded wait, so they are in no circle. None of the two is held while the program does something else: a run unit
waits for one COMMIT of another, never for its transaction.

One case keeps the log locks beyond the COMMIT: the medium refused the sync of the decision, and then the sync that takes it back
(`CommitProgress.Unknown`). After a power failure the decision could be there or not. With the lock free, a second file of that
COMMIT would be told "not committed", and the first could come back with it. So nobody else may act on it. The COMMIT is '30',
every later statement of the program on one of the files and every ROLLBACK asks the medium again, and the locks go when it
answers or when the program ends. Until then a COMMIT or an OPEN of the same files in another program waits its minute and is '30'
or '61'.

The log lock is given in turns. Who cannot have it at once stands in a line of 16 bytes of `turn` (`LogLineByte`, +0x111 to
+0x120): it takes the last place, and gives a place back when it has the next one, until it has the lock. It can have a place only
after the one behind it, so nobody in the line is overtaken. With N programs, up to 17, at most N - 1 COMMITs on the file go ahead
of one that stands in the line. With more, those that find the last place taken ask for it with equal pauses, and chance decides.
Who waits writes a byte into `turn`. While the file is empty the lock is asked for directly, without the line; afterwards everybody
joins it, also the one who has just given the lock back. Who read the empty file just before that byte can still come first, once.
The line costs about 10 microseconds. Who asks against the order of the locks takes no place. The places of a dead program are
free. `CommitOverManyFilesTests.Who_waits_for_a_lock_is_overtaken_by_nobody` counts.

A READ on a file that others may write holds the append byte, shared, from the first byte of the record to its last
(`FileViewStream.HoldForARecord`). So it gives the record as it was before a COMMIT or as it is after it, also WITH NO LOCK or
IGNORING LOCK, which ask for no record lock.

A record that the transaction itself added has no place in the file yet. Other run units cannot see it, but the other connectors
of this one can, so its lock is in the run unit's table only, under its number among the added ones (`FileViewStream.AddedMark`).

A record lock is asked for only for a record that is there. A READ at the end names the record that the next WRITE brings, and a
lock on it would refuse that WRITE. So the READ first looks whether the file has data there (`ReadHoldingsGate`).

**2.2.2.11 Every framing.** Nothing above depends on the organization but the form of a record (`RecordForm`): its length, its
length word or its line end, and what completes a torn one or, with a length word, cuts it off. The record number of a line sequential file is its line number. A
print file's line ends, form feeds and LINAGE margins are added bytes.

**2.2.2.12 CLOSE, a new OPEN, and a file that changes under the path.** One rule for every organization.

- A CLOSE under commit control keeps the handle and the file lock (`KeptFile`; of a sequential file `CoveredHandle`). The next OPEN
  of the connector takes them over, and the COMMIT or the ROLLBACK gives them back.
- `CoveredHandle` is one value: none, open, kept, or kept and given back for a question. A handle that is kept is there, so what the
  COMMIT closes is never the open connector's. `CommitControlWalkTests` runs random programs (every OPEN, CLOSE, DELETE FILE,
  COMMIT, ROLLBACK, READ, WRITE, REWRITE; one and two connectors, one and two files) against a small reference.
- Whether a file is open is part of what a ROLLBACK restores (§2023:14.9.36.4 GR3, §2023:9.1.15). `FileConnector.Committed` keeps
  what stood at the last COMMIT: the OPEN with its modes, its position and its WRITE anchor. The ROLLBACK closes what was opened
  since and opens what was closed since, in the order of the OPENs, an OUTPUT file as EXTEND (`OpenStatement.MakeAgain`). A reader
  keeps its position. These steps run outside the program and leave no I-O status, except that of an OPEN that could not be made
  again. An abnormal termination opens nothing. `RollbackOpenStateTests` holds it.
- **A connector has its file by one path.** Each OPEN and each DELETE FILE follows every symbolic link and every link to a directory, junctions included, of the path that the ASSIGN clause names
  (`FileConnector.Follow`, `HostLinks.Follow`), before the run unit's tables, the entry step or a name beside the file is asked. `HostPath` is the path reached, and `D(F)`, the locks, the notes and the
  place that a new file takes are all formed from it, so a program that comes by a link and one that comes by the file's own path meet in one log, and an OPEN OUTPUT leaves the link. A link that leads
  to another file than at the last OPEN is followed anew; one that leads to no file is the place where a creation makes it; links in a circle are '30'. When the entry step has carried out a COMMIT
  that removed the link, the OPEN begins again with what the name leads to then. A path without links costs one question to the host for each of its names: 35 to 45 microseconds for nine names on
  Windows, 5 to 14 on Linux, of an OPEN and CLOSE that take 230 to 700 and 60 to 400. Witness: `LinkedFileTests`, `LinkedFileCreationTests`.
- **A DELETE FILE removes the name.** When that is a symbolic link (`FileConnector.Link`), the link goes and the file it leads to stays. Under commit control the change stands in the log of the file, where
  whoever comes by any name finds it, and says which link is to be removed, by its path and its own identity (`LoggedLink`). What the transaction had changed in the file before is dropped as in any
  DELETE FILE, so the file keeps what the last COMMIT left. An OPEN of the transaction that creates the file again gives it new content, and the link stays. Until the COMMIT the
  transaction holds the file against every connector that comes by another name, its own ones too ('61', '62'), and no RETRY waits for that (`SharingPolicy.IsHeldAlone`).
- The transaction finds its changes of a file by any path that is left (`RunUnitChanges.OfFull`): the same name in the same directory, which a mount or a second drive letter gives several paths, or a
  hard link. So every connector of the run unit sees them, also of a file that the transaction has created (`RunUnitChanges.Create`). A removal is a removal of one name: under another
  hard link the file is there after the COMMIT as before, and the transaction does not take it for the removed one.
- A DELETE FILE gives both back for its attempt (`FileConnector.GiveBackForRemoval`, `KeptHandleGiveBack`) and takes them again
  unless it succeeds.
- A ROLLBACK closes the connectors of a file it removes. A connector that no APPLY COMMIT clause names is not closed: it goes on
  with no file (`KeyedConnector.LeaveTheRemovedFile`), as one on an absent OPTIONAL file, and its WRITE is '30'.
- An OPEN looks for the file, then takes its handle, and another run unit can come between the two. An OPEN that found no file
  creates it only if it still is not there; one that found a file never creates one. When the file was made, removed or replaced
  meanwhile (`OpenAgain.FileMadeMeanwhile`, `FileRemovedMeanwhile`, `AnotherFileMeanwhile`), the OPEN begins again and answers
  what it would have answered had it come later. `MaxPathChangedRetries` bounds that, then '30'. Handle, file lock and path must
  lead to one file (`FileConnector.IsOfOneFile`, by identity), and an OUTPUT asks this before it takes a record out.
  `FileRemovedMeanwhileTests` and `FileReplacedMeanwhileTests` run each case.

**2.2.2.13 The accepted limits.** Each is a case that the model finds, or has its reason here. "By another name" is a hard link, or
any second path that does not lead to the same `D(F)`. A symbolic link and a link to a directory lead to it (2.2.2.12). The manual's rule for the user is: let all programs open a shared file by
the same name.

| It needs | What can happen | Who can meet it |
|---|---|---|
| a kill between the creation in an OPEN and its note, or a power failure before the COMMIT, which the note does not wait for | an empty file stays | a program that creates a file |
| a kill in the microseconds of a COMMIT, and a program by another name | its records stand before those of the COMMIT, which the next one by the first name puts there; one empty line too many; a record that it rewrote to exactly the old value gets the transaction's value; zero or tag bytes as a record, when the one write that makes the space was cut at a block's border | hard links |
| a refused step of a ROLLBACK, the write of a store or the removal of the file | a file that the transaction created stays, empty. The ROLLBACK reports the refusal | a program that creates a file |
| a refused write or a full disk, and another fault | a record twice, after a tool cut the file in that moment | a tool |
| a power failure, and a program by another name before the first OPEN | its record is taken for ours when it is equal or differs in zeros only; a half line stays as a line of its own | hard links |
| a refusal, a kill and a power failure, one after the other | a record in the space that was being given back is missing or damaged | any program |
| a power failure | a record that was rewritten outside a transaction since the last checkpoint stands beside the committed one; rewritten back to an older value, it has the last committed value | programs that rewrite a file both in and out of transactions |
| no fault | a program that has a file open by another name while an OPEN OUTPUT replaces it reads on at the same byte | hard links |
| a kill, and a program by another name | the log directory of the first name stays until the next OPEN by that name | hard links |
| two refused syncs in one COMMIT, and a program that then does nothing with the files | other programs wait a minute for each COMMIT and OPEN of these files, which is then '30' or '61', until that program executes a statement on them or ends (2.2.2.10) | programs that share files with one whose disk refuses syncs |
| a directory of a COMMIT over several files that never comes back | `log-answers-<guid>` stays beside the other file, a few hundred bytes for each COMMIT that the lost file could still ask for | COMMITs over several files |
| a refused sync of the first file's log that only the asker met, his end, and a power failure | the host does not tell another program of the refusal (Linux), so the answer that he rests on is not on the medium | COMMITs over several files |
| a power failure | bytes that a tool wrote INTO the file since the last checkpoint are taken for a record of the log | editors and scripts beside running programs |

A host without byte locks (macOS) has no append byte. There a plain file under commit control is held against every other writer
as long as the transaction and its handles live.

#### 2.2.3 The sequential frame index — bounded memory for the backward READ and a count that stores nothing

⛔ **STATUS.** IMPLEMENTED in `IO/FrameIndex.cs`, `RecordFraming.CountFrames` and the RECORD VARYING record form's index (`VaryingRecordCodec`, `IO/RecordCodec.cs`). One walk of a RECORD VARYING file yields a
COUNT and a SPARSE index, so no consumer holds O(records) memory. The members: `FrameIndex.Observe` (the forward walk feeds
it), `Extend` (the counting walk, which is also the REVERSED count: `CountRecords(0, long.MaxValue, index)`) and `TryStartOf`
(a start, from the checkpoints and the window).

**The two consumers and the one walk.** `ReadStreamFrame` is the one decoder and `StreamMedium` the one walk (over its
snapshot of the length). (1) **The count** — `CountRecords`' VARYING arm, the OPEN EXTEND base and the
REVERSED count — is `RecordFraming.CountFrames(stream, from, to)`: the same loop, returning the number of frames that start
in [from, to) and storing none of them. (2) **The backward READ** (§2023:14.9.30.4 GR21 rule c)'s decreasing arm, and OPEN INPUT
REVERSED's standing reversal) asks `SeekToOrdinal` for the START of ordinal n, and that start comes from a `FrameIndex` — a
checkpoint list holding the start of every S-th frame (S = 4096; one `long` per 4096 records: 2 KB per million, under 2 MB
per billion) and a WINDOW of the exact starts of the checkpoint span the connector is currently reading backward through (at
most S longs, 32 KB, rebuilt by one forward walk of ≤ S frame heads from the span's checkpoint when the position leaves the
span). `SeekToRecord` is the ONE reposition; the index answers only WHERE a frame starts.

**How the index is built, and why it is never stale within an OPEN.** The forward walk the connector already makes
(`NextFrame`) knows every frame's start as it passes it, so the index grows for free during forward reads: `Observe(start,
end)` takes a frame in when it begins exactly where the walked frames end (a BYTE-OFFSET contiguity test, not the connector's
`_readOrdinal`: START FIRST/LAST walks frames without advancing the ordinal, and a re-read after a backward step is already
known), and every S-th such frame's start is appended to the checkpoint list. A backward read whose target lies beyond the
frames walked so far — OPEN REVERSED's first READ, which targets the last record of a file nothing has read — extends the
checkpoints by ONE counting walk from where the walked frames end (`FrameIndex.Extend`), the same call that measures the
REVERSED count (`CountRecords(0, long.MaxValue, index)` returns both, so OPEN REVERSED pays one pass). The layout cannot change while the connector is open — §2023:14.9.35.4 GR16 makes a record
sequential REWRITE size-preserving, and a sibling's appends (ALL OTHER) lie past every indexed frame and are walked when a
target reaches them — so one index per OPEN is right; `OpenCore` replaces it. **A host read that throws mid-walk leaves
the index consistent:** `Extend` records a frame only after the decoder has returned it whole (the walk resumes at the last
whole frame), and `BuildWindow` invalidates the window (span −1, count 0) BEFORE it overwrites any slot, so an
`IOException` (status 30) never leaves the old span claimed over the new span's starts.

**Cost, stated so a witness can measure it without a clock.** A single backward read costs at most S frame-head reads (one
window build) and then one seek; a whole-file backward pass — the COBOL-85 REVERSED read of every record — costs one window
build per span, S heads each, so O(records) head reads in total, the same order as the forward
read; memory is O(records / S + S). Rejected: a trailing length word after each payload (O(1) backward steps, but a FORMAT
change — every reader of the stream framing, the sort store's and `CobolSort`'s included, changes with it, and a file written
by the current format is misread by the new one; the framing is the interchange property of 2.2); walking from 0 at every
backward step (O(1) memory, but a backward pass of a file is then quadratic in its records); keeping the start of every frame, however lazily built (O(records) memory for the life of the OPEN).

**The witnesses.** `FrameIndexTests` (Unit): over a generated file of 2^20 frames the count allocates no per-frame storage
(the allocation delta of `CountFrames` is bounded by a constant), the index's checkpoint list holds ⌈frames / S⌉ entries and
the window at most S; every ordinal's start agrees with the file at strides 1 to 64, asked forward, backward and scattered;
a step inside a span costs no frame-head read and a step into another costs one window build (a stream that counts the
payload seeks counts the heads read); frames a sibling appended after the walk are found when a target reaches them. The goldens, which
cross the span boundary with a 4100-record RECORD VARYING file: `14.9.30-READ/pb3350_read_previous_varying_span` (GR21 c
and e, the forward walk's checkpoints) and `_unassigned/pb3350_open_reversed_varying_span_85` (the counting walk's).

#### 2.2.4 The X3.23-1985 RERUN clause's integer-1 RECORDS form

§1985:VII.2.12.4 GR2 requires the implementor to provide at least one of the clause's seven forms; the form provided is d, `RERUN ON implementor-name-1 EVERY integer-1
RECORDS OF file-name-2`, because it applies to every organization and access and needs no reel device. The determination (the device, the line written, what "processed"
counts, the failure status, the six forms not provided) is docs/CONFORMANCE.md section 3.11. The shape is RESERVE's: a property of the I-O-CONTROL paragraph told to the
connector right after registration. `IoControlBinder.RecordRerunRecords` keeps the clause on `FileModel.RerunRecords`; `FileRegistrationEmitter.AreaRegistrations`, the one
call site every registering arm makes, emits `CobolFile.RegisterRerunRecords(file, every, device, file-name)`; the connector holds a `RerunRecordsPoint`. **One count, one
writer:** `FileConnector.RecordProcessed(status)` is asked at the terminal of every READ (through `ReadSucceeded`, the one terminal of a successful read of every
organization), WRITE, WRITE ADVANCING, REWRITE and DELETE (the public entries of the sequential connector, the success returns of the relative and indexed ones). A status of
class 0 counts, the count restarts at each OPEN, and each integer-1 records `HostFile.OpenRerunDevice` (the seventh `HostFile` role and an `IHostMedium` member, so the fault
medium refuses it like any other handle) appends one line and closes. A device the host refuses is the file's I-O status '30'. Nothing is counted or opened for a file with no
clause: the cost of the feature is one null test per terminal.

### 2.3 Values — the value library (numeric + text + tables), role-grouped
```
Values/                         namespace WiseOwl.Cobol.Runtime.Values (the principal types)
  CobolVarGroup, CobolContiguousLayout, CobolDynStructure, OdoTail, RecordExtents (variable-length groups); CobolPosition, SetAmount, MoveValidity
  Numeric/  CobolNum, FixedPointStore, NumericImage, ZonedImage, NumericText, DeviceNumber, CobolDec, CobolFloat, CobolEdit, EditMask, FloatEdit, CobolRounding, CobolSizeError, NumProfile, Pow10, DecUnscaled, DecPower, CobolExact, CobolWide, CobolBig, DecArithmetic
  Text/     CobolString, CobolBool, CobolBits, CobolClass, CobolDynString, CobolCollation, NationalImage
  Tables/   CobolTable, CobolDynTable, CobolIndex, Occurrence
```
`Pow10` (`Values/Numeric/Pow10.cs`) — the ONE power-of-ten source:
```csharp
internal static class Pow10 {
    public static Int128 AsWide(int n);        // 10^0..10^38
    public static Int128 FiveAsWide(int n);    // 5^0..5^54 — 10^n's ODD COFACTOR, the exact binary64 expansion's multiplier
}
```
Both are switches over constants, and an exponent outside the table throws: a computed fallback would answer a plausible wrong power.

`DecUnscaled` (`Values/Numeric/DecUnscaled.cs`) — the ONE home of the unscaled-decimal reductions over an
`Int128` significand, beside `Pow10`: `DigitCount(UInt128)` reads the digit count off the `Pow10` table by comparison
(never a divide-by-ten loop) and `StripTrailingZeros(sig, exp, ceiling)` moves trailing zero digits into the exponent up to
a ceiling (0 normalizes the fraction places; a zero rises straight to the ceiling). `CobolDec` (its order, ln reduction,
SQRT, SIDI and quotient prescales, binary64 lift, integer tests) and `NumvalFunctions` (`NvfScan`'s capacity test) read it; a second spelling is a defect. The other arithmetic over a raw significand is there too: the
magnitude (`UAbs`), the digit drops, the division by a power of ten and its rounding, the scaled quotient, the integer
square root and the transfer of a 256-bit value into the carrier. The development of a power is `DecPower`.

⛔ **There is deliberately NO `double` view.** Its one use would be
scaling a binary64 before landing it in a fixed-point receiver, and that multiply is a
defect: past 2^53 the product is itself rounded, so the landing answers with a value the sender never held.
`CobolFloat.TryExactScaled` lands the EXACT expansion using 5^scale and a shift, which is why there is a five table
and no double one; a value landed by its shortest decimal (D-FLOAT-TO-FIXED) scales the digits. A future caller wanting 10^n as a double is either converting a
scaled value — `CobolFloat.ScaledToDouble`, whose own exact-power table stops at 10^22 for the same reason — or
reintroducing the rounded multiply.

The numeric value types are `CobolNum` (the scaled long/Int128 kernel), `CobolDec` (decimal128), `CobolFloat` (float/double) and
`CobolEdit` (PIC editing). Which carrier an expression uses is the compiler's choice (`NumericRenderer`), not the runtime's.

### 2.4 Verbs — the statement runtime
```
Verbs/                          namespace WiseOwl.Cobol.Runtime.Verbs
  CobolStringOps  (STRING / UNSTRING)
  CobolInspect    (INSPECT)
  VaryingCounters (the VARYING clause's counters)
  UnstringExamination · SetIndexTableRange
```
These implement *statements*, not elementary values, so they are apart from the `Values/Text/` value types.
(`CobolSort`/`ReportWriter` are verb-runtime too but are in `IO/` because they are file/
report-connector-bound.)

### 2.5 Control — run-unit + inter-program
```
Control/                        namespace WiseOwl.Cobol.Runtime.Control
  RunUnit · ProgramTable · ExternalTable · ModuleStack
  ManagedPointer / StorageCell / CellPointer · CobolArg / ICobolProgram / CobolArgAdapt
  CobolObject · CobolPtr · SwitchStore · CobolInvokeArg
  RuntimeAbi (the runtime version and call ABI a compiled module records and RegisterModule checks)
  Signals/  StopRun · ProgramReturn · MethodReturn · ElementReturn · ResumeSignal · HandlerExitSignal · SortTerminationSignal · NotImplemented
Repository/                     namespace WiseOwl.Cobol.Runtime.Repository
  CobolRepositoryAttribute (a module's assembly record: schema, runtime version, call ABI, registrar) · CobolUnitAttribute ·
  CobolSignatureAttributes — the attribute family of the external repository's schema (DESIGN-external-repository §6)
```
A module joins a run unit only through its `__CobolModule.EnsureRegistered()` → `ProgramTable.RegisterModule`, the one
writer of the run unit's registration set (DESIGN-external-repository §11.2). The runtime's public surface is recorded
in `PublicAPI.Shipped.txt` (`Microsoft.CodeAnalysis.PublicApiAnalyzers`): a new public member is listed in
`PublicAPI.Unshipped.txt` in the same change, and a removal or incompatible change raises the major version. A runtime type or member is internal
unless emitted code calls it (`[GeneratedCodeCallable]`), a signature of such a member names it, the compiler reads it, or it is a host's API. The I/O
plumbing under `CobolFile` and `CobolSort` is therefore internal: `FileRegistry`, the connectors, `FileStatusCode`, the character sets of
the medium, Tables 14 and 19, the sharing posture and `IO/Host`. Of `CodeSetConversion` only `ChannelUnits`, which the binder reads, is public.
The standalone executable's generated `Main` registers its own module INSIDE the run-unit boundary: it calls
`RunUnit.Current.Programs.RunModule(__CobolModule.EnsureRegistered, mainPath)`, which
runs the registration and then the main program under the §2023:14.6.12 abnormal-termination surface and the §2023:14.6.11
epilogue, so a registration the run unit refuses (another runtime major or call ABI, or an already-registered
outermost name) ends the run unit through that surface and never escapes as an unhandled .NET exception. A .NET host
enters through a program's generated host entry (`Cobol.<assembly>.<NAME>.Call`, DESIGN-external-repository §4.3, the
one host surface of §2023:4.4), which registers the program's module and activates it at the outermost boundary.
`ProgramTable.RunMain`, the boundary itself, is internal: `RunModule` runs it with the module's registration inside, and adds what belongs to the process.
**The process's own state belongs to the entry that IS the process.** `RunModule` and the
`cobol` CLI's `Main` are the only writers of the process exit code and the only callers of
`IO.StandardStreams.EnsureUtf8` (the UTF-16 repertoire on every standard stream, decided per handle: UTF-8 over a
redirected stream, the console's wide-character interface on a Windows console, and **never a console code-page
change**, so the parent shell's console keeps the code pages it had and an interactive ACCEPT keeps a character outside
the console's input code page, with the console's Ctrl+Z end-of-input kept by `IO.ConsoleInputReader`; DOC-A.1-59 and DOC-A.1-1); `RunMain`, `RunUnit.Run`, a host entry's activation and a CALL into a module write neither, so a run unit a host
embeds DISPLAYs through the host's `Console.Out` / `Console.Error` as the host configured them and leaves the host's
exit code and console as it found them. Each process-owned write is made by its
owner; `RunUnitHostExitCodeTests` and `RunUnitHostConsoleTests` (Conformance) are the host-side witnesses, and
`WindowsConsoleDeviceTests` (Conformance, on a windowless Windows pseudoconsole) witnesses the process-entry side.
**`ProgramTable`** (an instance owned by `RunUnit`) holds the name resolution, the program state model, CANCEL and the
sibling-module probe, and `ProgramAddresses` the addresses. `ExternalTable` and `ModuleStack` are the other
instances `RunUnit` owns here. The CALL-ABI types (`ManagedPointer`, `CobolArg`, `ICobolProgram`, `CobolArgAdapt`,
`StorageCell`) are one type per file under `Control/`.

### 2.6 Exceptions — EC engine (instance-owned)
```
Exceptions/                     namespace WiseOwl.Cobol.Runtime.Exceptions
  ExceptionEngine (on RunUnit) · LastExceptionStatus · ExceptionPropagation · DeclarativeActivations · PerformFrameStack · ArgumentExceptions (its parts) · ExceptionCatalog (static, immutable table)
  CobolFatalException (an EC condition carrier; the control signals are Control/Signals/'s)
```
`ExceptionEngine` holds the run unit's exception state; its `CheckingFlags` are the ambient gates. `ExceptionCatalog` is an immutable lookup
table, so it is static. The EXCEPTION functions, `Intrinsics/EcFunctions`, read `RunUnit.Current.Exceptions`.

### 2.7 Intrinsics — one type per function family
DESIGN-architecture-review §8.3 (3) names the types of `Intrinsics/` and what each holds. The function
temporary `FunctionValueField` and the argument-list ABI (`IntrinsicArguments`: the `table(ALL)` enumeration `AllArgs`, `ArgConcat`,
`With`, and the ONE §2023:15.3 AR14 empty-list raise that `RequireOccurrences` and `RequireArguments` share) live here too, in the
layer that may use the value library, so `Values/` names no type of `Intrinsics/` (`CobolTable` keeps the subscript law and the
whole-table walk `EnumerateOccurrences`/`AllImage`).
Powers of ten are `Values/Numeric/Pow10`'s and the clock is `RunUnit.Current.Clock`.

**The clock seam carries the offset (R21):** `IClock.Now()` returns **`DateTimeOffset`** — the local
wall-clock reading WITH the local time differential factor CURRENT-DATE renders at positions 17–21 (§2023:15.21.3 RV1)
and the §2023:15.3.3 offset format fields emit. EVERY now-reading goes through the seam —
the ACCEPT temporal sources, CURRENT-DATE, FORMATTED-CURRENT-DATE, SECONDS-PAST-MIDNIGHT and the §2023:15.100
windowing execution-time defaults — so one run unit observes one clock and `WISEOWL_COBOL_CLOCK` pins all of them
at once (a pin may carry an explicit offset, `2026-06-10T14:30:45.67+02:30`; without one the machine-local
offset is assumed). The only direct `DateTime[Offset].Now` reads are `SystemClock`'s unpinned fallback and
`CompilationInputs.CompileClock`'s default (WHEN-COMPILED is the compilation timestamp, §2023:15.99.3 RV2).

**THE §2023:15.3 INTEGER-ARGUMENT INTAKE IS A CONTRACT WITH THE RENDERER, AND THE BODY'S PARAMETER TYPE IS ITS ONLY
STATEMENT.** A §15 integer argument reaches a runtime body through exactly one of
two intakes, and which one is not a property of the renderer arm — it is a property of the ARGUMENT's own rule:

- **BOUNDED** — the function definition constrains the argument's VALUE (§2023:15.5.2's integer date form for
  `INTEGER-OF-DATE`/`DAY-OF-INTEGER`/…, §2023:15.23.3 AR1's "less than 1 000 000", §2023:15.36.3 AR1's "greater than or
  equal to zero" together with a codomain `Int128` cannot hold). A value the body cannot represent then really
  "results in an incorrect value for that argument or for the returned value according to the rules specified in
  the function definition" (§2023:15.3 AR14), so the argument crosses `NumericArguments.IntegerArg`, the ONE
  narrowing, which RAISES EC-ARGUMENT-FUNCTION instead of wrapping. **The body's parameter is `long`.**
- **TOTAL** — the definition constrains nothing but integer-ness, so the returned-value rule answers for every
  integer and §2023:15.3 AR14 has nothing to fire on. Putting the narrowing in front of such a body manufactures
  an exception condition the standard does not define: fatal under checking, and with checking off it
  substitutes 0 *for the argument*, so `TEST-DATE-YYYYMMDD(1.0E19)` would answer "the date is
  valid" (§2023:15.90.4 RV1d) and `FIND-STRING(… START AFTER 9999999999999999999)` a match position
  where §2023:15.37.4 RV3 requires zero. **The body's parameter is `Int128`, and the renderer's intake is the wide
  one** (`FunctionNumericArguments.IntArgWide` → `FunctionIntegerIntake.AsIntWide`, which has no raise point). The members:
  BOOLEAN-OF-INTEGER argument-1 (§2023:15.13.3 AR1), TEST-DATE-YYYYMMDD and TEST-DAY-YYYYDDD argument-1 (§2023:15.90.3 AR1
  / §2023:15.91.3 AR1), FIND-STRING argument-3 (§2023:15.37.3 AR3) and RANDOM's seed (§2023:15.75.3 AR2). A `…Dec` body pairs
  with the arm of the same name minus the suffix.
  ⛔ **A TOTAL argument whose value rides the SDIDI takes NO native carrier at all:** ANNUITY's
  argument-2 (§2023:15.9.3 AR3 "a positive integer" — a sign rule). An SDIDI integer holds 34 significant digits at any
  exponent, so it reaches past `Int128` as well as `long`; the SDIDI arm keeps the position's unbounded SDIDI
  integer (`DecArg` over `RawArg`) and `AnnuityDec(DecArithmetic, CobolDec, CobolDec)` takes it as a `CobolDec`
  (an `Int128` intake would end the run unit on `ANNUITY(0, 10 ** 40)`).
  At rate 0 the equivalent expression is `1 / argument-2` (§2023:15.9.4 RV1a), exact for every n; at a positive
  rate an enormous n leaves `(1 + rate) ** n` outside the decimal128 range, which is the EXPRESSION'S size condition
  (EC-SIZE-OVERFLOW, §2023:8.8.1.5.2 GR2), the same at n = 10^6 and n = 10^20 — never an EC-ARGUMENT-FUNCTION that
  depends on whether n fits a native integer.
  That is standard-decimal arithmetic, where the value equals the expression's (§2023:15.4.1). Native arithmetic approximates the
  expression's value, so `AnnuityExact` divides by `DecPower.AnnuityDivisor`, which forms neither a `1 + rate` that has lost the rate nor a
  power past the range: `ANNUITY(1.0E-38, 1.0E+38)` is 1.58E-38 there and a zero divisor under standard-decimal arithmetic.

⚠ **The membership is not a maintained list anywhere.** Declaring the body's carrier IS the claim, and the
renderer arm takes the intake its body's carrier names. A new total function widens its body and its renderer arm.
⛔ **A type-6 position has NO `…Real` twin: the renderer takes the operand's INTEGER first.**
A floating-point operand at a §2023:15.3 type-6 position is REFUSED under strict (COBOL1627 —
type 6 admits "an integer data item or an always-integral arithmetic expression", and a floating-point item is
neither), so it arrives only under `--permissive`, and docs/CONFORMANCE.md DOC-A.1-124 fixes what it then means:
the integer it holds, or the truncated integer with EC-ARGUMENT-FUNCTION checking off. That is a property of the
POSITION, so `FunctionNumericArguments.RawArg` — the one indexed argument entry every intake and lane predicate reads —
takes it there, before a lane is chosen, on every carrier, keeping the VALUE or saying it cannot. An SDIDI operand
STAYS on the SDIDI (`NumericArguments.IntegerArgUnboundedDec`: the integrality test, then `CobolDec.TruncateToInteger`),
because an SDIDI holds 34 significant digits at any exponent and its integer reaches far past `Int128` —
MOD(10 ** 40, 3) and MOD(A ** 3, B) of a 15-digit A are integers the SDIDI body evaluates,
and landing them on `Int128` would be EC-SIZE-OVERFLOW. A fixed-point operand's integer fits the `Int128` its unscaled
value rides. A binary64 operand is the integer of its exact expansion on the run-time-scaled exact form
(`NumericArguments.IntegerArgExact`), so 1.0E+39 and 1.0E+300 are the integers they are; an infinity or a NaN is no integer and is
refused there. ⛔ The position intake never CLAMPS: a clamp
answers for a different integer, so `MOD(1.0E39, 7)` would answer 1 where the operand's integer answers 5. Clamping is right only where the function answers the same for every integer past a bound — TEST-DATE-YYYYMMDD
/ TEST-DAY-YYYYDDD argument-1 (the r1a catch-all) and FIND-STRING argument-3 (0 once every match is ignored) — and
those arms alone take `FunctionNumericArguments.IntArgWideSaturating` (`NumericArguments.IntegerArgSaturatingReal`). An integer has no binary64-ness, so a float at a type-6 position never moves a call to the
binary64 lane: the integer-only functions (MOD, FACTORIAL, the date family, the TEST- validators, the windowing
trio) have no `…Real` body. A mixed row keeps its twin for its type-10 position (`CombinedDatetimeReal`, reached by a float
argument-2). The lane is witnessed in `FloatIntegerArgumentPermissiveTests`, the coercion lane's home.

⛔ **WHICH bodies owe a `…Real` twin is likewise derived, and FIND-STRING owes none.** The
binary64 lane renders every argument through one `double` conversion, so it is enterable only for a call whose
whole §2023:15.3 argument run is numeric (types 6 and 10): those are the functions whose `NumericProfile` declares a binary64 body
(`CarrierColumns.Binary64`), which `FunctionCarrierLaw` asks. A function with a string, boolean or
reference position renders on its own arm whatever its operands are, so `FindStringReal`, `OrdReal`,
`TestNumvalReal` and `IntegerOfBooleanReal` must not be written: a dispatch that asked only whether SOME argument is floating
would emit calls to them. That a string or boolean position rejects a float at bind time is true under strict conformance only —
`CheckArgumentClasses` warns and binds under `--permissive`, which is exactly the lane these bodies would live in.

### 2.8 Namespaces
**A type's namespace is `WiseOwl.Cobol.Runtime` plus the folder its file is in**, for every folder, as in every other assembly
(DESIGN-architecture-review §8.2 rule 1); the build refuses a file that departs from it (IDE0130). The folders are the roles of §2.2 to §2.7, so the
namespace of a type says what it is for. The files in the project's own folder are in the root namespace: the name rules every part uses (`CobolNames`)
and the marks (`GeneratedCodeCallableAttribute`, `EditionDerivedAttribute`, `CorrectlyRoundedAttribute`).

One flat public namespace was the other choice. It would spare a host the choice of a `using`, but it would put some 400 types, most of them called
only by generated code, before a host that needs `RunUnit` and the pointer types; it would hide from a reader and from the analyzers which part of the
runtime a file depends on (IDE0005 keeps the `using` list to what is used); and it would make the runtime the one assembly with another rule.
What each reader sees:
- *A C# host* writes `using WiseOwl.Cobol.Runtime.Control;` for `RunUnit`, `RunUnitEndedException` and the pointers; a generated host entry
  takes and returns .NET types, and `CobolDec` (`…Values.Numeric`) only beyond the range of `decimal`.
- *Generated C#* imports the namespaces whose types it names in nearly every program, `CsNames.CoreRuntimeNamespaces`, and writes a type of these by its
  simple name; a type of any other namespace is written in full. `CsNames.ImportedNamespaces` is the list no COBOL word may take a type name of.
- *Generated IL* has no `using`; every member is a `RuntimeRefs` reference, generated from the compiled runtime.
- *A name the product publishes is no CLR name*: the standard class's externalized name is `WiseOwl.Cobol.Runtime.BASE` (`OoStandardClasses`),
  whatever namespace its implementation has.

---

## 4. Risks

- **`AsyncLocal` per-access cost.** Small but nonzero (§2.1 has the measurement). Arithmetic on native fields does not touch
  `RunUnit`, so the cost is confined to I-O, CALL, raise sites and the decoding of a character image.
- **The `FileConnector` base and a per-organization difference.** The base holds only what is true of every organization;
  what one organization tunes by itself (sequential REWRITE's prior-READ rule against the indexed key rules) is an override.

---

## 5. Concurrency

Any number of run units run in one process, one after another or together, each in its own `RunUnit.Run` on its own thread or
task: run-unit state is on the `RunUnit` object and nowhere else (docs/DESIGN.md states what the runtime keeps per process;
`RunUnitScopeHostTests` runs run units together). One run unit executes one statement at a time: two calls at the same moment in
one run unit are not supported.

---

## 6. Decisions

1. **Concurrent in-process run units:** supported (§5).
2. **Ambient mechanism:** `AsyncLocal<RunUnit>`, with a LAZY `Current`, so a call made with no run unit begun
   has one. Threading `RunUnit`
   through the `ICobolProgram` ABI was rejected — it would put a parameter on every generated entry point.
3. **Static facades (owner-ratified):** there is none (§2.1). The `AsyncLocal` read is not repeated where it is hot: a
   statement's checking scope holds the engine in a local. Elsewhere a call reads `RunUnit.Current` in place, and the
   unchecked arithmetic, MOVE and PERFORM paths make no such call.
4. **Namespace granularity:** one namespace per folder (§2.8).
5. **`Values/` nesting:** `Values/{Numeric,Text,Tables}/`.
6. **Sequential connector split:** line- and record-sequential are one `SequentialConnector` (the shared
   position/framing state); the LINAGE logical page is its own type, `LinageControl`, which the connector owns and which
   moves the device only through the connector's travel primitives, and the record forms of the read channel are
   `RecordCodec` (`IO/RecordCodec.cs`: a line, a RECORD VARYING frame, a fixed block, one class each, chosen from the
   organization first and the RECORD VARYING clause second), which owns the walk of one physical record, the read
   position, the REWRITE anchors and the record count, holds no reader and sets no status (DESIGN-architecture-review §8.3).
