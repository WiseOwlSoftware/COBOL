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
number of records is refused with '39' and a RECORD VARYING file that ends inside a frame with '30', before the writer exists
(`SequentialConnector.EndsInsideARecord`), and a line sequential file whose last line has no delimiter gets it from the first
WRITE (`EndTheLineTheFileEndsIn`). **A torn frame is no end of file**: `RecordFraming.ReadStreamFrame` answers a record, the end
of the data at a frame boundary, or `TornRecordException`, which every reader's medium-boundary catch makes '30'
(§2023:9.1.13.4 GR1 keeps '10' for "no next or prior logical record exists"); beside a writer of another run unit the reader
first reads it again for about a second, because that writer's append may be partly visible. `OpenConnectorStore(path, mode, access, share)` is a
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
  writable mode (the adoption rule's meta pages, 2.2.1.6 R6; §2023:14.9.51.4 GR29a's release number is a fact of the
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
  after a CLOSE under commit control, whose kept lock must never be free (2.2.1.10 As built (3));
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
  handle open for WRITING (the re-OPEN of a CLOSE under commit control while its transaction stands, 2.2.1.10 As built
  (3); `FileConnector.OwesWrites`, `KeyedConnector.HandleAccess`) holds exclusively ONE byte more, of a sixth range of the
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
  the share-mode window of the kept handle (2.2.1.10 As built (3)); and the OUTPUT probe beside a kept holder is a READ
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
  until its `exec`; a name nobody can see cannot refuse a successor) and the directory with its last file. ⛔ NO NAME A PROBER READS IS DELETED IN PLACE (`SidecarLockFiles.Retire`): where share modes are mandatory a file deleted while another handle has it open stays listed, delete-pending, and every open of it is "access denied", the unobservable holder's answer, which no bound on asking again tells apart; so a lock file there is renamed to `gone-<guid>` (a wire value no tester probes) before it is deleted, and "access denied" is always an answer. ⛔ THE SAME HOLDS OF THE LOCK DIRECTORY (`SidecarLockFiles.RetireDirectory`): the last holder's CLOSE removes the empty directory, and where share modes are mandatory the directory passes through delete-pending under its own name for as long as any other handle on it is open, so a publisher's `CreateNew` inside it and a tester's listing of it are "access denied" — read as a directory this user may not write, so that a waiting region hold would answer `Unavailable` and the store mutex go untaken (measured: 11 of 3,000 two-endpoint rounds under CPU load). So there the empty directory is renamed to `.wolk-gone-<guid>` first and only that name is deleted; a directory with any entry, or one the host will not move while a holder's file is open, stays standing, and a publisher that resolved the old name finds it gone and publishes again (the residue of a kill between the rename and the delete is one empty `.wolk-gone-` directory). Where an `rmdir` is atomic the same race meets a publisher one step earlier: its `mkdir` answers `EEXIST` because a sibling had just made the directory, the sibling's CLOSE removes it before .NET's own existence check, and .NET throws the `EEXIST` — so `HostFile.CreateLockDirectory` reads `EEXIST` with no FILE at the name as that race and returns (`HostFile.IsClosingSiblingRace`), as .NET on Windows does: with nothing left at the name the publication into the missing directory publishes again, and with a directory there again (a sibling's next publication made it after the CLOSE) the directory is another holder's (14 of 24,000 waiting two-endpoint rounds under CPU load on Linux answered `Unavailable` before it; the directory-again arm covers the closing sibling's race). ⛔ A DIRECTORY IN THE MIDDLE OF ITS `rmdir` IS NOT YET GONE: the kernel marks the inode dead and the name stays resolvable until the remover finishes unlinking it, so for as long as a preempted remover is off the CPU (measured up to 17 ms, 240 consecutive refusals, 8 processes beside 24 CPU burners) the directory answers `stat` and an empty listing while every creation inside it answers `ENOENT`; eight immediate tries in `SidecarLockFiles.Publish` all fell inside that window (1 waiting hold in about 500,000 answered `Unavailable`), so a lost race that repeats is paced by TIME instead — the first retry is immediate, every later one sleeps a jittered span up to twice the longest before it, to 128 ms (`SidecarLockFiles.RetryPauseCeiling`, 12 attempts, about 0.6 s at the ceiling), spent only when the race does not end. A directory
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

**And ACROSS RUN UNITS: the FILE is the truth, and every run unit's store follows it one page at a time (2.2.1.7).** §2023:9.1.15 GR3 admits concurrent writers in other run units — *"The sharing with all other
mode allows concurrent access to a physical file through other file connectors specifying input, I-O, or extend
mode"*, and *"Multiple paths of access may exist … or runtime elements in different run units"* — and §2023:9.1.16 binds
them to each other's record locks: *"While locked by a given file connector, a record is not accessible to another
file connector in the same or a different run unit, except by the execution of a READ statement with the IGNORING LOCK
phrase"*, answered by §2023:9.1.13.8 GR1's `51`. A run unit's `StoreTable` store is that run unit's alone, so the file has
to carry what the run units tell each other. Three pieces do it, and each lives in one place:

- **The GENERATION in the work meta (page 2, 2.2.1.4).** Every statement that changes the file ends by writing page 2
  with its generation — its claim, one above the highest generation claimed on the file's history (`stamp mint`) — and a coherent statement's entry (`PagedFile.Enter`) reads that ONE page and compares its generation
  with the one the store last saw there. Equal: nothing moved. Different: the store ADOPTS page 2 (its roots and, for a
  writable store, the ledger a writer allocates from) and DROPS the run unit's page cache for the file instead of
  reloading anything, so the statement then reads only the pages it touches — O(log n), an unshared statement's count
  plus the one meta read (`StoreCoherenceTests`). It is the cross-run-unit twin of
  `PhysicalFileTable.State.ReleaseGeneration` above, which can live in memory only because a sequential sibling is in
  the same run unit.
- **The coherent STATEMENT (`KeyedConnector.BeginStatement` → `StoreStatement`).** A connector whose sharing mode admits
  ANY other run unit's connector — every mode but `SHARING WITH NO OTHER` (`HostFile.AdmitsAnotherRunUnit`) —
  runs every record statement inside the store's cross-run-unit MUTEX (`HostRegionLocks.StoreMutexByte`; exclusive
  through a writable handle, shared through an `OPEN INPUT` connector's, whose entry is a reader's and writes nothing,
  not even beside a writable sibling of its run unit): it enters (taking the mutex, waiting for another run unit's
  statement to finish, and reading page 2), the statement runs its record-lock check, its operation and its lock
  actions, and its change is ONE statement of the page layer whose pages and page 2 are written before the verb answers
  (`KeyedStore.Change`). `FileRegistry` wraps every keyed record entry point in one, so to every other run unit a
  statement is one step — which is what §2023:12.4.5.9.4 GR8's *"The setting of a record lock is part of the operation of an
  I-O statement"* needs, and why a check-then-act race between two run units cannot exist. The OPEN's adoption rule,
  the CLOSE's promotion and a reader's re-adoption when its run unit's last writable connector closes run under the same
  mutex. A `NO OTHER` connector cannot meet another run unit's connector (Table 19 refuses every other opener in every
  run unit), so it runs the same statement path without the mutex and without the page-2 read. Every page is read
  and written POSITIONALLY through a connector's own handle, one page per call (`Store.HandlePageMedium`), never through
  the `FileStream`'s buffer, which would hand back a page another run unit has replaced; a page write or a sync the
  medium refuses is the statement's own §2023:9.1.13.6 GR1 `30`, and nothing is deferred to the CLOSE.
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
  (2.2.2.15, rule 8). Only GR22's ADVANCING ON LOCK skip-scan grants after its retrieval,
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
Table 19 column bytes at +0..+4 (`RunUnitFileLock`); the store mutex at +0x100; a sequential file's ENTRY MUTEX at +0x102
(2.2.2.4, a byte of a lock file of its own: the file it guards may not exist), with the byte of a change that waits for it at +0x106 and that of an
endpoint that has the lock file open at +0x107, and that of a connector with unsent records at +0x108; the end of a sequential file, held on the file itself while a connector adds to it (`SharedAppendStream`), at +0x109; the LOCK-PRESENCE byte at +0x101,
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
of: a statement that waited evaluates its conditions again and the hold is its last test. A sequential change takes the hold in its journal step
(`SequentialConnector.EnterChange`), which keeps every other run unit's sharing writer out, so the ordinal of a record a WRITE appends is known
before the record is in the file and two writers of one record wait for each other. The interleavings are `WriteWithLockCompetitionTests`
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

⛔ **STATUS.** This section is the design of the keyed store, and the engine implements it: the page layer and its ledger, the
B+ tree, RELATIVE and INDEXED on the engine, coherence across run units at page granularity, and the runtime half of 2.2.1.10's
transactions: `Store/Transactions.cs` (the three trees' keys, the one walk that
retires a transaction, `IRestoringTrees`), the UNDO and HOLDINGS edits of every changing statement under commit control
(`KeyedStore.Change`), COMMIT as a promotion whose retirement retires the transaction with the region-3 reversal
(`PagedFile.Commit`, `Retire`), ROLLBACK and the dead-owner rollback as one statement (`KeyedStore.RollBack`), the
dead-owner step at every exclusive entry and writable OPEN, the holdings lock test (`KeyedConnector.HoldingsGate`), and
`TransactionCoordinator.RegisterCommitControl` / `Commit` / `Rollback`, with the connector-level cases in
`tests/WiseOwl.Cobol.Tests.Unit/Store/CommitRollbackRuntimeTests.cs` (among them the abnormal-ending wiring of each run-unit
boundary, `RunUnit.Run`, `ProgramTable.RunMain` and the host's `CallFromHost`, which record the ending that
`RunUnit.Terminate` reads to choose the commit or the file-only ROLLBACK); every transaction row of 2.2.1.16 and 2.2.1.17 runs
through the fault-injecting medium of 2.2.1.12 in `tests/WiseOwl.Cobol.Tests.Unit/Store/TransactionFaultMatrixTests.cs`
(the process death, the refusal and the power loss at every point of COMMIT, its reversal, ROLLBACK, the dead-owner step
and a first change, and a holder's death at every point of another run unit's statement), and witness (e) of 2.2.1.11 in
`KeyedStorePerformanceWitnessTests`. The APPLY COMMIT clause is accepted and COMMIT and ROLLBACK are emitted as the registry's
calls; the sequential journal (2.2.2) and the keyed CAPTURE of a replaced, removed or created file (2.2.2.14) are built. The
paragraphs above and the two `docs/CONFORMANCE.md` rows (DOC-A.1-107, DOC-A.1-75) describe the engine, and the performance
witnesses (a) to (d) of 2.2.1.11 hold it to its bounds. The engine meets this bar: no statement reads or writes the whole file; OPEN
reads the header; a keyed statement touches O(log n) pages; the size limit is the host's; a statement's change reaches the
file when it completes, crash-consistently; `SHARING WITH ALL OTHER` is coherent at page granularity with the record locks;
every golden passes plus the measured performance witnesses; one engine and no second path; and APPLY COMMIT / COMMIT / ROLLBACK are built on it.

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

**2.2.1.2 What the host costs (measured, Windows 11 26300, .NET 10.0.13, NTFS,
the repository's drive and the temp drive; the numbers decide the fsync policy and the page size).**

| Operation (4 KiB pages) | Per operation |
|---|---|
| positional write handed to the OS, no fsync | 7.4-8.4 µs |
| positional read, random page of a 256 MiB file (mostly OS-cached) | 11.8-15.2 µs |
| positional read, hot page | 1.4-1.8 µs |
| write + `FlushFileBuffers` (`FileStream.Flush(true)`) | 2.9-3.1 ms |
| appends with one fsync per 10 / per 100 statements | 0.28-0.32 / 0.025-0.027 ms per statement |
| a whole-store model, for comparison: a persist of 64 MiB through the areas (every changing statement under ALL OTHER) | 77-92 ms |
| a whole-store model, for comparison: a load of 64 MiB (every OPEN; every reload) | 65-68 ms |

An fsync is three hundred times a page write. A design that makes every statement durable against POWER LOSS costs 3 ms per
WRITE (a million-record load: 50 minutes); one that makes every statement durable against PROCESS DEATH costs one page write
per page the statement changed (the same load: 5.1 million page writes, about 20 s of a load of two to three minutes). The standard asks for the first only at a COMMIT —
§2023:9.1.18.3: *"The COMMIT statement is used to permanently commit any changes made to the files subject to APPLY COMMIT clauses
at that point, so that they will remain in that state even in the event of subsequent abnormal termination."* — and the engine's
bar asks for the second of every statement ("a process that dies leaves the file in the state after its last completed
statement, and never a torn one"). So the engine hands every statement's pages to the operating environment before the
statement completes, and SYNCS at the points the standard and the file's integrity need: COMMIT, CLOSE, run-unit termination,
and a bounded checkpoint (2.2.1.6). Power loss between two sync points loses at most the statements since the last one and
never tears the file, which is Berkeley DB's `DB_TXN_WRITE_NOSYNC` contract ("transactions exhibit the ACI ... properties, but
not D") made explicit in the format rather than in a flag.

**The pages of a WRITE are written by that WRITE, and no log takes their place.** A WRITE writes a new copy of the path of every tree it
changes, the ledger's path and page 2. Measured in a Release build on Windows over 20,000 records of 200 bytes under SHARING WITH NO OTHER (the time is the median of
three runs over the last 15,000):

| Load | pages per WRITE | of them the ledger's | time per WRITE | of it page writes |
|---|---|---|---|---|
| ascending, no alternate key | 5.1 | 1.2 | 23 µs | 18 µs |
| random, no alternate key | 6.9 | 2.7 | 103 µs, checkpoints included | 24 µs |
| ascending, three alternate keys | 15.5 | 4.4 | 69 µs | 54 µs |

A page write costs 3.5 µs, so the page writes are most of what a WRITE costs, and only fewer of them would make it much faster. Three designs write fewer
pages. Holding the pages of several statements in memory loses completed statements when the program is killed, which this engine never does.
Rewriting a page of the work tree in place breaks the last completed state when the program dies between that page and page 2. A redo log (one
appended record per statement, the pages written once per group, the log replayed by the next OPEN) keeps the guarantee, but it adds a replay
that must repeat every statement exactly, a new format, and a second protocol beside the one that a coherent connector needs, for at most some tens of
microseconds a statement. So the engine keeps one protocol. Its price is the volume written: 21 KB for a WRITE without alternate keys and 63 KB with three, whatever
the size of the file.

**2.2.1.3 The decisions, in one place.** (2.2.1.6, 2.2.1.7 and 2.2.1.10 carry each rule's evidence,
2.2.1.15 is the table every writer and reader of the format is checked against, and 2.2.1.16 and 2.2.1.17 are the crash
points and the two-run-unit interleavings, each with the rule that decides its outcome. Two rules make their class
automatic: a transaction's locks are PAGES OF THE FILE, so no death can release them before their rollback; and every
identifier the format mints is CLAIMED before anything carries it, so no attempt's fate can let it be issued twice. Two more of
the same shape: an answer is given only for a write the medium ACKNOWLEDGED, a write handed over and unacknowledged is reversed
under the same mutex hold before the answer, and where neither can be acknowledged the answer is unknown, never a fate the
medium can contradict; and every lock a transaction holds is an entry of ITS OWN UNDO tree, the HOLDINGS tree being the index, so
whoever retires or rolls back a transaction finds every holding by the walk it already makes. 2.2.1.18 tabulates, for every
identifier, lock and before-image, who finds it and through which index, and, for every answer a program can be given, what the
file holds after any later crash.)

1. **ONE paged file, no sidecar, one engine.** The data file IS the store (owner decision: "No sidecar of any
   type"). It is a sequence of 4 KiB pages; pages 0, 1 and 2 are the three META pages (two COMMITTED slots and the WORK slot,
   2.2.1.6); every other page is a B+ tree page, an overflow page, a page of an extent of slots (2.2.1.20) or a free page. RELATIVE and INDEXED are the same engine with
   different KEY ORDERS and a different number of trees; every sharing mode runs the same statement path. There is no small-file
   path and no in-memory path. A file in any other layout, a store of an earlier format included, is `StoreFormat.Foreign`
   and its OPEN answers '39' (the meta pages carry the magic at offset 32 with version 6; `MetaPage.Describes`).
2. **The page size is 4 096 bytes**, the host's I/O block (Berkeley DB's default rule) and the size the measurements were taken
   at. It is a WIRE value, written as the literal `PageHeader.PageSize = 4096`: the §2023:12.4.5.14.3 GR1 input-output area
   (`IoAreaSizing.InputOutputAreaBytes`, DOC-A.1-164) is also 4 096, but it is an implementor tunable: a page size that
   aliased it would move every page of every store file when the area is retuned. It is a format constant, not a per-file choice: one size makes
   every page computation static, and a record larger than a page's payload goes to overflow pages (2.2.1.4), so no record
   size needs a bigger page. Page numbers are 32-bit, so the format addresses 2^32 × 4 KiB = 16 TiB (2.2.1.9).
3. **Records live in B+ trees.** INDEXED: one PRIME tree (prime key → the record's frame) and one ALTERNATE tree per alternate
   key ((alternate key, release ordinal) → prime key). RELATIVE: records in fixed slots at calculated places, and one tree that says where the slots of a range of numbers lie and which of them
   hold a record (2.2.1.20).
   The leaf entry's value is the ONE frame shape `RecordFraming.EncodeFrameHead`/`ReadFrame` already define (length word,
   extent table, an indexed record's ordinal vector, payload), so the frame codec is the one codec. The FREE tree, the
   LEDGER tree, the TRANSACTIONS tree and every UNDO tree (2.2.1.10) are the same engine.
4. **Crash consistency is SHADOW PAGING with a GENERATION LEDGER and STAMPED POINTERS, not a log** (2.2.1.6): no page that
   either the COMMITTED meta or the WORK meta references is ever overwritten; a statement writes every page it changes to a
   page neither references (path copying to the root, every statement), then the WORK meta; every pointer carries the
   generation of the page it names, so a stale or torn page is recognized the moment it is read; a sync point promotes the
   work meta into the committed slot holding the older generation, so a torn promotion leaves the other slot intact, and the
   RETIREMENT statement that follows every promotion rewrites the work slot onto the new base; every changing statement
   CLAIMS every identifier it mints — its generation, a transaction id, its release ordinals — in the store's memory before
   its first page write and, under the mutex, on page 2 in the same breath, so neither this run unit nor another ever
   issues an identifier a dead or refused attempt drew; every writable OPEN FENCES the
   generation (a promotion of the adopted state 4 097 generations up), so no
   generation a dead history may have stamped is ever stamped again; and a promotion is restartable from the PROMOTING flag
   its claim sets — completed when its slot landed, otherwise run again (a checkpoint) or unwound (a COMMIT), the slot
   being the one durable write that decides it. Rollback of a run unit's transaction is a record-level undo (2.2.1.10); recovery is a bounded verification
   at OPEN (no replay, no rebuild utility); and the three things a crash can do — lose nothing, lose the statements since the
   last sync, or (a transaction's owner dying) have that transaction rolled back — are the only three things it can do.
5. **Coherence across run units is the statement mutex, at PAGE granularity, for every sharing mode that admits
   another run unit's connector** (2.2.1.7): a coherent statement reads ONE page (the work meta) to learn whether it changed
   since the connector last saw it and, when it did, adopts it and DROPS its page cache; it then reads only the pages it
   touches. Nothing reloads and nothing persists whole. Record locks, the lock-presence byte, the store mutex and the Table 19
   columns keep their bytes, their hosts and their observable behaviour (2.2.1.8); one byte region is added, the
   transaction-liveness bytes of 2.2.1.10. A transaction's own locks are not in the region at all: they are pages of the
   file, its HOLDINGS (decision 7).
6. **The boundary of a relative or indexed file is the host's** (2.2.1.9): a WRITE or REWRITE answers '24' only when the
   record would take the store past the format's 2^32 pages or past a maximum file size the host REPORTS (`EFBIG`,
   `ERROR_FILE_TOO_LARGE`, or `ERROR_INVALID_PARAMETER` for a page past the largest file of an NTFS or ReFS volume); a DELETE that meets it answers §2023:9.1.13.6 GR1's '30' with no invalid key condition — item 4's '24' is an attempt to WRITE outside the boundaries, and §2023:14.9.10.4 GR3 and GR4 give a DELETE the invalid key condition only when the file does not contain the record (its tree and ledger rewrite can need a growth page); a medium that is full answers §2023:9.1.13.6 GR1's '30' at the STATEMENT, with the file as the
   previous statement left it, never at a later CLOSE.
7. **APPLY COMMIT, COMMIT and ROLLBACK are per-run-unit TRANSACTIONS with record-level before-images kept in the file**
   (2.2.1.10): a COMMIT is a promotion whose one durable write — the slot write and the sync that acknowledges it — carries
   the transaction's id and whose retirement forgets its before-images. It answers success only once that sync landed; one
   refused before its slot write has committed nothing; and one whose sync after the slot write fails — UNACKNOWLEDGED: the
   operating environment holds the slot, the medium may or may not — REVERSES itself under the mutex it still holds, the
   rollback of its transaction as the promotion's retirement and a promotion of the reversed state, before it answers, so
   that what the program is told agrees with every state the medium can later show; where neither the slot nor its reversal
   can be acknowledged the answer is "unacknowledged" ('30' for the COMMIT and for every ROLLBACK after it until a sync
   lands), never success and never a failure the medium can contradict (2.2.1.10, the UNACKNOWLEDGED-COMMIT rule). Every holding of a transaction is an entry of its own UNDO tree, and the
   HOLDINGS tree is the file's index of those entries by identity, so COMMIT, ROLLBACK and the dead-owner rollback find
   every lock a transaction holds by one walk of the tree they already read. A ROLLBACK re-applies the before-images, touching no other run unit's records; a run unit that dies has its transaction rolled back by the FIRST
   statement any connector with a writable handle runs on the file afterwards — a record statement's coherent entry or an
   OPEN, under the mutex, before that statement touches anything (2.2.1.10). Every record a transaction changes
   and every unique alternate key value its change frees is a HOLDING of the transaction, written INTO THE FILE (the
   HOLDINGS tree, 2.2.1.10) by the statement that makes the change, so the lock outlives the owner's handle: a writer that
   meets a holding at its own lock test probes the owner's liveness byte there and then — '51' while the owner lives, and
   when it is dead the rollback runs first, at that test, before the writer changes anything. The outcome does not depend
   on the instant the death fell (a lock the operating environment releases with the handle cannot protect a
   rollback that runs after the death; the surveyed engines keep a dead holder's locks as RETAINED locks until its backout,
   and so does this one, in the file). A READ's lock (§2023:12.4.5.9.4 GR4) stays a region lock, since nothing restores what a
   READ held. Plus the lock releases §2023:14.9.7.4 GR3 and §2023:14.9.36.4 GR3 name; the data-item half is the compiler's and is its
   own group.

**2.2.1.4 The on-disk format (paged store format 6).** All integers little-endian, as the whole-store format's were. A POINTER is 12 bytes: page
number (4) + the generation of the write it names (8), 2.2.1.6 R3.

```
PAGE (4 096 bytes; every page)
   0   1  kind          M meta · I internal · L leaf · O overflow · F free
   1   1  flags         kind-specific (an overflow's bit 0: last of its chain; I, L, M: 0)
   2   2  entries       entry count (I, L); payload bytes (O)
   4   4  checksum      CRC-32C of every other byte of the page — bytes 0..3 and 8..4095 — the one torn-page detector
                        (2.2.1.6 R3, R6). Kind, flags and entries are covered: one flipped bit in a leaf's entry count fails the check, and the layout
                         golden flips every bit of every page kind.
   8   8  generation    the generation that last wrote this page (2.2.1.6 R2, R3)
  16   4  self          this page's number (a page read from the wrong offset is a torn read)
  20   4  next          O: the next overflow page of the chain; I, L, M: 0 (no sibling pointers: see below)
  24   2  deficit       I, L: the tree's PREFIX DEFICIT g on its ROOT page (the high-water marks, below); 0 on every other page
  26   2  overhang      I, L: the tree's CONTRACTION OVERHANG c − 1 on its ROOT page; 0 on every other page
  28   4  reserved      0
  32  ..  body

META (page 0 and page 1 = the two COMMITTED slots, written alternately; page 2 = the WORK slot; 2.2.1.6)
  32   8  magic "CBNFSTR" + format version 6          (the whole-store header is version 5 with its magic at offset 0, so it is
                                                     Foreign here; a page carrying this magic and version over meta pages that
                                                     name no state (R6 step 1) is `StoreFormat.Damaged`: '30', not GR10's '39')
  40   1  organization  'R' relative · 'I' indexed · 'M' the message store (2.2.1.19)
  41   1  record type   'F' fixed · 'V' varying ('F' for 'M')
  42   4  minimum logical record size · 46 4 maximum logical record size   (§2023:9.1.6, as the whole-store header; 0 for 'M')
  50   2  key count     0 relative and 'M'; prime + alternates indexed
  52   8  generation    the coherence stamp (2.2.1.7); one more per statement that changed the file
  60   8  release mint  an indexed store's next release ordinal; 0 relative
  68   8  page count    pages in the file (the allocation frontier)
  76   8  transaction mint   the next transaction id (2.2.1.10)
  84  12  root[0]       POINTER to the prime tree (indexed) or the table of extents (relative)
  96  12  free root     POINTER to the FREE tree (page number → nothing), the same B+ tree engine
 108  12  ledger root   POINTER to the LEDGER tree (2.2.1.6): page number → (generation of last write, state)
 120  12  transactions root  POINTER to the TRANSACTIONS tree (2.2.1.10): transaction id → POINTER to its UNDO tree
 132   8  committed generation   the generation of the promotion this slot's tree descends from (in a committed slot,
                        its own generation; in the work slot, its BASE: the ledger lists the pages allocated since it,
                        and R6 classifies the work slot by it)
 140   8  stamp mint    the highest generation CLAIMED on this history (2.2.1.7): a changing statement
                        writes page 2 with `stamp mint` = its generation BEFORE its first page write, so a live run
                        unit that continues the history after a death never stamps a generation a dead statement
                        stamped; equal to `generation` after a completed statement, above it after a dead one
 148   1  flags         bit 0 PROMOTING: a promotion's claim set it and the retirement's page 2 clears it (R5), so a
                        coherent statement that finds it set under the mutex completes the promotion; the other bits 0
                        (there is no clean-close bit: a writable OPEN fences whether or not the last close
                        was clean, R6, so no bit need prove one)
 149   8  committing    the transaction id a COMMIT's promotion commits (2.2.1.10): set by that
                        promotion's claim, carried into the committed slot by its slot write — the one durable write that
                        decides the COMMIT — and cleared by the retirement that removes the entry; a fence copies it from
                        the committed meta it adopts; 0 otherwise. Meaningful in a committed slot; in page 2 it is a claim
 157  12  holdings root POINTER to the HOLDINGS tree (2.2.1.10): (kind, identity) → transaction id — every
                        record identity and every unique key value an open transaction holds, kept in the file so that a
                        dead owner's locks survive its handle
 169  ..  per key, its descriptor, written by the ONE key codec
           (`MetaPage.WriteKeyDescriptor`/`ReadKeyDescriptor`): segment count(4) and per segment offset(4) length(4)
           (kb/Work PB1099's SOURCE-phrase windows), duplicates(1), suppress(Int32 biased code-unit count + UTF-16 code
           units), collation-length(1), collation(ASCII fingerprint); an ALTERNATE key's descriptor is then
           followed by its root(12), the POINTER to its tree (the prime key's tree is root[0] at 84, so the prime key's
           descriptor carries none)
   ..  the per-key descriptors are bounded by the page: 3 692 bytes hold at least 48 keys of 64-byte descriptors; a
       declaration past the page's capacity is refused at the OPEN with '39' (DOC-A.1-129 names the limit)

INTERNAL (I)   body: a leftmost child POINTER(12) at 32, then entries × { key length(2), key bytes, child POINTER(12) } ascending
LEAF (L)       body: entries × { key length(2), value length(4), key bytes, value bytes } ascending;
               a value whose length word has bit 31 set is an OVERFLOW REFERENCE (its low bits 16, the reference's own
               size): a POINTER(12) to the first overflow page + 4 bytes total length; each overflow page's `next` is paired
               with the next page's generation in its own body's first 8 bytes (so the chain is stamped like every other
               pointer)
OVERFLOW (O)   body: 8 bytes next-page generation, then up to 4 056 payload bytes, chained by `next`
FREE (F)       body: unused (a free page keeps its header so a stale read is recognizable)
```

- **Keys are BYTES in the file's channel character set** — the same `FileCharacterSet.Medium` bytes the frame payload carries
  (one byte per character position, CODE-SET conversion applied, 2.2.1.5) — and the tree compares them through a
  KEY ORDER chosen once per tree at OPEN (`IKeyOrder`): ORDINAL bytes for a native collating sequence, WEIGHTED (decode, then
  the key's `CobolCollation` as `FreezeOpenSequences` fixed it at the OPEN, §2023:12.4.5.7.4 GR1) for a declared one — a
  positional WEIGHTED order (ordinal under a CODE-SET, or a standard-comparison sequence) compares the bytes through one
  256-entry weight table built at construction from the one decoding rule, with no string per comparison,
  and a locale-based one decodes a key into a stack buffer through the same one-byte decoding and finds its collation key in
  the sequence's key cache by its characters (`CollationKeyCache`'s span lookup), so a cached key costs no string either; a
  search's probe is converted ONCE (`IKeyOrder.Prepare`: the locale order's probe decoded and keyed, the composite and holdings
  orders wrapping their part's; null for an order that compares the bytes as they are), and each comparison of the descent
  or of the bounded walk then looks up the stored key alone — NUMERIC for a relative record
  number (stored as 8 bytes big-endian, so ordinal byte order IS numeric order and the ordinal comparer serves), and COMPOSITE
  for an alternate tree (the key's order, then the 8-byte big-endian ordinal). A START's partial key (§2023:14.9.41.4 GR17b sets its
  length, c) and d) truncate each stored key to it, e) compares them by §2023:8.8.4.2.7's equal-length rule) is a
  seek to the prefix under the same order; the '02' look-ahead of §2023:14.9.30.4 GR27 is the next entry's key prefix. §2023:14.9.41.4
  GR17 c) and d) define that seek as a SEQUENTIAL search (forward, or in reverse for the LESS relations), and the tree narrows it by
  binary search wherever the qualifying entries are one run of the key order (`IKeyOrder.PrefixNarrows(length)`): at every
  length under an order that compares position by position — the bytes, and a sequence under §2023:8.8.4.2.7 GR1's standard
  comparison (`CobolCollation.UsesStandardComparison`) — and under a LOCALE-BASED sequence at the key's whole length only:
  a START key as long as the record key (GR17 b)) has nothing truncated by c) and d), so the prefix comparison IS the key
  order and every whole-key START reads the tree's depth (a leaf or two more where it settles across a leaf boundary). The
  `WeightedKeyOrder` carries the key's length for that and refuses a longer key or prefix (GR14 bounds a START's length by the
  key's). A SHORTER partial key under a locale-based sequence is not one run (§2023:8.8.4.2.11, *"not necessarily performed
  character-by-character"*: under the root locale "áa" < "ab" while "á" > "a"), so it is GR17's
  sequential search, started at a PRIMARY-LEVEL BOUND and ended at the end of the run that ties it:
  - **Two high-water marks per tree**, on the ROOT page's header (bytes 24..27 above), raised by every INSERT
    (`IKeyOrder.MarksOf`, once per inserted key) and never lowered by a DELETE, so they hold for every key the tree holds:
    the PREFIX DEFICIT g, the largest (cut − level-1 weights before it) of any key, and the CONTRACTION OVERHANG c − 1,
    the longest run between two consecutive cuts of any key, less one (`Collator.PrefixShapeOf`; a CUT is a position no
    mapping of UTS #10 S2.1 straddles — a code point, a Hangul syllable, the longest contraction, a discontiguous one to
    its furthest mark — that begins with a starter, so the walk of the text before it is the walk of that part on its own;
    a text walked in NFD is measured in its own positions through the normalizer's origins). An ignorable character (a
    control, a soft hyphen, a variable under shifted alternate handling) and a contraction raise g, an expansion lowers it;
    ordinary text has g = 0 and c = 1. Both are taken over the operand §2023:8.8.4.2.11 compares — *"trailing spaces are
    truncated from the operands except that an operand consisting of all spaces is truncated to a single space"* — so a
    key's padding counts for nothing. The marks live on the root because PATH COPYING rewrites the root at every change of
    the tree: they are crash-consistent with the root the meta names by the same shadow paging as every node, travel with
    the root another run unit's statement left (`PagedTree.Adopt`, 2.2.1.7), and need no meta field and no wiring per tree.
  - **The bound.** For a probe of k positions, m = max(0, k − g − (c − 1)), and B = the first min(m, |Pp|) level-1
    weights Pp of the probe's own key, cut before the first weight below a space's (`IKeyOrder.BoundOf`). Every stored
    key's first |B| level-1 weights are then the first level-1 weights of its truncation to k (the last cut s at or
    before k lies at or after k − c + 1, the mappings before s are the truncation's own, and they yield at least
    s − g ≥ m weights), so "the stored key's first |B| level-1
    weights against B" (`IKeyOrder.CompareBound`) is a fixed-length comparison, monotone in the tree's order, whose
    answer below (above) B means a truncation below (above) the probe at level 1. The space cut is the trimming's: a
    truncation that ends in spaces of the key's interior loses them, so it is a proper prefix of the probe at level 1,
    while the stored key's own space weights meet the bound — and a bound weight below a space's would place that key
    above the bound while its truncation is below the probe. (A tailoring with a contraction that holds a space gives
    every key the deficit of its whole length, so every partial key takes the empty bound.)
  - **The walk.** FORWARD relations (EQUAL, GREATER, NOT LESS) seat at the first entry at or above B, REVERSE relations
    (LESS, NOT GREATER) at the last at or below it, both by the tree's binary descent (`BTreeCursor.Search`); the walk is
    GR17's, entry by entry in the search's direction with the exact GR17 predicate (`ComparePrefix`) deciding, and it never
    leaves the RUN (the entries that tie B): an entry past the run's end has a truncation above the probe, so it is the
    answer of GREATER and NOT LESS when nothing in the run qualified and ends EQUAL with none (GR17 e) 2.); an entry before
    the run's start has a truncation below it, the answer of LESS and NOT GREATER. Inside the run no bound exists in this
    tree: its entries are ordered by their CONTINUATION past k before their lower levels, prime keys are unique so almost
    every continuation is its own group, and a qualifying variant ("SMÍTH…" above "SMITH") can sit in any group — the run
    is exactly the entries whose truncation ties the probe at level 1, the ones GR17 c) and d) must examine at the lower
    levels, and reading it is the optimum for this tree (only a second index, written by every INSERT, REWRITE and DELETE
    of every locale-keyed file, could beat it; `BTreeCursor.Search` is the seam it would plug into). So the search is exact for
    every table and every key, reads the depth for every full-length probe and for every partial probe that no entry
    ties at the primary level, and the depth plus the leaves of the run up to its answer for one that entries tie; no
    statement reads the whole file unless the whole file ties the probe's base letters. m = 0 (a probe within the
    margin, or a tree whose marks are large) gives the empty bound, which is GR17 from the first (or last) entry as
    written; ordinary text (g = 0, c = 1) never takes it.
  - **The cases** (`LocalePartialStartTests`): the model (GR17 as written, `FindIndex` / `FindLastIndex` over the sorted
    keys) against the engine for every relation and every partial-key length, over key sets of accent and case variants,
    embedded controls and soft hyphens, interior and trailing spaces and tabs, expansions ("æ", "ß"), Czech "ch" and
    Danish "aa" cut by the truncation, Hungarian's doubled digraphs (three characters, two primaries: the overhang's case)
    and a TAB where a stored key's interior spaces fall to the trimming (the space cut's case), and through the composite
    order of an alternate tree; the pages (ordinary text reads the depth and the leaves its run crosses; a probe above
    every key the depth alone; a run of variants its variants ahead of the answer); the marks on the root page and zeros
    elsewhere (`AuditShape` checks it in every model run of `BTreeModelTests`), across CLOSE and OPEN, a DELETE and the
    tree's emptying; a statement that raises them killed before or after, or refused at, every one of its writes
    (2.2.1.16: the next OPEN finds the previous tree with its marks or the new one with the raised marks); a refused read
    at every read of the search ('30', the retry answers GR17's entry); and another run unit's statement adopted between
    two of this one's (2.2.1.17).
- **An INDEXED record is n + 1 entries, one per tree.** WRITE inserts the frame under the prime key and, for every alternate
  key whose value is not the key's SUPPRESS WHEN value (the §2023:12.4.5.6.4 GR6 suppression; §2023:14.9.30.4 GR21c: such a record *"is not
  considered to exist"* under that key), an entry (alternate key, ordinal) → prime key, every ordinal the one fresh mint value (§2023:14.9.51.4 GR40). REWRITE
  replaces the prime entry's value and, for each alternate key whose value or suppression changed, deletes the old composite entry and inserts the new one with a fresh ordinal — which is §2023:14.9.35.4 GR24
  a)/b) by construction: *"When the value of a specific alternate record key is not changed, the order of retrieval when that
  key is the key of reference remains unchanged"*, and a changed key's record is last among its duplicates because its ordinal
  is the largest. DELETE removes n + 1 entries. A sequential READ under an alternate key walks that tree and takes the record by
  one prime lookup; the record's ordinal vector in the frame is what locates its alternate entries for REWRITE and DELETE, and
  a reload-time renumbering cannot exist because nothing is renumbered. The n + 1 entries change in ONE
  statement of the page layer (`KeyedStore.Change`: every tree edited in memory, one reservation sized to all of them, every
  root set, page 2 last), and the statement's ordinal is the one `PagedFile.ReleaseMint` names after the statement's entry,
  which `PagedFile.Begin` then claims. The frame
  carries one ordinal per key the META PAGE records, and an alternate entry is a record's only while the record still
  carries the entry's ordinal under that key: the opt-out of DOC-A.1-129 (`WISEOWL_COBOL_KEYCHECK=OFF`) lets a description with a
  different key table drive the file's trees by key number, a tree it does not declare is not maintained by its statements,
  and such a tree's stale entry is passed over by every reader instead of naming a record that does not have it.
- **A RELATIVE record is in a slot** (2.2.1.20). The highest record number (§2023:14.9.51.4 GR29a, *"one greater than the
  highest relative record number existing in the physical file"*) is the last bit of the last entry of the table of extents; START,
  READ NEXT and READ PREVIOUS are a seek there and the next bit.
- **A record larger than a leaf can hold inline goes to overflow pages**: a leaf entry keeps a value inline when the value is at
  most 1 016 bytes (a quarter of the body, Berkeley DB's `page_size / (minkeys × 2)` with two keys per page) AND the whole entry
  (6 + key + value bytes) is at most half a body, 2 032 bytes, and otherwise an overflow reference of 16 bytes; the frame is read
  from the chain. The second condition is needed because with the first alone a 1 016-byte key and a
  1 016-byte value make a 2 038-byte entry, two of which do not share a page, so a split could not always make two pages; with
  both, any two entries share a page and every split is a two-way split. So the maximum record size is the host's, not the
  page's. Keys are bounded by the leaf: a prime key longer than 1 016 bytes, or an ALTERNATE key longer than 1 008 (its tree's
  entry key is the key and then the 8-byte ordinal — a bound of 1 016 for every key would let a 1 009-byte alternate key reach the tree as its caller's defect), is refused at the OPEN with '39' as
  a fixed-attribute conflict the format cannot hold (DOC-A.1-129), in every open mode, OUTPUT included, before the file is
  touched (`KeyedConnector.FormatHolds`); the tree itself refuses one as its caller's defect (`BTree.MaxKeyBytes`).
- **How the tree changes (`BTree`).** A statement's changes to a tree are made IN MEMORY first — the path to each
  changed entry copied, nodes split, merged or rebalanced — and FLUSHED once: every changed node is written exactly once, children
  before parents, to the statement's reserved pages, and every page the tree stopped referencing is handed to the ledger
  (`released` or `freed`, R2). So R1 holds by construction, no (page, generation) pair is written twice however many changes a
  statement makes to one tree (R3's corollary), and both the pages a statement will write and the pages it stops referencing
  are known before it begins (`StatementBound.Of`), which size its reservation: its own pages, and the LEDGER pages its
  releases take — a DELETE or shortening REWRITE of a committed record of k overflow pages adds k `freed` entries, so a
  bound from the reserved pages alone ran out of ledger pages on a 4 MB record (a 1 000- and
  a 2 069-page record are cases, the second killed and refused at every write). A node is split when it passes a page body — where the larger half is smallest, or, for an
  APPEND above every key of the tree, just past what fitted before (Berkeley DB's rule at the right edge), so a sequential load
  fills its pages — and is merged with a sibling, or borrows from one, when a change SHRANK it below a quarter of a body (a page
  an append left small is left to fill). **There are no sibling pointers**: a leaf's `next` is 0, because path copying cannot
  keep them — a rewritten leaf's left neighbour would still name the superseded page, and re-pointing it would copy every leaf
  to its left, which R1 forbids doing in place. A cursor holds its root-to-leaf path and crosses leaves by climbing it to the
  first ancestor with a further child (so READ NEXT reads ≤ 1 page within a parent and ≤ d − 1 across one, 2.2.1.11); a cursor
  whose tree changed since it was positioned re-seeks from its current key: another statement replaced the root
  (`PagedTree.Adopt` takes the root a coherent entry adopted, 2.2.1.7), so it never walks a superseded path whose pages may have
  been reused, or the cursor's own run unit edited, flushed or discarded the tree — detected by the tree's CHANGE COUNTER,
  never by comparing roots, because a second edit of a node the pending edit already copied changes it in place under the
  same root (the root comparison stepped through shifted lists, an entry returned twice or
  skipped). A torn or stale page met by a read answers '30' and discards the tree's pending edit; a read the medium REFUSES
  answers '30' too and is no verdict on the page — the resident LEDGER's load reports which (`PageCheck.Unreadable`), so R6
  step 3 never rejects a DESCENDANT for a refusal (the tree's every read point is a refused-read
  case, `BTreeCrashTests`). The LEDGER is a RESIDENT instance (every node in memory, read whole at each
  adoption, R6 step 3 needing all of it anyway); every other tree reads the pages a walk needs.
- **The tree's types.** `BTree` is the edit engine both arrangements share (the path copy, split, rebalance,
  root, flush and discard, `TryGet` and the cursor entry points); what differs is only whether a flush leaves the written node
  in memory (`BTree.KeepsNodes`): `PagedTree` keeps the page alone and adopts a root (`PagedTree.Adopt`), `ResidentTree`
  keeps the node too and lists its own pages and leaves and forks (`ResidentTree.Pages`, `Leaves`, `Fork`), so no operation
  of one arrangement can be called on the other. **A node is its page** (`BTreeNode`): the INTERNAL and LEAF bodies of 2.2.1.4 as they
  lie on the medium, with the offset of each entry beside them. An edit moves the bytes of the entries behind it, a copy is one copy of the
  page and of the offsets, and a flush hands over the page itself, so what a statement costs in memory follows the pages it changes and not
  the entries they hold. `BTreeSlot` and `BTreeChild` are views of one entry; a leaf's value
  inline or as an overflow chain is `ValueStore`, the binary search and its probes `KeySearch`, and the cursor `BTreeCursor`,
  which reads the tree through its internal view (`ViewRoot`, `Order`, `Version`, `Load`, `ValueOf`) and no private field.
- **A cached tree page keeps its decoded node.** A walk asks the store for a NODE (`PagedFile.ReadNode`), not for
  bytes: the first read of a page through its stamp decodes it once (`BTreeNode.Decode`, which finds the entries) into the page cache's entry beside
  the verified bytes (`CachedPage.Node`), and every later read through the same stamp is served that node, so a warm TryGet or
  cursor step allocates no page buffer and decodes no entry (`BTreeShapeTests`' warm-read witness). This is sound because a node
  that carries a page is never changed: an edit copies the nodes on its path (`BTreeNode.Clone`), and the resident load gives its
  in-memory children to another node over the same page (`BTreeNode.WithChildren`). The node is the page's at its generation and leaves with its bytes — replaced when the store
  writes the page again, evicted with it, dropped with the cache at an adoption (2.2.1.7) — and the key and value arrays a read
  returns are copies of the node's (`BTree.TryGet`, `BTreeCursor.Key`, `BTreeCursor.ReadValue`), so nothing a caller does to one
  reaches the cached node.
- **Free space.** A page leaves a tree in one of two ways and the LEDGER (2.2.1.6 R2) records which: a page the COMMITTED tree
  references is `freed` and quarantined until the promotion that makes its freeing durable (R4); a page allocated since the
  committed generation is `released` and reusable by any LATER statement (R1 keeps the work meta's own tree intact). At a
  promotion the freed and released pages move to the FREE tree. An allocation takes a released page, else the lowest page of
  the FREE tree, else the page at `page count` (the file grows). The file never shrinks of its own accord; `OPEN OUTPUT`
  creates a new three-page store (§2023:14.9.27.4 GR18, *"After the creation of the file, the file contains no records"*) through
  the connector's own handle as a PROMOTION OF THE EMPTY STORE, decided by one durable write: the three meta pages are read
  (and kept); the empty meta is given the generation N = the fence's bound over every meta page that decodes
  (max(generation + 4 097, `stamp mint` + 1), 0 when none does), so the new store never reissues a stamp the previous one
  wrote (R3) — written into the slot that does NOT hold the previous store's committed meta, and SYNCED (the commit point);
  then page 2 — synced before the next write when the file is longer than three pages, so an interruption leaves at most one
  meta page unreadable (R6 step 1) — the other slot, `RandomAccess.SetLength` to three pages — the one truncation — and a sync. Until the commit write is handed over the previous file is whole; after it the empty store is the
  committed meta. A REFUSAL at any point but the last sync is §2023:14.9.27.4 GR25's unsuccessful OPEN, *"the file is not
  affected"*: the meta pages written so far get their previous bytes back, newest first, a file shorter than three pages its
  previous length TO THE BYTE (the medium's length is in bytes, `IPageMedium.Length`: a foreign
  file need not be a whole number of pages, and a length kept in whole pages would cut its tail off), then
  one sync, and the OPEN answers '30'; a refused last sync follows the truncation, so nothing is left to
  undo and the medium's state is unknown, as at every refused sync (2.2.1.16). (The creation cases kill and refuse the creation at every write, sync and the truncation,
  over a previous store and over a file with none.)
- **What the pages prove at a glance.** An internal page holds ⌊(4 064 − 12) / (2 + k + 12)⌋ keys of k bytes and one child
  more; a leaf holds ⌊4 064 / (6 + k + v)⌋ entries of v-byte values. With 22-byte internal entries (an 8-byte relative key and a
  12-byte pointer) a page holds 184 keys and 185 children, and a sequential load's append splits leave every internal page but
  the rightmost of its level with 184; a leaf of 8-byte frames holds 184. So such a tree is 1 level to 184 records, 2 levels to
  185 × 184 = 34 040, 3 levels to about 6.3 million and 4 to about 1.15 billion — the boundaries the shape test measures
  (184 → 1 level, 185 → 2, 34 040 → 2, 34 041 → 3). A realistic 80-byte record frame gives 39 per leaf: 3 levels hold about
  1.3 million records, 4 levels 245 million. With 40-byte prime keys an internal page holds 75 keys and a leaf 16 records of
  200 bytes: 3 levels cover 90 000 records, 4 levels 6.7 million, 5 levels 500 million. These are FULL pages, a sequential
  load's; random inserts leave pages about two-thirds full on average, which costs a level only near a boundary. Every level
  but the leaf fits a cache of a few hundred pages, which is why a READ is one page of I/O in the steady state and O(log n)
  only cold (2.2.1.11).

**2.2.1.5 The code set and the character set.** The frame payload and the key bytes are the channel bytes of
`FileCharacterSet.ToChannel` + `Medium.GetBytes` (one byte per character position; a character with no byte image is refused at
the WRITE with '91', DOC-A.1-110, before any page is touched), and a READ decodes them with `FromChannel` (§2023:13.18.13.4 GR6a:
the frames come back in the native character set). The meta page, the page headers, the key lengths and the ordinals are the
§2023:9.1.7.2 information *"the implementor may add to the record on the physical storage medium"* and are never converted. A declared COLLATING SEQUENCE orders the tree through the
weighted key order; its fingerprint in the meta page is what makes a file created under one sequence refuse an OPEN under
another ('39', §2023:14.9.27.4 GR10 — *"The implementor defines which of the fixed-file attributes are validated during the
execution of the OPEN statement"*), because an index ordered under one sequence cannot be searched under
another.

**2.2.1.6 Crash consistency: the generation ledger.** The whole scheme is six rules; each has crash scenarios (2.2.1.12), and
2.2.1.15 tabulates every structure they write against every reader of it. The scenario that makes each rule necessary is
under the rule (R1, R2, R3, R5, R6 and 2.2.1.7).

- **R1 — a page that EITHER slot's tree references is never written.** The committed slot names a tree whose every page was
  synced to the medium at the promotion that wrote it; the work slot names the tree of the last COMPLETED statement. A
  statement that changes a page allocates another page, writes the new content there and re-points the parent, up to the root
  (path copying; the root's new pointer goes into the WORK meta). This holds for every tree, the ledger included. *Rewriting
  in place a page allocated since the committed generation, on the ground that the committed tree does
  not reference it, fails in this scenario: 3 000 sequential WRITEs with no promotion, then a death
  during WRITE 3 001 after the rightmost leaf was rewritten in place and before the work meta — the work meta of statement
  3 000 names that leaf at generation 3 000, the page says 3 001, R6 rejects the work slot and adopts the committed one, and
  3 000 WRITEs that answered '00' are lost. Writing in place anything the last completed statement references cannot meet the
  bar, so nothing referenced is ever written.* The price is one path copy per tree per statement (2.2.1.11): a sequential
  relative WRITE writes d + 3 pages instead of 3, 50 µs instead of 25 at the measured 8 µs a page.
- **R2 — every page allocated since the committed generation is in the LEDGER with the generation of its last write and its
  state: `fresh` (referenced by the work tree), `released` (allocated since, referenced by no tree now; reusable by any statement
  later than the one that released it), `freed` (a committed page released since; quarantined, R4).** The ledger is a small
  B+ tree of the same engine whose root pointer is in the work meta; it is path-copied by the statement that changes it, like
  every tree, so the work meta and the ledger always agree. In memory the tree is the list too: a statement holds what it changes beside the
  tree until it writes the ledger (`LedgerChanges`), and the `released` pages in order (`PageList`), and never copies the list
  (`KeyedStoreStatementCostTests`). The ledger does not list its own pages: they are verified through
  their stamped pointers (R3) when the ledger is walked. The pages of the ledger a statement SUPERSEDES — the previous
  statement's ledger, allocated since the base — are `released` in the new one, and a `released` page the statement reuses
  for its own ledger leaves the list (without the removal the ledger would list its own page as
  reusable and the next statement would overwrite it while page 2 referenced it). **Allocation never happens while the ledger is being written:** a
  statement reserves its pages first — the released pages the in-memory ledger offers, then one batch of the lowest FREE-tree
  pages sized to the statement's bound (2.2.1.11) — its own pages plus the FREE-tree and LEDGER pages it rewrites, the
  ledger's sized by one entry per page reserved and per page the statement's edits stop referencing (`StatementBound`) —
  then growth — writes its data and free-tree pages, and writes the ledger LAST from the reservation; a reserved page the statement did not use is recorded as `released`, never lost. **The
  GENERATION CEILING:** a statement whose generation — its CLAIM, 2.2.1.7 — would exceed the committed generation + 4 096
  (`GenerationCeiling`, a format constant) promotes first — R5's statement-count checkpoint, stated as a rule of the format —
  so every stamp a history based on committed generation G issues lies in (G, G + 4 096], the stamps of a statement that died
  with its pages written and its meta unwritten included (a claim above G + 4 096 cannot be written without a promotion).
  R6's fence depends on this bound.
- **R3 — every POINTER is STAMPED with the generation of the write it names, and a read through a pointer verifies the page:
  its checksum, its `self`, and its generation equal to the stamp.** A page that is torn, lost (the medium shows an older
  version of the same page number, which a released-then-reused page makes possible) or stale is therefore recognized at the
  moment it is read, in every statement and not only at OPEN, and answered as §2023:9.1.13.6 GR1's '30'. Stamping is what lets
  R6's verification trust the ledger's own pages and what makes a reused page safe. **Its corollary, which the stamp needs to
  mean anything: no (page, generation) pair is ever written twice in a file's history**. Within one history a
  generation belongs to one statement ATTEMPT — the attempt CLAIMS it before its first page write, in the store's memory
  and, under the mutex, on page 2 (`stamp mint`, 2.2.1.7), so a later attempt stamps above it whether or not it completed:
  this run unit's from the memory a refused attempt leaves raised, another's from page 2; every history
  begins at a promotion or at R6's FENCE, whose generation is above every stamp the history it supersedes could have issued
  (R2's ceiling, which bounds the claims); and the only pages written more than once — the three meta pages — are reached by
  their fixed numbers, never through a stamped pointer. *Without the fence, a work slot rejected at
  generation G + k and a history restarted at G + 1 would stamp the reclaimed pages with the generations the abandoned history
  gave them, and a lost write over one such page would pass R3 with the abandoned content (page 700 at
  generation 105 twice). The fence closes that only across an OPEN: on a shared file the history
  continues WITHOUT one — run unit A's WRITE reserves the lowest FREE page p, writes it stamped g + 1 and is killed before
  page 2; were there no claim, run unit B's next statement would find page 2 at g, the generation it last saw, stamp g + 1 and
  reserve p too, so (p, g + 1) would be written twice, and a power loss that kept A's p and B's page 2 would pass R3 with a
  record whose WRITE never completed and without one whose WRITE answered '00'. The claim is what makes a dead attempt visible to a live continuer: B
  finds `stamp mint` = g + 1 above the g it last saw and claims g + 2.*
- **R4 — a FREED page is not reused before the promotion that makes its freeing durable.** Until then the committed meta
  references it, and R1 forbids writing it. At promotion the ledger's `freed` and `released` pages move to the FREE tree and
  its `fresh` pages leave the ledger (they are now committed pages, R1 applies); the ledger's own pages, now referenced by the
  committed slot, are `freed` in turn . The moving is the RETIREMENT statement of R5.
- **R5 — a PROMOTION is: the CLAIM — page 2 := the meta being promoted AT A FRESH CLAIM P (page 2's own content for an
  ordinary promotion, with `generation` := P, the next claim; for the fence, the ADOPTED meta with `generation` = F,
  since after a rejection page 2 holds the superseded slot, 2.2.1.16), with `stamp mint` = the retirement's claim P + 1
  and the PROMOTING flag set (2.2.1.7) → sync the data file
  (`FileStream.Flush(true)` on the connector's own handle) → read both committed slots and write page 2's content, with
  `committed generation` = its generation, to the COMMITTED SLOT THAT DOES NOT HOLD THE COMMITTED META (the lower valid
  generation, or the invalid one — decided from the slots as they are NOW, under the mutex, never from memory: another run
  unit may have promoted since this one last looked) → sync again → the RETIREMENT statement, whose page 2 clears the flag
  (a page the retirement reserves for itself is `fresh` in the new ledger, never also moved into the FREE tree).**
  *Why a fresh claim: promoting page 2 at its own generation g, the last
  completed statement's, with the retirement claiming above the mints, would fail. Refused statements since the base raise the mint
  without raising g, so the retirement's claim could lie above g + 4 096 — outside the window R2's ceiling gives a history
  based on g, which is what the fence at g + 4 097 relies on: a retirement that died there would leave pages stamped at the very
  generation the next OPEN's fence would reissue. Promoting at a claim P, above every claim before it, makes every history
  begin above everything it supersedes, and P is a meta generation only (no page is stamped P).*
  Two syncs make the meta copy strictly after the pages it names, and alternating the slots makes the one write the scheme
  depends on survivable: a promotion whose slot write is torn leaves the other committed slot whole and the work slot, synced
  by the first sync, naming the state the promotion was making durable (page 0 is never overwritten in place, which would give a torn page 0 no outcome). **A promotion is RESTARTABLE from its flag, and the slot decides how:** the
  promoter holds the mutex from the claim to the retirement's page 2, so a coherent statement that finds PROMOTING set under
  the mutex knows the promoter died part-way or was REFUSED part-way (a refused promotion answers '30' and leaves the flag, except a COMMIT whose sync 2 is refused, which REVERSES before it releases the mutex, 2.2.1.10; so a flag found beside a landed slot is a dead promoter's or a refused retirement's, and completing it is
  right for both), and page 2 — written last by the statement before the promotion, untouched by it but for the
  claim and the flag — is still exactly the state being promoted. The statement reads both slots. A slot that names page
  2's generation means the promotion LANDED, and the statement completes it: the syncs are not skipped, since the dead
  promoter may have died before its second one, and the retirement claims above the dead retirement's claim, so its pages
  are stamped afresh — and writes that claim to page 2 (the flag still set) before its first page write, so a death inside
  the restarted retirement is continued above it in turn; and were that claim to pass the promoted generation + 4 096, the
  promotion runs again from a fresh claim instead — a retirement that removes the transaction `committing` names, if any. No slot names it and
  `committing` is 0: the statement runs R5 from the claim — a checkpoint or a CLOSE is harmless when repeated. No slot
  names it and `committing` is a transaction t: the promotion was a COMMIT that did not land, and the statement UNWINDS
  it — page 2 := the same content with PROMOTING clear and `committing` 0, nothing else written — so that t is an ordinary
  active transaction again, intact with its UNDO tree and its holdings: its owner, alive, was told the COMMIT failed and is
  rolling back (§2023:14.6.13.1.3 GR8) or retrying; dead, it is rolled back by the dead-owner step, which runs next. Only
  then does the statement proceed with its own work. R6 needs no flag: it classifies the same states by base and
  generation (a DESCENDANT whose promotion never reached a slot, or the PROMOTION SOURCE), and its fence applies the same
  rule to `committing` (step 4).
  **The retirement statement** is an ordinary statement — one generation (its claim, 2.2.1.7), R1-R3, page 2
  written last — that moves the promoted ledger's `released` and `freed` pages into the FREE tree (path-copying the FREE tree:
  its new pages are `fresh` in the new ledger, the FREE-tree pages it replaced `freed`), drops the `fresh` entries (committed
  pages now), records the promoted ledger's OWN pages — the pages its walk read; the committed slot references them through
  its ledger root, so R1 and R4 protect them until the next promotion — as `freed` in the new ledger (and the promoted FREE
  tree's own pages likewise), and writes page 2 with `committed generation` = the promotion's generation and the new
  ledger's root. A page at or past the promoted state's `page count` never enters the FREE tree: it is reached by nothing,
  and the next growth reuses it (a rejected history that grew the file leaves its grown pages there; putting them in the
  FREE tree as well would let growth and the FREE tree hand out the same page). *The promoted
  ledger's own pages are never moved straight into the FREE tree: R4 quarantines them. The committed
  meta's ledger is read again whenever R6 adopts the committed meta (its fence retires that ledger, step 4), so a reused ledger
  page would fail R3 inside the fence of a file whose committed tree is intact; R4's reading stands, and 2.2.1.15's LEDGER row
  says so.* Until page 2 lands, the work slot still names the promoted ledger on the OLD base; that state is R6's
  PROMOTION SOURCE, and a writable OPEN (R6) or the next coherent statement of a live run unit (2.2.1.7, the PROMOTING flag)
  completes it. *A promotion that never wrote page 2 would leave every OPEN after
  a CLOSE a work slot whose base is older than the committed meta's: rejecting it reclaims "the abandoned ledger's
  pages" — the committed tree's own leaves — into the FREE tree, and the next WRITE allocates a live leaf. So the state
  after a promotion has a name and a rule.* Promotions happen for EVERY file, under commit
  control or not: at CLOSE (which syncs once more after the retirement, so a closed file's OPEN verifies the retirement's few
  pages and nothing else), at the run unit's implicit CLOSE of every open file (`FileRegistry.CloseAll`), at COMMIT (2.2.1.10),
  as a CHECKPOINT at R2's generation ceiling or whenever the ledger holds more than 1 024 pages, and as R6's FENCE. A promotion
  never changes what a ROLLBACK restores, because the rollback target is the run unit's before-images (2.2.1.10), not the
  committed slot — which is why no file needs a ban on promotion under commit control, and the unbounded ledger it would bring.
  The checkpoint bounds R6's verification at 4 MiB of reads (about 20 ms at the measured 12-15 µs a page) and costs, at the
  measured 3 ms per sync pair, under 2 µs per statement amortized.
- **R6 — the ADOPTION RULE decides which meta is the file. It runs UNDER THE STORE MUTEX** (2.2.1.7: exclusive through a
  writable handle, shared through a reader's) at the run unit's first OPEN of the physical file (a later connector of the same
  run unit attaches to the open store, 2.2.1.7, and runs none of this). Read pages 0, 1 and 2 (three reads; the whole of what
  an OPEN reads besides the verification below) and validate each checksum; then:
  1. the COMMITTED meta C is the valid committed slot with the higher generation G (`MetaSlots.Basis`), and the three pages
     say when that slot is NOT the newest: every protocol that writes two meta pages syncs the first before the second, so an
     interruption leaves at most ONE of them unreadable, and a page 2 whose base is above both slots' generations descends from a
     promotion whose slot was durable and is lost — damaged, or never kept by the medium. The other slot is then an OLDER STATE (the
     empty store, for a file loaded and closed once), and is never adopted: page 2 is a whole state of its own on the lost base
     and STANDS IN for the slot, its ledger and `fresh` pages verified as step 3 verifies a DESCENDANT's, and the fence writes
     the lost slot again. (An EMPTY page 2 over two sound slots is the refused creation whose undo was refused page 2, 2.2.1.16: the
     slots are the file.) The OPEN is unsuccessful with '30' (§2023:9.1.13.6 GR1), and nothing is written, when no state can be named
     without risking an older one: neither slot validates; one slot and page 2 do not; the page 2 that stands in does not verify; or page 2 alone does not validate
     and the file holds a page past the meta pages with a generation above G + 1 (`PageIo.HoldsWorkAbove`, a scan of the file made in this case only).
     A promotion at G is followed by its retirement at exactly G + 1, and every later statement stamps its pages above that, so such a page
     belongs to a statement that only page 2 could name, and it may have been answered '00'. So ONE damaged meta page loses nothing in a file that was closed, and two are
     '30'. The one state with an unreadable slot that opens is an interrupted FIRST creation: a file of 0 bytes gets page 2 first (→ sync), then the slots,
     so two blank slots before an empty page 2 are the empty store, and a file cut short to any length is not that. What stays undetected is a page
     that is whole and old: a page 2 replaced by its own earlier content is what a power loss leaves (2.2.1.2's contract), and so is a page of the last statements
     that does not verify, which step 3 answers with the last sync point and a notice on standard error (`LostRecords.ReportOlderState`);
  2. the WORK slot W is classified by its base (`committed generation`) and its generation against G:
     - a DESCENDANT: W validates and its base equals G — the last completed statement of the history built on C;
     - the PROMOTION SOURCE: W validates, its base is below G and its generation equals G — the promotion copied W into C and
       its retirement never landed; W's ledger IS C's ledger and nothing is abandoned;
     - FOREIGN: anything else — W torn; a base below G with another generation (a fence's slot write landed and the page 2
       its claim wrote did not — a power loss between the two, since a process death keeps both in order — so W is the slot
       that fence superseded, and C carries the ledger the retirement will retire); a base above G (damage).
       Nothing of W is trusted or reclaimed — when W was a rejected DESCENDANT the fence superseded, its never-committed pages
       leak, bounded by the checkpoint, like an unreadable ledger's;
  3. a DESCENDANT whose `fresh` pages all verify (R3, each against the ledger's generation) is ADOPTED — the file as the last
     completed statement left it, which is what a process death leaves (the operating environment keeps what was handed to
     it) and what a power loss leaves when every write reached the medium; a DESCENDANT with a page that fails is REJECTED
     and C is adopted — a power loss tore a page or lost a write; W's `fresh` and `released` pages were never committed and
     are reclaimable when its ledger is readable; the PROMOTION SOURCE and a FOREIGN W give C as well;
  4. a connector with a writable handle then FENCES: a promotion (R5) of the ADOPTED meta at generation
     F = G + 4 097 — above every stamp a history based on G can have issued, R2 (and above every mint a slot or page 2
     still shows, which a valid history never puts higher) — into the slot that does not hold C, with
     its claim (page 2 := the adopted meta at generation F, PROMOTING set, `committing` = C's when C is adopted and 0 when
     W is — a nonzero `committing` in a DESCENDANT W is a COMMIT's claim that never landed, and this fence unwinds it as R5's
     restart rule does; a nonzero one in C is a COMMIT whose slot landed and whose retirement did not, and this fence's
     retirement finishes it: an INPUT connector that held C in memory adopts
     the same tree from page 2 at that moment, and a later OPEN classifies that page 2 as a DESCENDANT of C with the fence
     unlanded, or as the PROMOTION SOURCE once the slot landed) and its two syncs, then the retirement statement on base F (its generation is its claim, F + 1 or above), which also moves a
     rejected DESCENDANT's `fresh` and `released` pages, and that ledger's own pages (read by the walk; no slot references
     them once the fence's slot write landed), into the FREE tree when that ledger is readable — those below C's `page count`;
     the pages that history grew are reused by the next growth (an unreadable one leaks at most
     the checkpoint's pages; the file never shrinks of its own accord anyway). After the fence both the committed meta and page 2 name the adopted
     state, every page of it is durable, and no generation the superseded history may have stamped will be stamped again. A
     fence is a promotion like any other and changes no rollback target; it is harmless when repeated. It runs through the
     store's FIRST writable handle — the OPEN that gives the store one, even when an INPUT connector of the run unit opened
     the file first. A connector with an INPUT handle adopts in memory, writes nothing, and reads through 2.2.1.7's rule,
     which keeps the adopted meta's roots until page 2 changes;
  5. then the DEAD-OWNER step of 2.2.1.10: the TRANSACTIONS tree is read and every transaction whose owner is dead is rolled
     back by a writable connector; a transaction whose owner is alive is left exactly as it stands. A COMMIT the fence
     finished (step 4) has no entry left to probe. The same step runs at the
     coherent entry of EVERY later statement through a writable handle (2.2.1.7), so an OPEN is one of its
     occasions, not the only one.
  Neither outcome is torn, because the committed tree's pages were synced before the meta that names them (R5) and nothing
  wrote them since (R1, R4), and a work tree is adopted only when every page it changed is verified present and whole.
  **R6 never runs recovery on a live file**: a live holder's statements run under the mutex and write their
  pages before their meta, so at any instant the mutex is free the work slot is a complete, present DESCENDANT; a second run
  unit's writable OPEN therefore adopts the live holder's last completed statement and fences it, which the live holder's next
  statement adopts in turn through 2.2.1.7 (page 2 changed under the mutex). There is no "under commit control, adopt
  the committed slot" branch (one that rewrites a live file's work slot from the committed one when a second run unit
  opens it), because commit control is a transaction in the TRANSACTIONS tree, not a property of the file.
  2.2.1.12's matrix has the two-run-unit OPEN as a row.
- **A statement is atomic by the same rules.** Its page writes land only on pages no slot references; the work meta is
  written LAST. A death or a host refusal part-way (a full medium, a handle the host revoked) leaves the work meta naming the
  previous statement's tree, whose pages were never touched (R1); the statement drops the cache and answers '30' (§2023:9.1.13.6
  item 1, *"A permanent error exists and no further information is available concerning the input-output operation"*), and
  §2023:9.1.13.1's permanent error is in effect from there — the behaviour the coherent entry (`KeyedConnector.Enter`) gives a
  refused page-2 read, for every connector. The generation the dead or refused statement stamped is never issued
  again: it claimed it first — in the store's memory, and on page 2 under the mutex — so this run unit's next statement
  claims above it (its CLOSE's promotion and retirement included), any other run unit's does (2.2.1.7), and
  the next OPEN fences above the whole history (R6). The same holds of every other identifier the attempt drew: a
  transaction id was DRAWN by its byte and claimed on page 2 before the attempt wrote a page, so a refused first change
  leaves `transaction mint` past it and gives the byte back (2.2.1.10), and a release ordinal, carried only
  by pages no pointer reaches, is claimed with the rest for one rule's sake. **A sync that fails** (`EIO`: the operating
  environment may have dropped the dirty pages it could not write) is not a refused page write: the statement answers '30'
  and the connector is in permanent error, but the medium's state is not known — the same as a power loss at an unknown
  instant — and R3 and R6 decide it at the next read or OPEN. Nothing the design promises across a power loss is promised
  across a failed sync, and nothing less: the file is never torn. The one sync whose failure the run unit must ANSWER for
  is a COMMIT's second (its transaction's durability is the promise the answer makes), and 2.2.1.10's UNACKNOWLEDGED-COMMIT
  rule says how: reverse under the same mutex hold, or answer unknown.
- **Why not a write-ahead log.** A log is a second file (a sidecar, which the owner decision above excludes) or a region inside this one that needs
  its own wrap-around, checkpointing and replay; shadow paging needs none of those, and its recovery reads only the pages the
  ledger names. The price is R4's growth between promotions, bounded by the checkpoint for every file — the price every
  shadow-paging store pays.

**2.2.1.7 Coherence across run units, at page granularity (the cross-run-unit protocol).** Three pieces do it:

- **The generation lives in the WORK meta** (offset 52), stamped by every statement that changed the file (one more than the
  generation it read). **A connector whose sharing mode admits ANY other run unit's connector — every mode but `SHARING WITH NO
  OTHER`** (`HostFile.AdmitsAnotherRunUnit`; the keyed connector's `StoreHandle.Coherent` is derived from it, 2.2.1.13) — runs
  every record statement, and its OPEN's adoption rule (R6), inside the store mutex (`HostRegionLocks.StoreMutexByte`,
  exclusive through a writable handle, shared through a reader's), and enters by reading page 2 — ONE page read, decoded only when its
  bytes are not those this store last read or wrote there (`PageIo.TryReadWork`); a page 2
  that does not validate under a live store is answered '30' by a writer, which cannot know what another run unit
  completed, and leaves a reader on the tree it holds, since nothing it can follow moved. The READER is the entry, not
  the store: an INPUT connector's statement entering the writable store its run unit's I-O sibling opened holds the mutex
  shared and writes nothing, so it keeps the tree it holds and answers as another run unit's reader would, and the
  sibling's next statement, an exclusive entry, answers the '30' (§2023:9.1.13.6 GR1). A page 2 the medium refuses to READ
  is '30' to either (2.2.1.16's refused READ row). *Witnessed (`StoreCoherenceTests.An_input_readers_entry_beside_its_writable_sibling_keeps_its_tree_over_a_torn_page_2` and
  `..._answers_30_to_a_refused_page_2_read`).* — and
  comparing three of its fields with THE ONES THE STORE LAST SAW THERE (at its OPEN, or at its own previous statement, which
  wrote it). **`generation`** equal: nothing moved, and the statement proceeds from the meta the store holds. Different:
  another run unit's completed statement, retirement or fence wrote page 2 under the mutex, so page 2 names a complete tree
  (R6's argument for a live file); the store ADOPTS page 2 as its meta — its roots and its ledger replace the ones in memory,
  the ledger's `released` entries being the only reusable pages now — records its generation as the last seen, and DROPS the
  run unit's page cache for the file instead of reloading anything. **`stamp mint`** above the generation last seen: a statement of another run unit claimed that generation and never completed — it died, or a host refusal answered
  it '30' — and its pages may lie on the medium under that stamp, so the store's next claim is `stamp mint` + 1; the trees did
  not move, and nothing is dropped. **PROMOTING** set: the promoter died or was refused between its claim and its
  retirement's page 2, and the statement resolves it first — completes a promotion whose slot landed, runs an unlanded
  checkpoint again, unwinds an unlanded COMMIT (R5's restart rule) — before the dead-owner step, so a COMMIT's fate is
  settled before its transaction is probed. ⛔ Only an EXCLUSIVE entry resolves it: an INPUT connector of a run unit whose
  writable sibling opened the store enters that writable store under its own SHARED hold (a read-only handle cannot hold
  the mutex exclusive), adopts page 2 as a writer does, and leaves the flag to the next exclusive entry or the CLOSE
  (`PagedFile.Enter(exclusive)`), since two run units' readers resolving it under shared holds would claim from the same
  mints and write the same slot and page 2 interleaved, breaking R1.
  Then a statement that CHANGES the file CLAIMS, in the
  store's memory first and then on page 2: it writes page 2 once more with `stamp mint` = its generation and `transaction
  mint` and `release mint` advanced past every id and ordinal it will mint (a first change under commit control has
  already DRAWN its id by taking the id's byte, 2.2.1.10), the roots, base and `generation` unchanged (page 2 still names
  the last completed statement's tree), before its first page write; a READ claims nothing, since it stamps nothing. The
  store's next claim is one above the highest of the generation last seen, page 2's `stamp mint` and ITS OWN LAST CLAIM,
  which a refused statement leaves in memory; every page 2 the store writes — a completion, a promotion's
  claim, a retirement — is written from that memory, mints included. The meta
  the store holds is R6's choice at OPEN — which, for an INPUT connector that opened a crashed file, is the COMMITTED meta
  while page 2 still holds the rejected or foreign slot — and page 2 only from the moment page 2's `generation` changes
  (comparing page 2's generation with the adopted meta's instead would make an INPUT reader of a crashed
  file abandon the committed tree at its first statement and walk the tree R6 had just rejected, down to the torn page
  and a '30' on a file its OPEN had accepted); an INPUT connector ignores the mint and the flag, which concern writers only.
  **The DEAD-OWNER step** (2.2.1.10) runs at this entry too, through a writable handle: every transaction of the TRANSACTIONS
  tree whose liveness byte is free is rolled back before the statement proceeds; and the statement's own lock
  tests read the HOLDINGS tree, where a holding whose owner died AFTER this entry's probe is rolled back at the test itself,
  so the entry's probe need not be the last word. The statement then reads the pages it touches: O(log n),
  the same count as an unshared statement plus the one meta read. The record statement's own page statement writes its
  dirty pages and the work meta before the mutex is given back, so the statement is one step to every other run
  unit: each WRITE, REWRITE or DELETE is ONE statement of the page layer — the tree edited in memory, `PagedFile.Begin`
  sized to exactly the pages the edit writes, the flush, page 2 last (`RelativeStore.Change`) — run inside
  the registry's statement and so inside the mutex, so the statement's end has nothing left to write (`StoreStatement`
  carries no completion step). *The verb knows its pages and its status ('24' for the boundary, '30' for a refusal) at the
  write, and answering them there keeps one terminal per verb.* A CLOSE PROMOTES only when its store completed a
  statement since its last promotion (its OPEN's fence included) and otherwise only syncs, so a connector that changed
  nothing never fails its CLOSE over a page 2 another run unit's death left torn. *Why not
  only the ALL OTHER writer:* the INPUT reader Table 19 admits beside a `SHARING WITH READ ONLY` writer (§2023:9.1.15 GR2,
  *"restricts concurrent access to a physical file through file connectors other than this one, to input mode"*; the
  table's `SHARING WITH ALL OTHER` / `INPUT` request against an existing `sharing with read only` / `I-O` is *Normal open*)
  must find in the file every record that writer's WRITE released at the statement (§2023:14.9.51.4 GR12), and an engine that writes at
  every statement must put that writer's statements under the mutex, or the reader meets a half-written path. One
  condition, one path.
- **A `SHARING WITH NO OTHER` connector** (Table 19 refuses every other opener in every run unit) runs the same
  statement path with no mutex and no generation read, and its claim is the store's memory alone: no other run unit can
  continue its history, so its only continuers are this run unit's own next statement — which claims above the memory's
  record of a refused statement's claim, its CLOSE's promotion and retirement included — and the next OPEN, whose fence
  lies above every stamp it issued. *One claim rule holds for every mode, with the memory as its carrier where no other run unit reads. A connector is not exempt
  from the claim because no OTHER run unit continues its history: the SAME connector does, through CLOSE — the technique that
  ends §2023:9.1.13.1's permanent error (DOC-A.1-105) — which promotes and retires. The retirement at `generation` + 1
  re-stamps the lowest FREE page the refused statement stamped with that generation, and a power loss that kept the
  retirement's page 2 and lost its write of that page would pass R3 with the refused statement's content. The page-2 write is kept for the
  modes with a reader.* Dirty pages are written at the end of each statement all the same (the bar: *the file is in the
  state after its last completed statement*), and the cache is never dropped. There is ONE statement path.
- **Within a run unit** the table of OPEN STORES per physical file is `StoreTable`: one store — the handle's page I/O, the page cache, the ledger and the trees —
  attached by every connector of the run unit over that path (`Attach`, `AttachCreated` with its refusal, `Detach`
  on the last CLOSE), so a sibling's change is visible instantly because there is one cache and one set of trees.
  **A path names a physical file only at the instant it is asked.** Each entry also remembers the host's
  identity of the file its store was opened on (`HostFile.IdentityOf` of the attaching handle: `st_dev`/`st_ino` from
  `statx` on Linux, the volume serial number and the 128-bit file id of `FILE_ID_INFO` on Windows; `IO/Host/HostFileIdentity.cs`,
  the runtime's one `statx` binding), and a connector attaching through a handle on ANOTHER file at the path — the first one
  removed or renamed away and another made there outside the run unit, which Linux permits under an open handle — gets a store
  of its own: the path's entry becomes the new file's, the old store stays its connectors' alone, and `Detach` is by store, so
  their CLOSEs leave the new entry alone. COMMIT and ROLLBACK tell a file's transaction by its store, never its path
  (`TransactionCoordinator.TransactionHolders`), so both files' transactions are reached. Where either identity is unknown (a host this
  binding was not written for, such as macOS; a file system with no file ids; a store opened with no file), the path
  decides. **The Table 19 arbitration and the record-lock table (`PhysicalFileTable`) are keyed by the physical file too**: a `State` knows the identity of the file it stands for (`State.Identity`, learned from the first connector handle opened
  on it, `PhysicalFileTable.Learn`) and `PhysicalFileTable.For(path, HostFile.IdentityAt(path))`, asked at the arbitration of every
  OPEN before the handle exists, finds the state BY THAT IDENTITY, whatever the file is named: a file made at the path after the
  first was removed or renamed away has a state of its own (none of the first file's Table 19 entries, file locks or record locks),
  and the first file reached under its new name meets them all. A path finds a state only while the file is absent (the state an
  OPEN OUTPUT or an OPTIONAL creation gets, which learns its file once the handle exists) or where the host cannot tell files
  apart. A host may give the number of a removed file to the next file made (Linux ext4 does, at once), so a state no
  connector has open yields its identity when the OPEN that made a file learns the same one (`Learn`; a state a connector has
  open keeps it, its handle keeps its file alive): the connector that made the file and every later OPEN or DELETE FILE of the
  path then meet one state. A connector's record statements use the state its last OPEN arbitrated (`FileConnector.Physical`, never a path
  lookup), so a file replaced under an open connector keeps its own locks; the run unit's record-lock ceiling (§2023:12.4.5.9.4 GR7) counts
  every state. Witnesses: `PhysicalFileTableIdentityTests` (every host) and `CommitRollbackRuntimeReplacedFileTests.Two_connectors_on_a_path_whose_file_was_replaced_meet_none_of_each_others_locks` (Linux).
  *As built:* the entry is a `KeyedStore` (`IO/KeyedStore.cs`), a `RelativeStore` or an
  `IndexedStore` — the run unit's page I/O (`Store.RunUnitPageMedium`: the attached connectors' own handles, each its §2023:9.1.15 file lock, a
  writable one used whenever one is attached, so no second handle is ever taken), one `PagedFile` (the pages, the page cache
  `Store.PageCache`, the ledger, the counters) and the record trees. A
  store opened through no writable handle is opened again — and so FENCED — when a writable sibling attaches, and opened
  again as a reader's (R6 in memory) when its last writable connector detaches, so no reader's statement writes through
  a handle that cannot. A read refused in that re-adoption answers the detaching connector's CLOSE '30' (2.2.1.16's
  refused READ row) and leaves the store on the writable meta it holds — the last completed statement's trees, which the
  readers' shared entries read and never write — with its fence OWED (`KeyedStore`'s `_fenceOwed`): the run unit's next
  writable OPEN opens the store again, and so fences, instead of taking it as a live writable store. *Witnessed (a CLOSE that answers '00' with the fence owed would let the next OPEN I-O skip it, so a run unit that died over the
  file in between would leave its torn page 2 to that writer's statements, '30';
  `StoreCoherenceTests.A_refused_re_adoption_at_the_writers_close_is_30_and_the_next_writable_open_fences`).*
- **Published record locks**: 2.2.1.8.

**2.2.1.8 Where the locks live.** In the region map of `HostRegionLocks` — the five Table 19 column
bytes at 2^62, the store mutex at 2^62 + 0x100, the lock-presence byte at 2^62 + 0x101, a sequential file's entry mutex at
2^62 + 0x102 (2.2.2.4; `HostRegionLocks.EntryMutexByte`, a byte of the mutex's own lock file), the hashed record region at 2^62 + 2^60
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
number × 2^32), the OWED-WRITES range at base + 5 × 2^32 (`OwedWritesRangeStart`), a range that nothing takes at base + 6 × 2^32 (`UnusedRangeStart`), and the two ranges of the claims on the end of a sequential file from base + 7 × 2^32 (`EndClaimsStart`, 2.2.2.3),** each published as one random exclusive byte of
its range through the holder's own read handle (`HandleColumnLockHost`; the owed-writes byte only by an INPUT opener that holds a handle open
for writing, 2.2.1.10 As built (3)). **For the sequential organization (2.2.2.4), the ENTRY MUTEX byte, `EntryMutexByte` at 2^62 + 0x102, of a lock file in the lock directory (`EntryMutex`)** — so it exists whether or not the physical file does, which a byte of the file's region cannot (a DELETE FILE removes the file; a creation precedes it); for the same reason a sequential transaction's liveness is its holder file `txn-<id>.live`, not a byte of the file's region, and `OwnerLivenessByte` stays the keyed engine's. `PhysicalFileTable` (the run
unit's lock table, `LockRecord`/`HolderOf`/`Unlock`, the ceilings 54 and 53), the presence-byte shortcut, the publish-then-test
discipline for a reader on Linux, `RetryAttempt.HolderOutsideRunUnit` and the wait outside the mutex (`WaitOutsideStatement`)
have their witnesses (`StoreCoherenceTests` holds the adoption cases of 2.2.1.7 and 2.2.1.12, and `ReadOnlyKeyedWriterStoreMutexTests` the rule that a
`SHARING WITH READ ONLY` or `ALL OTHER` writer makes every page write of a statement, the tree pages and page 2, inside the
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
an escaping exception: a changing statement takes its RESERVATION before its claim, so one whose growth would pass 2^32 pages
(`PagedFile.FormatPages`) claims and writes nothing; and the production medium reports the host's "the file cannot grow
further" as `MediumSizeLimitException` (`HandlePageMedium.Write`, asked of `HostFaultClassifier.IsFileSizeLimit` — the narrower half of
the sequential boundary's `HostFaultClassifier.IsMediumBoundary`, the one place both read the host's codes), which a changing statement's
refused write answers as the boundary while every other refusal stays '30'. The page layer does not know which statement it
serves, so the CONNECTOR answers the boundary by the statement: a WRITE or REWRITE '24' with the invalid key condition, and a DELETE that meets it answers §2023:9.1.13.6 GR1's '30' with no invalid key condition — item 4's '24' is an attempt to WRITE outside the boundaries, and §2023:14.9.10.4 GR3 and GR4 give a DELETE the invalid key condition only when the file does not contain the record. A promotion, a CLOSE and an OPEN have no '24': at
either boundary they answer '30'. The mapping is written once for both organizations, `KeyedConnector.RecordWriteFailed`
(a record WRITE or REWRITE) beside `KeyedConnector.Failed` (every other statement). *The two arms of the boundary:* a changing statement and a retirement reserve the same
BOUND (R2: `Ledger.WriteBound`, an upper bound of the ledger pages the write takes, a few pages even for an empty ledger),
and the format's last page treats it differently. A statement's boundary is its RESERVATION (`BoundaryAt.Reservation`): a
bound that would grow the file past 2^32 pages is refused before the claim, the implementor's definition of the
externally-defined boundary §2023:9.1.13.5 GR4 leaves to it, so a WRITE a few pages short of the end may answer '24' although
it would have fitted. A RETIREMENT (an `OPEN I-O` fence, a promotion at a CLOSE, at the generation ceiling or at the ledger
checkpoint) has no '24' and its claim is already taken, so its boundary is the PAGE (`BoundaryAt.Take`): the pages of its
reservation past the format's last are `PageOrigin.Beyond`, carry no page number, and the retirement is refused ('30', the
store as the previous statement left it) only if it WRITES one of them. A fence that writes no page past the page count,
or no more pages than the format has left, therefore completes at the format's last page (measured: the
`PagedFileBoundaryTests` fence cases; `IndexedEnginePermanentErrorWitnessTests.BoundaryFile` opens I-O at 2^32 recorded
pages), and one that writes one more answers '30' while `OPEN INPUT` still reads the file (`KeyedFenceBoundaryTests`, the
`FenceRefused` program cases). A retirement that must write a page past the format's last is refused
whatever promotion it serves, and the store is then the previous statement's. Through statements that is met at the
OPEN's fence (a never-closed store whose adopted state owes a ledger page the format has no room for), while a CLOSE
behind statements completes: each statement leaves its retirement the pages it released, and no bound-sized
reservation refuses it (measured: `PagedFileBoundaryTests`' close cases, a CLOSE behind the one statement
that fits at every headroom and a CLOSE after statements spent every FREE page; no headroom made a CLOSE answer '30').
A CLOSE whose page write the host refuses answers '30' (`KeyedClosePermanentErrorWitnessTests`).
`RelativeConnector.HighestRelativeRecordNumber` is not the format's limit: the
table of extents would hold numbers of 63 bits, but the number is the §2023:12.4.5.13 key item's domain, a determination apart from the
format. The meta page's kind and key descriptors are the file's §2023:9.1.6 fixed
file attributes (*"A physical file has several attributes that apply to the file at the time it is created and cannot be changed
throughout the lifetime of the file"*), read by `FixedAttributeConflict` from the committed meta through `HostFile.OpenAuxiliary`,
and `SequentialConnector` asks the same reader whether the file is a keyed store: an OPEN I-O or EXTEND of one through a
sequential description is the conflict '39', an OPEN INPUT is not validated.

**2.2.1.10 APPLY COMMIT, COMMIT and ROLLBACK: per-run-unit transactions on the ledger.** The facility is built on the
engine: the runtime half and the compiler
half (the clause accepted at bind). With no active APPLY COMMIT clause in the run unit, COMMIT and ROLLBACK still
have the effect of a CONTINUE statement (§2023:14.9.7.4 GR1 / §2023:14.9.36.4 GR1; `conformance:cases/14.9.7-COMMIT/pb137_commit_inert`).

- **The scope the standard requires.** §2023:14.9.7.1: the COMMIT statement *"makes permanent all
  changes to all files subject to active APPLY COMMIT clauses in the run unit"*; §2023:14.9.36.4 GR3: ROLLBACK restores those files
  *"to the state they were in at the execution of the last COMMIT statement or the start of the run unit if no COMMIT
  statements had previously been executed"*. Read alone, "the state they were in" could mean the whole file; the clauses
  around it settle that it means the run unit's own changes. §2023:9.1.17 defines the unit of work the facility protects as one
  whose *"files and data are protected from the activity of other run units that wish to access any of the same records and
  data"* — the same RECORDS, through record locks (§2023:9.1.16's implicit multiple-record locking), which is how Annex D.2.5
  describes concurrent run units with their own units of work on one file and names the one leak: *"in the event of a
  rollback, that record would then be inconsistent with what was used by the other run unit"* — the record this run unit
  changed, not the other run unit's work. A ROLLBACK that discarded another run unit's completed statements, or a COMMIT that
  made another run unit's uncommitted changes permanent so its later ROLLBACK could not restore them, would contradict all
  three. Where the words leave latitude, the surveyed implementations were read: GnuCOBOL 3.2's
  `cob_commit` and `cob_rollback` (`libcob/fileio.c` 6861-6883) only call `cob_file_unlock` on every open file — no file state
  is committed or restored, so GnuCOBOL has nothing on scope; Micro Focus (Fileshare, "Database Integrity" and "The COMMIT
  Statement", microfocus.com/documentation/reuze/60d/{fsdbse,lhpdf808}.htm) scopes a transaction to the
  program's own updates — it starts at that program's first WRITE, REWRITE or DELETE after OPEN, COMMIT or ROLLBACK, a
  ROLLBACK returns the files "to the state they were in before the transaction started", every record a transaction updates
  is locked until its COMMIT or ROLLBACK, and the server rolls back the pending transaction of a client that dies or times
  out; IBM has no COBOL verb (CICS SYNCPOINT and DFSMStvs commit a unit of recovery, likewise the task's own updates). So the
  scope is the RUN UNIT's changes through connectors under its active APPLY COMMIT clauses, and nothing else is touched.
- **A TRANSACTION is one run unit's open unit of work on one physical file.** It begins at the first WRITE, REWRITE or DELETE
  the run unit executes through a connector under commit control on that file (a read-only run unit has nothing to undo and no
  entry), DRAWS its id — the lowest value from page 2's `transaction mint` whose liveness byte (2.2.1.8) it can take
  exclusively through that connector's handle; a held byte is a live transaction's or a refused attempt's and is skipped —
  CLAIMS it (`transaction mint` := id + 1, in the store's memory and, under the mutex, on page 2 before any page write;
  2.2.1.7), and is an entry of the TRANSACTIONS tree: id → the POINTER to its UNDO tree. A first change refused after the
  byte was taken gives the byte back when it answers '30', since no entry carries the id; a death frees it. *Drawing the id by the byte and claiming it before the first page write make the id, like the generation, an identifier issued once
  per history whatever the attempt's fate: minting it from page 2 and advancing the mint only with the completion would let a first change
  refused part-way leave a live run unit in permanent error holding byte t while page 2 still offered t, and the next first change
  of any run unit would mint t and meet a held byte — refused with no status, or a deadlock on the mutex if the take waited.* The UNDO tree is keyed (kind, identity) — the key the HOLDINGS tree uses —
  and holds under R, a record identity (the prime key bytes, or the 8-byte relative record number), the record's
  BEFORE-IMAGE as of the run unit's last COMMIT (or the start of the run unit): the whole frame, ordinal vector included,
  or an ABSENT marker for a record the transaction created; and under V, a unique alternate key value (the key's index and
  the value's channel bytes) the transaction's changes freed, nothing but the entry. Every WRITE, REWRITE and DELETE
  through a connector under commit control inserts the before-image under the record's identity unless an entry already
  exists (the first image is the one to restore; later changes to the same record do not replace it) and a V entry for
  every unique value it frees. The UNDO tree is written by the same statement that changes the record, under R1-R3, so it
  is exactly as crash-consistent as the data: a statement that completed has its before-image; one that did not has
  neither its change nor its image. **Its HOLDINGS are in the file too**: the HOLDINGS tree — ONE tree per
  file, the same engine, its root in the meta page — maps (kind, identity) → transaction id, R and V as above, and the
  statement that changes the record writes the record's holding and every value its change frees in the same statement as
  the change and the UNDO entries. **The two trees carry the same keys: the HOLDINGS tree is the file's INDEX, by identity,
  of every open transaction's UNDO entries, and a transaction's UNDO tree is ITS OWN LIST of its holdings** — after every
  statement the HOLDINGS tree's key set equals the union of the UNDO trees' key sets (checked in 2.2.1.12), because one
  statement writes both and only the statement that retires or rolls back a transaction removes either. So a transaction's
  holdings are exactly the identities its rollback restores or re-inserts, they are visible to every statement under the
  mutex the moment the change is, they outlive the owner's handle, and COMMIT's retirement, ROLLBACK and the dead-owner
  rollback enumerate them by one walk of the UNDO tree they already read, at u + its leaves. *The HOLDINGS tree is keyed by identity only — no index by transaction — so every holding is also recorded in the owner's
  UNDO tree, through which COMMIT and ROLLBACK find a transaction's holdings. A value freed by a LATER change of the same
  record (REWRITE K1's unique key X → Y, then Y → Z: the before-image holds X, the record Z, the holding V:Y) and a value
  freed by a DELETE of a record the transaction WROTE (before-image ABSENT) are in no before-image, so without this they would leak past
  COMMIT and ROLLBACK; a later WRITE with Y would meet the leaked holding, find its owner's byte free, roll back a transaction
  with no entry — nothing — and meet the holding again, without end. Recording every holding in the owner's UNDO tree is the
  cheaper of the two shapes (the other, a HOLDINGS tree keyed (transaction, kind, identity) with a second index for the lock
  test, path-copies two trees per change) and the one that makes the next kind of holding automatic: whatever a statement
  adds to the HOLDINGS tree it adds to the UNDO tree in the same breath, so the two stay equal.*
- **COMMIT** (§2023:14.9.7.4 GR3: *"The execution of the COMMIT statement permanently applies any changes made to the files specified
  in all the active APPLY COMMIT clauses and releases all record locks associated with those files."*) = for every physical file
  on which this run unit has a transaction: a promotion (R5) whose claim carries `committing` = the transaction's id and whose
  RETIREMENT removes the transaction's entry and its holdings and releases its UNDO tree's pages; then the liveness byte is
  given back; then `RecordLockTable.ReleaseAll` for each connector under commit control (§2023:9.1.16: *"A COMMIT
  statement releases all record locks for files subject to commit and rollback"*); GR4's file locks of files closed and not
  reopened since are released here too, which means a CLOSE of a connector under commit control KEEPS its handle (§2023:9.1.15:
  *"the file lock is removed by the COMMIT statement"*) until the next COMMIT or ROLLBACK. **The COMMIT is decided by the
  promotion's one durable write, the slot write and the sync after it, and it is ANSWERED only by that sync.** Three
  regions, each with its rule (the third is decided here, never left to R6's restart rule, which would give the slot write two
  fates — the owner told '30', its unconditional ROLLBACK restoring nothing, because the ROLLBACK's own entry, or any other
  connector's, had meanwhile completed the landed COMMIT by the restart rule):
  **(1) Refused BEFORE the slot write** — the claim, sync 1, or the slot write itself refused by the host: the slot carries
  nothing and the transaction is exactly as it was — the claim is unwound by R5's restart rule, at the next entry of any
  connector, this run unit's ROLLBACK included — the COMMIT is unsuccessful, which for a file under an active APPLY COMMIT
  is §2023:14.6.13.1.3 GR8's fatal condition, *"a ROLLBACK statement is executed unconditionally"*, and that ROLLBACK
  restores from the intact UNDO tree; every state the medium can later show agrees, since every durable slot carries the
  entry and the fence rolls it back. **(2) The slot write handed to the operating environment and sync 2 LANDED:**
  committed, whatever becomes of the retirement — a dead or refused retirement is completed by the next entry, whose
  restart finds the slot landed and removes the entry `committing` names; a power loss that loses it leaves the PROMOTION
  SOURCE, and R6's fence retires it — and the COMMIT answers success. **(3) The slot write handed to the operating
  environment and sync 2 REFUSED — the UNACKNOWLEDGED COMMIT.** Every live run unit now reads that slot as C (the
  operating environment keeps what it was handed, and every process reads through it) while the medium holds it or not.
  The owner cannot take the write back, and no answer but "not committed" can be made true for both of the medium's
  futures, so the COMMIT makes that answer true before it gives it, under the exclusive mutex it has held since its claim:
  it REVERSES. The reversal is the promotion's RETIREMENT run as the ROLLBACK of t — one statement, claimed above the
  COMMIT's generation, that does what every retirement does (page 2 onto the new base, the COMMIT's slot generation; the
  promoted ledger retired; PROMOTING clear; `committing` 0) and, in place of removing t's entry, re-applies every
  before-image of t's UNDO tree and removes the entry and its holdings (the ROLLBACK statement below, whose material is
  intact because no retirement ran; the UNDO pages, referenced by the slot, are `freed`, R4) — so page 2 is a DESCENDANT
  of the COMMIT's slot holding the records as at the previous COMMIT, which is what R6 adopts and every live entry
  follows — and then an ordinary promotion of that page 2 (R5: the claim, sync 1, both slots read, the slot that does not
  hold C — the pre-COMMIT slot, since the COMMIT's slot now holds the higher generation — sync 2, its retirement). When
  that promotion's syncs land, every future reads the rollback: both slots durable with the reversal's the higher; the
  COMMIT's slot lost and the reversal's landed; or both lost — the pre-COMMIT slot with t's entry, which the fence rolls
  back. The COMMIT then answers unsuccessful, and item 8's unconditional ROLLBACK finds no transaction on this file — as
  it does after a refused first change (2.2.1.16) — and rolls back the run unit's other files. *Why the reversal is the
  COMMIT's own and runs inside its mutex hold:* a refused promotion otherwise releases the mutex with the flag set, and the
  next entry of ANY connector completes a landed promotion from the slots alone — it cannot tell a refused sync 2
  (unacknowledged) from a refused retirement (acknowledged, success already answered), and only the owner knows which;
  left to the owner's ROLLBACK, another run unit's entry between the COMMIT and the ROLLBACK completes the retirement and
  the ROLLBACK restores nothing (the finding's scenario). Inside the hold no other entry sees the unacknowledged slot.
  **When the reversal itself is refused** — one of its page writes, or a sync of its promotion — the medium is refusing
  after it accepted a COMMIT's slot write, and t's fate ON THE MEDIUM is UNKNOWN: committed if the COMMIT's slot is the
  highest valid durable slot, rolled back otherwise. The store MARKS the file UNACKNOWLEDGED (in the run unit's memory),
  the COMMIT answers unsuccessful, and the file is in §2023:9.1.13.1's permanent error; the only statements this run unit then
  executes on it are item 8's unconditional ROLLBACK and, when that is unsuccessful, the termination path's file-only
  rollback (§2023:14.6.12), and each runs, under the mutex: if page 2 still carries t's entry under the flag, the reversal again;
  then a promotion of page 2 as it stands (harmless when repeated); and it answers by that promotion's sync — success
  clears the mark, since the durable committed meta now descends from the reversed state; a refused sync is '30'. A
  ROLLBACK that finds t's entry gone from page 2 without this run unit having rolled it back answers '30' too: another
  connector's entry completed the landed COMMIT in the operating environment while the owner could not reverse it, and
  the medium decides its durability. The program is thereby told, truthfully, that neither its COMMIT nor its ROLLBACK
  was acknowledged, and R6 settles the medium's state at the next OPEN as it settles every power loss (a landed COMMIT
  slot is finished; anything else rolled back). A medium that refuses every sync after accepting a slot write is the one
  case no design can answer consistently with the medium, and this one answers it as unknown rather than as either
  outcome. **What the program is told.** The standard gives COMMIT and ROLLBACK no I-O status — §2023:9.1.13.1 sets it *"during
  the execution of a CLOSE, DELETE, OPEN, READ, REWRITE, START, UNLOCK or WRITE statement"* — and no exception condition
  for a commit the medium refuses (§2023:14.9.7.4 GR2's EC-FLOW-COMMIT is for a COMMIT *"under the control of a recursive
  runtime element or a file SORT or MERGE statement"*), so what a refused COMMIT raises is the implementor's. GnuCOBOL 3.2
  has nothing (`cob_commit` unlocks and cannot fail); Micro Focus Fileshare ("Database Integrity",
  microfocus.com/documentation/reuze/60d/fsdbse.htm): *"you cannot check the status of the COMMIT or
  ROLLBACK operation using the file status of any one data file"*, the program calls `fs_status` after the verb and *"A
  non-zero value returned in t-status indicates that the COMMIT or ROLLBACK operation failed"*; whether a failed COMMIT
  is rolled back, and whether a multi-file COMMIT is all or nothing, the page does not say. The determination (the commit row in `docs/CONFORMANCE.md`): a COMMIT or ROLLBACK the medium refuses raises the fatal EC-I-O-PERMANENT-ERROR
  for the file whose promotion or statement was refused, with '30' in that file's status item and the file in permanent
  error — exactly the condition item 8 names, *"a fatal exception condition for a file subject to an active APPLY COMMIT
  clause"*, so its unconditional ROLLBACK follows by the standard's own rule. **A COMMIT of several files is all or
  nothing:** every file is prepared first, which makes its changes durable without applying them, then one durable write decides for all of them, and then each file gets its changes. A refusal
  before the decision leaves every file at the previous COMMIT once item 8's ROLLBACK has run; after it the transaction is committed, and a file that cannot be given its changes at once is
  owed them (`TransactionCoordinator`, `RunUnitCommit`). A run unit that dies in between leaves the decision, or its absence, for whoever comes to one of the files next. The files are
  taken in the order in which they became the transaction's, whoever holds it (a live connector, or the state that a CLOSE under commit control kept).
  The standard does not say what a COMMIT that fails part way leaves; all or nothing is the owner's decision (kb/Work PB3454). *A decision that is reported once must be
  made by one durable write, so the slot write carries it: a COMMIT that ran a removal statement first and promoted second would
  report failure after a landed removal (a medium that refuses an in-place write, or a revoked handle) with the transaction
  already gone, and the fatal path's ROLLBACK would restore nothing; the reverse order would report success with the removal
  unsynced, which a power loss undoes.* The promotion also makes any OTHER run unit's
  uncommitted changes on that file durable on the medium — harmlessly, because that run unit's UNDO tree is on the medium with
  them, and its ROLLBACK or its death restores them from it (the case: B under APPLY COMMIT writes K2, A
  COMMITs, B's later ROLLBACK still restores the state at B's last COMMIT).
- **ROLLBACK** (§2023:14.9.36.4 GR3) = for every physical file on which this run unit has a transaction: ONE statement (one
  generation, atomic under 2.2.1.6) that walks the UNDO tree once and re-applies every R before-image — a frame is written
  back under its identity with its OLD ordinals (the alternate trees' composite entries are rebuilt from the frame's
  ordinal vector, so the duplicate order of §2023:14.9.35.4 GR24 is the one at the last COMMIT; the release mint only ever
  grows), an ABSENT marker deletes the record — and removes from the HOLDINGS tree every key the walk met, R and V alike,
  and the transaction's entry; then the region's record locks (its READ locks) are
  released (§2023:9.1.16: *"A ROLLBACK statement releases all record locks for files subject to commit and rollback"*), the kept
  handles of connectors closed since the last COMMIT are released, and the §2023:9.1.15 last sentence's case (a file not open at
  the previous commit and opened since) releases its file lock. No other connector can have changed a record the rollback
  restores, or taken a unique key value it re-inserts: each is a holding in the file (the next two bullets), and a holding is
  passed by no writer while its owner lives ('51') and by none after the owner's death without this rollback having run
  first, at that writer's own lock test or at its entry (the lock-test bullet) — and an INPUT
  connector cannot change one. The rollback (`KeyedStore.RollBack`) therefore runs no uniqueness check and no lock test of its own, and a momentary
  double entry under a unique key inside the one statement (K1 restored under X before the transaction's own K2 with X is
  removed) is invisible, since the statement is atomic. A ROLLBACK needs no promotion: if its
  statement is lost to a power loss, the committed state still carries the transaction and the next writable statement or
  OPEN rolls it back again; the operation is idempotent. The one exception is a ROLLBACK on a file marked UNACKNOWLEDGED
  (the COMMIT bullet, region 3): there the committed meta the operating environment holds may be a COMMIT's slot naming t,
  which the fence would finish rather than roll back, so that ROLLBACK promotes the reversed state and answers by its sync.
- **Every record a transaction changes is locked by the connector that changed it, read or not, until COMMIT, ROLLBACK or
  termination** §2023:9.1.16 makes commit control *"an implicit LOCK MODE IS AUTOMATIC WITH
  LOCK ON MULTIPLE RECORDS"* whose locks only COMMIT and ROLLBACK release; §2023:12.4.5.9.4 GR4 locks on READ (*"Records are
  locked when any READ statement is executed"*); §2023:14.9.51.4 GR11 sets the lock at a WRITE when *"the WITH LOCK phrase is
  specified or implied"* and names no implier, so what implies it is the implementor's; §2023:14.9.10.4 GR7 releases a deleted
  record's lock only *"if record locks are in effect and the file is not subject to an active APPLY COMMIT clause"* — under an
  active APPLY COMMIT the release does not apply, and a lock kept on a DELETED record can only exist to hold its identity for
  the rollback (the clause's one NOTE, under rule 15 after FORMAT 2 DELETE FILE — *"For file connectors subject to APPLY
  COMMIT clauses, while those APPLY COMMIT clauses remain active, then file and record locking persists"* — says the same of
  the posture in general and continues about deleting FILES; the
  deleted-record conclusion rests on GR7's own carve-out, §2023:9.1.16 and D.2.5, not on that NOTE); §2023:9.1.17's unit of work is *"protected from the activity of other run units that wish to
  access any of the same records and data"*; and Annex D.2.5 says *"It is possible for another run unit to read a record
  written or updated by the current run unit"* only with IGNORING LOCK — a written record is a locked record — and that *"As
  locks on records are not released until there is a commit or a rollback, other run units may not prevent the current run
  unit from doing what it needs to do with them in the course of a rollback or commit"*. Table A.1's "WRITE, automatic: no
  lock" governs the non-commit case by its own preamble. *D.2.5's inconsistency is a record another run unit READ ignoring the lock, not one it changed; a ROLLBACK must never restore a
  before-image over another run unit's completed WRITE of the same key.* Where
  the words leave the implier open, the precedence of CLAUDE.md rule 1: GnuCOBOL 3.2 has no commit control (`cob_commit` and
  `cob_rollback` unlock, `indexed_write` locks only on `COB_WRITE_LOCK`, `libcob/fileio.c` 3811-3818, 6866-6883) — nothing;
  Micro Focus Fileshare locks every record a transaction updates until its COMMIT or ROLLBACK (the survey above). So: commit
  control IMPLIES WITH LOCK for WRITE (GR11); REWRITE and DELETE lock the record they change whether or not a READ locked it
  first; and these locks are the transaction's HOLDINGS, pages of the file, not bytes of the region: the statement that
  changes the record writes (R, the record's identity: prime key bytes or relative record number) → its transaction id into
  the HOLDINGS tree, in the same statement as the change and the before-image, and the entry stays after a DELETE's record
  is gone, so another connector's WRITE of a record with that identity answers '51'. *The locks are not published in the region, where the operating environment releases them with a dead owner's handle: a writer
  whose entry had probed the owner alive, and whose own lock tests came after, would find the record free when the owner was
  killed between the two, change it, and the next entry's rollback would restore the before-image over its completed statement.
  No probe closes a window between itself and a test of a different lock. A holding in the file does, because the test and
  the holding are the same page, read under the mutex, and the only fact about another process the test consults is one
  byte, probed at the test itself (the lock-test bullet).* The WRITE statement gains the lock test REWRITE and DELETE
  already have, placed where DOC-A.1-104 places theirs: after the invalid-key conditions, which ignore locks (§2023:14.9.51.4
  GR33, GR42), and before the record is touched; the RETRY phrase applies (GR16: *"for the case where resources needed to
  write a record are locked by another run unit"*). The connector's own re-lock is idempotent (GR8).
- **A unique alternate key value a transaction's change frees is held too**. A REWRITE that changes a key
  declared without DUPLICATES from X to Y, and a DELETE of a record whose such key is X, hold the VALUE X — a HOLDINGS entry
  of kind V: the key's index and X's channel bytes → the transaction id, and the same key in the transaction's UNDO tree
  (its own list of its holdings), both written by the same statement — until COMMIT or
  ROLLBACK (the owner's, or the one its death brings); a WRITE or REWRITE through any other connector, in this run unit or
  another, that would insert X answers '51' at the same point of its order as the record holding above (RETRY applies); the
  transaction's own connector holds it and proceeds. Without it the rollback's re-insertion of X beside a record another run
  unit wrote with X would leave two records under a unique key, a state no statement can create and every later
  alternate-key check answers wrongly against. The value holding is §2023:9.1.16's *"circumstances other
  than a locked logical record that result in the return of a locked record status"*, which the implementor may specify;
  DOC-A.1-152 names it and the deleted-identity holding. Keys WITH DUPLICATES need no holding.
- **The lock TEST, for every writer and every reader not IGNORING LOCK**. READ, WRITE, REWRITE and DELETE test
  the region (the READ locks and the explicit postures) and, when page 2's holdings root is not empty, look the
  identity up in the HOLDINGS tree — one lookup, h pages, hot — and, for a WRITE or REWRITE, each unique alternate key
  value they would insert, at DOC-A.1-104's point of their order. No entry: the identity is nobody's, and no rollback will
  ever touch it, because a rollback touches holdings only. An entry of this run unit's own transaction, through a connector
  under commit control: proceed (GR8). An entry of any other transaction — another run unit's, or this run unit's through a
  connector no APPLY COMMIT names: probe its owner's liveness byte NOW. Held: the owner lives, '51', RETRY applies. Free: the
  owner died, and the transaction is rolled back HERE — the ROLLBACK statement above, run by the testing connector under
  the mutex it holds, before its own change — and the statement's conditions are evaluated again from the invalid-key
  conditions on, against the restored state (a WRITE of an identity the rollback re-created now answers '22'; a value it
  re-inserted, '22' under that key). The result does not depend on the
  instant the death fell: before this statement's entry (the entry's step rolled it back), between the entry and the test
  (the test does), or after the test (the owner was alive at the test, so the holding was its — '51' — or the identity was
  nobody's and stays outside every rollback). The order in which the operating environment releases a dead handle's locks
  is not assumed, since the holding is a page and the byte is the one lock consulted. A READ IGNORING LOCK tests nothing
  (§2023:14.9.30.4 GR12: it ignores a LIVE owner's lock), but it reads the file after the dead-owner step of its statement's entry,
  which a reader owes as a writer does ("The dead owner's rollback is every reader's too", below). An INPUT
  connector's READ tests the region and the holdings alike (a '51' for a record a live transaction changed, as a region
  lock gives it).
- **The lock ceilings do not apply to the implicit commit posture.** DOC-A.1-154 and DOC-A.1-155 (255 per run unit and 15
  per connector, `RecordLockTable.RunUnitLockMax`/`ConnectorLockMax`, the standard's minima) stay for every explicit
  posture. One test, `RecordLockTable.ExemptFromMaxima`, asks the connector's posture and never its organization, and the run
  unit's 255 leaves the exempt locks out of its count. A connector under commit control holds one region lock per record it READ since its last COMMIT and one holding
  per record it changed, which D.2.5's deferred batch commits (*"they may be deferred by using a data-item to count the
  transactions processed"*) make unbounded by design, and §2023:12.4.5.9.4 GR7 lets the implementor set the maximum. GnuCOBOL 3.2
  imposes none of its own (one `DB_LOCK` per file, `lock_record`; no 53 or 54 anywhere). The determination: for the commit posture the maximum is the host's — a holding is a tree entry and costs a page share, a READ
  lock costs one published region byte (one `LockFileEx` range, one OFD lock, or one lock file on the lock-file host) — and
  the standard's own warning applies — *"Making the frequency of commits too low will affect the ability of other run units
  to run concurrently"*.
- **Abnormal termination** (§2023:9.1.18.5: *"When a run unit terminates abnormally, all file changes made since the previous commit
  or, if none, the beginning of the run unit are rolled back for all files for which there are active APPLY COMMIT clauses."*)
  is two mechanisms. Where the runtime still runs — a fatal exception condition (§2023:14.6.13.1.3 GR8: *"if there is a fatal
  exception condition for a file subject to an active APPLY COMMIT clause, then a ROLLBACK statement is executed
  unconditionally"*) and §2023:14.6.12's termination path (*"If commit and rollback is in effect, a rollback is executed. This
  rollback differs from user specified rollbacks in that only files and not any of the data items"* are restored) — the
  runtime element's abnormal-termination path executes the file-only ROLLBACK above before it exits (the compiler half,
  routes both). Where it does not (a kill, an out-of-memory failure, a power loss), the transaction's liveness byte, its
  READ locks are freed by the operating environment with the handle — its holdings are not, being pages — and **the DEAD-OWNER STEP**
  rolls the transaction back: at the coherent entry (2.2.1.7) of EVERY statement through a connector with a writable handle
  — a record statement's or an OPEN's (R6 step 5), in any run unit, under the mutex, whether or not other run units hold the
  file open — when page 2's transactions root is not empty, the TRANSACTIONS tree is read, each transaction of ANOTHER run
  unit has its liveness byte probed (this run unit's own are alive by construction), and every transaction whose byte is
  free is rolled back by the ROLLBACK statement above before the entering statement proceeds. The probe has THREE answers,
  read in one place (`KeyedStore.OwnerOf`, `OwnerLiveness`): free is DEAD, held is ALIVE, and a host that
  cannot carry the lock is UNKNOWABLE, which the dead-owner step and the lock test read as alive (nothing is rolled back on a
  guess). A transient host failure is never the third answer: the host asks again before it answers (`OfdRegionLocks.Classify`
  repeats an interrupted call, `EINTR`, for as long as it recurs, and a refused lock record, `ENOLCK`, up to four calls in
  all; the lock-file host's publication and observation are bounded the same way). *The step does not run only at the next writable OPEN, nor does the rollback's safety rest on the transaction's locks, which a
  dead owner does not hold: between the death and that OPEN a live writer not under commit control would change the dead
  transaction's records and take its freed unique values with no lock refusing it, and the later rollback would restore
  before-images over completed statements and re-insert unique values beside the live writer's.* What §2023:9.1.18.5 requires is the rollback; when it runs is the implementor's, and
  the precedence survey (CLAUDE.md rule 1; GnuCOBOL has no commit control) settles it: Micro Focus Fileshare keeps a dead or
  timed-out client's locks on the SERVER until it rolls that client back, and the rollback is triggered by the first
  contending access — *"the Fileshare Server checks to see how long it is since the Fileshare Client holding the record
  lock last contacted the Fileshare Server"* and, past the timeout, *"Automatically rolls back any pending transaction being
  carried out by the first Fileshare Client"*, *"Releases all the record locks held by the first Fileshare Client"* and
  *"Returns error 9/068 'record locked' to the Client trying to read the record"* (microfocus.com/documentation/reuze/60d/
  fsdbse.htm; `/t` in fscnfg.htm: *"The timeout only occurs if one Fileshare Client requests a record
  currently locked by another Fileshare Client"*); IBM converts a failed holder's active locks into RETAINED locks — *"Converts
  the active exclusive locks into retained locks"*, *"CICS returns the LOCKED condition to other tasks that request a lock"*,
  *"Preserving locks in this way also prevents other tasks from updating the records until the failure is resolved"*
  (ibm.com/support/knowledgecenter/en/SSGMCP_5.4.0/troubleshooting/dfht20d.html; the z/OS SHCDS reference,
  SSLTBW_2.1.0 idai200/da6i2273.htm: *"These locks protect uncommitted changes and are needed for eventual backout"*, and
  *"For a failed subsystem, LISTSUBSYS shows the number of retained locks"*). Both keep a dead holder's records untouchable
  until its rollback has run; neither leaves a window. This engine has no server to hold a dead run unit's locks, so the
  FILE holds them: a transaction's holdings are pages (the holdings bullets above), which no handle's closing releases —
  IBM's retained locks, kept by the medium instead of a subsystem — and a dead owner is rolled back at the first entry
  that probes it or the first lock test that meets one of its holdings, whichever comes first (Fileshare's trigger, the
  contending access, is the second). *The locks are not kept in the region resting on the entry's
  one probe, which speaks only for deaths BEFORE the entry: an owner killed between another writer's entry and that
  writer's lock tests would leave the tests passing on locks the operating environment had just released, and the next entry's
  rollback would restore before-images over a completed statement — the harm above through a window inside one statement. No
  arrangement of probes closes a window between a probe and a test of a different lock; a holding in the file does,
  because the holding is what the test reads.* The cost is one page-2 field already read, the TRANSACTIONS tree (≤ 2 hot
  pages) and one liveness probe per foreign transaction at the entry, only when a transaction exists, and the HOLDINGS
  lookup (h hot pages) at a lock test, only when a holding exists — the probe is the primitive the region's lock test
  already pays at every READ, REWRITE and DELETE. *A connector opened INPUT never reads the file as it stands, dead transaction included, between the death and the first writable
  statement (kb/Work PB4028's adjudication): D.2.5 is informative and covers a LIVE run unit's writes
  and a read WITH the ignoring lock phrase, and §2023:9.1.18.5 rolls the changes back and only THEN releases the locks, so there is
  no interval in which a reader may see them. See "The dead owner's rollback is every reader's too".*
- **The dead owner's rollback is every reader's too** (§2023:9.1.18.5: *"When a run unit terminates abnormally, all
  file changes made since the previous commit or, if none, the beginning of the run unit are rolled back for all files for which
  there are active APPLY COMMIT clauses"*, and *"In both cases all file and record locks are then released"* — the rollback
  first). A connector with no writable handle (an INPUT connector: its handle is read-only, and Linux refuses it an exclusive
  lock) cannot run the dead-owner step through its own handle, so it runs it through ANOTHER, opened for the purpose and closed
  with the step (`DeadOwnerSettle.Settle`, which `KeyedConnector.SettleDeadOwnersBeside` composes): a scratch store of the organization is adopted through a new
  read/write handle (R6 and its fence) under the exclusive store mutex taken through that handle, `RollBackDeadOwners` runs, and
  the store's CLOSE promotes. The run unit's own store is untouched: its next coherent entry reads page 2 and adopts what the
  step wrote. Two places, nothing between them: (1) **the OPEN** (`KeyedConnector.SettleDeadOwnersOfTheOpen`, after the attach
  read page 2 under the mutex): a dead owner found, the OPEN's own handle is given back first, whatever the host (a host with
  mandatory share modes would refuse the writable one beside it: INPUT's implementor default is `SHARING WITH READ ONLY`, whose
  share mode refuses every writer; the Table 19 column, the file lock between run units, stays held), the step runs, and the OPEN takes its
  handle and attaches again; a connector that holds the handle a CLOSE under commit control kept keeps it and settles beside it. A re-OPEN
  whose share mode made it give that kept handle back holds a handle of its own that a writer cannot be beside when
  its share mode excludes writers, and no other file connector has the file open (§2023:9.1.13.9 answers '61' only for another one), so it
  goes through the same give-back-and-retake as an OPEN with no kept state; the record-lock ids it carried leave the table's endpoint
  with the handle and are published through the handle that takes its place, or, when that retake is refused, through the kept handle
  `AbandonOpen` retakes. Only a kept handle given back takes that path: one still on the file
  beside the OPEN's own handle, adopted or not, is settled beside, and the store it holds is live, so no retake reads. (2) **the statement's
  coherent entry** (`KeyedConnector.Enter`), for the connectors whose share mode admits another run unit's writer
  (`BeginStatement` is inert for `SHARING WITH NO OTHER`, and a `READ ONLY` reader has no live writer beside it, so no owner can
  die after its OPEN): after page 2 is read under the SHARED mutex a dead owner is looked for (`KeyedStore.FindDeadOwner`: the
  TRANSACTIONS tree, only when page 2's root is not empty, one liveness probe per foreign transaction), the mutex is let go, the
  step runs, and the statement enters again. Every verb reaches it through its entry, so the IGNORING LOCK read, START and READ
  ADVANCING ON LOCK are covered with the plain READ. A holder met dead at the lock TEST of a reader, which died after the entry's
  probe, is refused '51' like any holding (a reader cannot roll back under a shared mutex); the RETRY wait lets go of the mutex and
  the next attempt's entry settles it. The host's refusal of the new handle (the file is read-only to this process, a handle with
  an incompatible share mode is open, the medium refuses a page) is what any host open's refusal is: '37' at an OPEN for the
  authority the process lacks (§2023:14.9.27.4 GR3), '61' for a share mode another run unit's handle refuses, '30' otherwise and at a
  statement's entry (§2023:9.1.13.6 GR1) — the reader is refused, never shown the dead change. The SEQUENTIAL organization needs no
  new step, only to ask it of every reader (2.2.2.8): its settle already writes through the entering run unit's own handle.
- **CLOSE under commit control promotes like any CLOSE** (R5) and keeps the handle.
- **As built, where the text above left the shape open.** (1) The holdings test of REWRITE and DELETE is
  made where WRITE's is, after the statement's invalid key condition ('23') and before the record is touched
  (`KeyedConnector.HoldingsGate`, asked by each organization's verb); the region test keeps its place before the verb
  (DOC-A.1-104's order). A dead owner's rollback at the test, or a RETRY wait, makes the verb evaluate its conditions again
  from the top against the file as it then stands. (2) An INPUT connector settles a dead owner at its OPEN and at its
  statements' entry (above); a holder it meets dead at the lock test, which died after the entry's probe, is refused '51'
  (`KeyedConnector.HoldingsGate`). (3) A CLOSE of a connector an active APPLY COMMIT clause names keeps its
  handle, region endpoint and store attachment — whether or not the run unit changed a record through it (§2023:9.1.15: *"The
  file lock is removed by an explicit or implicit CLOSE statement executed for that file connector, except where the file
  is subject to an active APPLY COMMIT clause."*) — in a `KeptFile`, the kept state KEYED BY THE PHYSICAL
  FILE it was kept on (the connector holds it in `KeyedConnector._kept`). The next
  COMMIT or ROLLBACK gives them back, and so does the run unit's end, after its implicit CLOSEs (§2023:9.1.18.5: *"In both cases
  all file and record locks are then released"*; `FileRegistry.CloseAll`). The connector's own re-OPEN CARRIES THEM
  ON: the attachment stays the connector's, so the run unit's store and its transaction on the file are the
  re-OPEN's, never a fresh store with no transaction; a re-OPEN that would take the same handle (the same share mode and
  write access) ADOPTS the kept one, with no instant in which the liveness byte or the file lock is free; one that takes
  another handle beside it moves the byte to the new handle inside the attach's store-mutex hold
  (`KeyedStore.HoldLivenessThrough`) and then gives the kept handle back; and where the kept handle's share mode refuses
  the new one, the kept HANDLE alone is given back first — the attachment and the transaction stay — and the byte is taken
  again through the new handle inside that hold; only a sharing refusal (`HostFaultClassifier.IsSharingRefusal`) does that, any other
  `IOException` leaves the kept handle where it is. While the run unit's transaction on the file stands and the kept handle is
  writable, the re-OPEN's handle is taken writable whatever its open mode (an INPUT re-OPEN included): it is the handle
  the COMMIT or ROLLBACK writes through; a handle the host lets hold no exclusive lock holds the byte SHARED, which
  refuses every other run unit's exclusive probe and draw alike. With no transaction standing (the connector only read)
  the re-OPEN's handle takes the access of its own open mode and no more. **THE
  OWED-WRITES POSTURE.** With the transaction standing,
  that writable handle under an INPUT re-OPEN is an INPUT opener that still owes its transaction's writes, and a host
  share mode cannot say so: on a host whose share modes are mandatory (Windows) `FileShare.Read`, the base posture of
  SHARING WITH READ ONLY (`FileLockPosture.OfSharingMode`), refuses every writer, so another run unit's OPEN that Table 19
  admits beside an INPUT opener (SHARING WITH READ ONLY on INPUT, I-O or EXTEND) would be refused '61' where the table says
  '00', until the COMMIT or ROLLBACK. The root is the posture, not the re-OPEN: the share mode of a SHARING WITH READ ONLY
  connector over-restricts there, and the lock between run units is Table 19 itself, which Windows carries as columns
  (`HandleColumnLockHost`, 2.2.1.8's byte map). So `FileConnector.Open` makes a second attempt, with
  `FileLockPosture.WhenOwedWritesAreAdmitted` (`FileShare.ReadWrite`), exactly when the first was refused by the host
  with the request's column HELD (Table 19 admitted it against every Wise Owl COBOL run unit) and another run unit's
  connector OWES WRITES: the re-OPEN INPUT of this very paragraph publishes it with its column (`FileConnector.OwesWrites`, from `KeyedConnector.WillTakeWritableHandle`: the
  OPEN is INPUT and `HandleAccess` is writable, the one expression `Lock` opens the handle by; `RunUnitFileLock.Amend`'s
  `owesWrites`), and the second attempt asks `RunUnitFileLock.AnotherOwesWrites`; every request the table refuses is still refused, by the
  columns, and a program outside the protocol that holds the file for writing still refuses the READ ONLY request, whether or
  not a reader that owes nothing is open beside it. The end-to-end witness:
  `CommitRollbackRuntimeTests.An_input_opener_that_owes_its_transactions_writes_admits_what_Table_19_admits` (both
  organizations, READ ONLY INPUT and I-O beside the re-OPENed INPUT opener, COMMIT and ROLLBACK, and the requests the
  table refuses meeting the widened connector's column). **THE SECOND ATTEMPT IS THE LAST.** A second
  attempt the host or the column refuses too ends the OPEN '61': no third attempt is made, a kept column is replaced and
  restored once per attempt (a second attempt refused at the column leaves the kept column as the first attempt's
  restore put it), and the unsuccessful OPEN leaves no column, no handle and the file as it was. Witnesses (the request
  count is read through `RunUnitFileLock.HostObserver`, which wraps the host a lock is established through):
  `CommitRollbackRuntimeTests.A_reopen_refused_on_its_second_attempt_too_keeps_what_the_close_kept_and_makes_no_third_attempt`
  (both keyed organizations: refused twice by the host's share mode, and refused at the column on the second attempt).
  The sibling attempt loop, the publication's bounded tries, answers `Unavailable` when every try collides, never a
  refusal for the failure itself;
  but a column another run unit holds and Table 19 refuses the request is a conflict the host still sees, so
  the protocol's `ColumnLockProtocol.Unpublished` tests the refused columns (the asker's own bytes left out) before it answers and
  an exhausted publication beside such a holder is `Refused`, '61'.
  `Publish` tells the two ways to fail apart (`RegionLockResult.Held`: every try collided; `Unavailable`: the handle or
  filesystem carries no byte-range lock) and only the first goes on to test the refused columns: a handle that cannot lock
  cannot test either, and is `Unavailable`, never a '61' no other connector contradicts.
  **The lock-file host answers the same two ways.** `SidecarLockFiles.Publish` answers, for a
  host that takes no lock and for twelve lost races, with the same `RegionLockResult` vocabulary
  (`Ok` with the holder, `Unavailable`: no lock here, `Held`: every try lost its race), so the lock-file host's request
  answers `Exhausted` and the protocol tests the refused columns (`ColumnLockProtocol.Unpublished`, the lock directory a user may not write takes the
  same arm) and answers `Refused` ('61') beside a holder Table 19 refuses, `Unavailable` otherwise; and
  `SidecarRegionLocks.Hold` looks at the holders after an exhausted publication, so a conflicting one is `Held` (a waiting hold
  goes on waiting for it) and not a lock this host cannot carry; a waiting hold that finds nothing in the way publishes one
  more round before it answers `Unavailable`, because the holder whose removal of the last lock file lost the races may have
  let go during the round. The lost races are driven through `SidecarLockFiles.RaceInjector`, the seam beside
  `PauseObserver`.
  A re-OPEN that fails leaves what the CLOSE kept as it was
  (§2023:14.9.27.4 GR25): a kept handle the re-OPEN adopted is given back to the kept state (`AbandonOpen`), and one it gave away
  to try a share mode it refused is taken again with the access and share mode it had, attached to the store as an OPEN
  attaches its own, so the liveness byte is held by a live run unit again before any other run unit's dead-owner step can
  find it free (`KeyedConnector.RetakeKeptHandle`, run by `AbandonOpen` for every unsuccessful ending after the swap: another
  run unit's refusal of the new handle, a refused adoption, a torn page met while positioning). The retake's own
  attach reads the store again when the give-back left it without a file, and a medium that refuses that read does not cost the
  kept state its handle: the liveness byte and the record locks are carried to the retaken handle without a page read
  (`KeyedConnector.CarryKeptHoldings`, the half of the attach the retake keeps whatever the adoption answers), and
  the store stays unadopted until the connector's next OPEN reads it — or until the COMMIT or the ROLLBACK, which do not wait
  for that OPEN: a store with a standing transaction, no file and a writable handle adopts its file again through that handle
  at the statement (`KeyedStore.AdoptAgainForTransaction`, under the store mutex; §2023:14.9.7.4 GR3, §2023:14.9.36.4 GR3) and
  answers '30' only if the medium still refuses the read. The OPEN's
  GR16 write probe is not made for a connector still holding its kept handle, whose own share mode would refuse it; the
  writable handle the re-OPEN takes asks the same question. So is the OPEN OUTPUT probe (`FileConnector.HeldByAnotherHandle`):
  the kept handle is the connector's own, not *"another file connector"* (§2023:9.1.13.9 GR1e); the keyed connector gives it back for
  the instant of the question and takes it again when another handle does hold the file. ⚠ **A WINDOW, NAMED:** the share-mode
  window — between the kept handle's release and the new handle's taking, and the retake — is the one instant the byte and
  the host share mode are free while the owner lives, and a host whose share modes are per handle cannot close it: a handle
  that refuses the new one is a handle the new one cannot be beside. Another run unit that opens in that instant holds a handle
  the retake is refused by, the kept state is left without its handle (the OPEN answers its own status) and the next writable
  OPEN of another run unit rolls the transaction back as a death's. On Windows the kept column holder (2.2.1.8,
  `HandleColumnLockHost`) is a handle of the connector's own too, and it is NOT given back for the question: the probe
  beside it is a read request that admits only readers (`FileConnector.ProbeHeldByAnother`,
  `HostFile.IsWrittenOrExcludedByAnother`; `CommitRollbackRuntimeTests.A_reopen_is_not_refused_by_the_column_lock_its_own_close_kept`).
  The same window is the one a re-OPEN under SHARING WITH NO OTHER meets on Windows, whose `FileShare.None` handle the kept
  column holder would refuse: it gives way once the NO OTHER row's test has passed. The other way round, a kept handle
  under SHARING WITH NO OTHER (`FileShare.None`) refuses the column holder of the connector's own re-OPEN; it is the NO
  OTHER column itself, beside which no other run unit holds the file, so on Windows such a re-OPEN takes its column after
  the body, through the handle that replaced the kept one (`FileConnector.KeptHandleExcludesEveryOpen`). The Table 19
  run-unit file lock (the column every host publishes) is kept with the handle
  (§2023:14.9.7.4 GR4: *"For files specified in active APPLY COMMIT clauses that have been closed and not reopened prior to the
  COMMIT statement, the file locks are released."*), so another run unit's conflicting OPEN is refused '61' on every host
  until the COMMIT or ROLLBACK, and it has NO such window: the connector's own re-OPEN REPLACES the kept column on the same
  hold (`FileConnector.TakeRunUnitFileLock` → `RunUnitFileLock.Amend` → `IColumnLockHost.Establish`'s `supersedes`: the new
  column is published while the old stays published, the test ignores both as the asker's own, and the old goes only when the
  request is admitted; a refusal changes nothing), and an unsuccessful OPEN puts the kept column back, untested, on the same
  hold (`RunUnitFileLock.Revert`, `FileConnector.TryRestoreKeptFileLock`). Every organization keeps that lock in one
  `KeptFileLockSlot` (the sequential connector beside its kept handle, the keyed one in its `KeptFile`), the one place its take-over,
  restore, suspend, resume and release are written. A holder the new column admitted
  meanwhile was admitted by an OPEN in progress, the OPEN's own instant, not a window. **The record locks are kept too** (§2023:14.9.6.4 GR9: *"Except when the file
  is specified in an APPLY COMMIT clause, the file lock and any record locks associated with the file connector referenced by
  file-name-1 are released by the execution of the CLOSE statement"*; §2023:9.1.16 releases them at a COMMIT or ROLLBACK): the
  registry's CLOSE (`SharedClose`) asks the connector (`FileConnector.CloseKeepsLocks`, the one decision its handle's keeping
  rests on) and releases none of them; they are published through the kept endpoint, so that endpoint is their one owner while
  the connector's re-OPEN carries them on (`RecordLockTable.ReleaseThrough`), and **`KeptFile.Release` is the ONE giving back of a
  kept state**: it releases ALL the record locks the connector holds on the file by `KeptFile.LockOwner` (the name the
  lock table holds them under, handed to the connector at every OPEN with its physical-file state, `FileConnector.AssociatePhysical`),
  the unpublished ones among them, and then the handle, the file lock and the attachment. The registry's COMMIT, ROLLBACK and
  run-unit end, a retired state's end, and the connector's own endings (`KeyedConnector.ReleaseKept`) all come to it, so no lock stays in the table for a connector with nothing left to release it. A re-OPEN that takes a handle of its own moves them to its
  endpoint inside the attach's mutex hold (`RecordLockTable.Rehome`, beside `KeyedStore.HoldLivenessThrough`) before the kept
  handle goes, a re-OPEN that fails moves them back (`AbandonOpen`), and one whose kept handle was given back early (the
  share-mode window) takes them off the host with its own handle (`RecordLockTable.Unpublish`), leaves them in this run unit's
  table and publishes them again through the kept handle when `KeyedConnector.RetakeKeptHandle` takes it again
  (`RecordLockTable.Republish`), whose endpoint becomes their owner (`KeptFile.Endpoint`; the OPEN OUTPUT probe's retake moves
  them there through the attach's `Rehome`); a retake the host refuses leaves them in the table alone, where the COMMIT or ROLLBACK
  ends them like any unpublished lock (§2023:14.9.27.4 GR25). **What a connector holds past its CLOSE belongs to the physical file, not to the
  connector**. A connector that leaves the registry holding it - displaced by the re-registration of its
  element after a CANCEL (`CloseDisplaced`), or dropped with its object (`CloseAndDrop`) - or that an ASSIGN USING associates with ANOTHER
  physical file (§2023:12.4.5.3 GR3 b: the association is made at the OPEN, `OpenStatement.Associate`) hands its `KeptFile` to the registry
  (`KeyedConnector.RetireKept` through its `KeptSink`, `TransactionCoordinator.Retire`; `TransactionCoordinator._retired`): it stays the COMMIT's and the ROLLBACK's (§2023:12.4.6.3.4
  GR5: a canceled element's APPLY COMMIT clause stays active until a COMMIT or ROLLBACK deactivates it; §2023:14.9.7.4 GR3 applies the
  changes of the files of the active clauses, and the changes the connector made to the first file stay changes to a file the clause
  names, whichever file it is associated with next) - `TransactionHolders` finds its transaction (one per physical file), and
  `ReleaseCommitLocks` and `CloseAll` give back what it kept, its unpublished record locks (by name, through its own physical-file state)
  included; a refused ROLLBACK or COMMIT of it is told through the file-name's connector. The OPEN that follows an association with another
  file is an ordinary OPEN of that file: it adopts neither the first file's handle nor its store, while the first file's transaction, record locks
  and file lock stand against other run units. The `KeptFile` carries what a ROLLBACK needs without the connector:
  the store, the restoring trees bound to that store (`KeptFile.Restoring`: the connector's `Restoring` is bound to the store it is
  attached to when asked, never to its field), the physical-file state and the table to detach from. The element's NEXT
  activation, or the connector's association with the same file again, OPENs what the retired state holds as a re-OPEN would:
  `TransactionCoordinator.Reclaim` hands the kept state to the connector of the
  same name, organization and physical file under commit control (`KeyedConnector.InheritKept`) at its OPEN, so its own run unit's kept handle never
  refuses it '61' (§2023:9.1.13.9 GR1 owes '61' only against a file open by another file connector; the kept file lock is against other run units).
  **An OPEN OUTPUT over a file its connector's CLOSE kept goes on with what the CLOSE kept**, as every other re-OPEN does: the new content is a part of the
  same transaction in the same store (2.2.1.21), so its record locks, its file lock and its handle stand until the COMMIT (§2023:14.9.7.4 GR3, GR4), and an unsuccessful one leaves them
  as the CLOSE left them (§2023:14.9.27.4 GR25). Where the kept file is not there at the re-OPEN (an absent OPTIONAL file on INPUT or I-O, removed outside the run unit) the
  kept state belonged to that file and RETIRES (below), the OPEN attaching to none of it.
  **And where the path names ANOTHER physical file or none**: the kept file was removed or renamed away
  outside the run unit and another made at its path, which Linux permits whatever the kept handle's share mode. The `KeptFile`
  carries the host's identity of the file it was kept on (`KeptFile.Identity`, from the CLOSE's handle), and the OPEN that probes the
  path and finds it PRESENT or ABSENT asks first, before the write probe, the file lock and the organization's body read any of the
  kept state, whether the path still names that file (`FileConnector.RetireWhatWasKeptOfAnotherFile` → `KeptFile.IsOfTheFileAt`: the
  same path and, where the host can tell, the same identity, `HostFile.IdentityAt`; an absent path names no file). When it does not,
  the kept state RETIRES to the registry (`KeyedConnector.RetireKept`) exactly as an ASSIGN USING to another path retires it,
 and the OPEN is an ordinary OPEN of the file the path names (or of none), whatever it goes on to answer: §2023:14.9.27.4
  GR25's *"the file is not affected"* is about that file, and the kept one is not it, so a '39' or a '61' of the new file leaves the
  retired state as it is. Retiring is possible because `PhysicalFileTable` and `StoreTable` hold the OLD file apart from the file now
  at the path (2.2.1.7): its record and file locks stand against the old file only, the COMMIT (§2023:14.9.7.4 GR3: *"permanently applies
  any changes made to the files specified in all the active APPLY COMMIT clauses"*) commits its transaction wherever it is now
  named, and the ROLLBACK restores it. The kept file's identity cannot pass to the new one meanwhile, because
  the kept handle, or the descriptor of the column lock kept with it, keeps the kept file alive; where the host has no identity to
  give, the path decides. On a host whose column locks are published by PATH (the sidecar host, macOS), the retired state's
  column file stays published until the COMMIT and the OPEN of the file at the path is arbitrated against it as against any holder
  (§2023:9.1.15 cannot tell the files apart there). The registry's `KeyedConnector.KeptIsOfAnotherPath` (the ASSIGN USING case) stays a
  comparison of paths. Witnesses: `CommitRollbackRuntimeFileVerbTests.A_reopen_of_a_file_replaced_outside_the_run_unit_retires_what_the_close_kept`
  (removed and renamed, INPUT and I-O, both organizations: the renamed file's change is COMMITted), `...An_unsuccessful_reopen_of_a_file_replaced_outside_the_run_unit_retires_what_the_close_kept`
  ('39', '61'), `...A_reopen_of_an_optional_file_that_vanished_retires_what_the_close_kept`, `...A_retired_kept_states_unpublished_record_locks_belong_to_its_file_and_end_with_the_commit`
  and `...Two_connectors_on_a_path_whose_file_was_replaced_each_reach_their_own_file` (2.2.1.7's store table); on
  Windows the kept handle's share mode admits no delete, so the host refuses the replacement and each witness checks that.
  (4) HOLDINGS and UNDO keys are ordered by the FILE'S key orders (`HoldingsKeyOrder`), never by their
  bytes: a record holding compares its identity through the prime tree's order and a value holding its alternate key number
  and then the value through that key's order, so two key images the file's collating sequence makes equal (§2023:12.4.5.12.4
  GR1; §2023:14.9.51.4 GR35) are ONE holding, whichever bytes name them. The orders are the connector's, handed to the page
  layer when it opens or creates the file (`PagedFile.HoldingsOrder`), because the page layer retires a transaction (the
  OPEN's fence, the restart rule, a COMMIT's retirement) with no connector in reach and a tree is read by the order it was
  built under. A record's identity is the image its PRIME TREE holds it under (the one its WRITE inserted; a REWRITE
  keeps the tree's key), taken from the tree by a REWRITE, a DELETE and a random READ (`IndexedStore.Get`), so the before-image a
  ROLLBACK restores goes back under the image it came from and the §2023:9.1.16 record lock of every statement names one
  string (`IndexedConnector.MutationTargetRecordIdCore`, `FindRandom`). A key number the order table has none for (the
  `WISEOWL_COBOL_KEYCHECK` opt-out) compares as bytes. Under commit control the prime key bound is 1 015 bytes, one below the
  tree's, for the kind byte (DOC-A.1-129).
  (5) A transaction the run unit OWES a rollback — one whose ROLLBACK the medium refused, or whose file is MARKED
  UNACKNOWLEDGED — is never committed: a COMMIT, the program's or the implicit one of a run unit ending
  normally, is refused before it touches the medium and its caller rolls back again, so the abnormal ending's refused
  file-only ROLLBACK is retried by the implicit CLOSE and, still refused, left to the dead-owner step; a store left with no
  writable handle refuses COMMIT and ROLLBACK ('30') rather than answering them. The rule is the run unit's registry's, ONE
  place for every storage engine (`TransactionCoordinator.CommitHolder` over the set of owed transactions; the sequential journal's
  too, 2.2.2.7): a refused ROLLBACK, and a COMMIT that left the transaction
  UNACKNOWLEDGED or reversed and not yet rolled back, each make it owed, and what a CLOSE kept of a keyed file stays with it, for the
  ROLLBACK that completes restores the file through it (`TransactionCoordinator.ReleaseAllKept`; a COMMIT refused before its decision
  does not: the transaction is intact, and a declarative's retry may commit it); only a ROLLBACK that completes, or the transaction's
  end by another path, takes it out.
- **Record locking under commit control** is §2023:9.1.16's implicit *"LOCK MODE IS AUTOMATIC WITH LOCK ON MULTIPLE RECORDS"*: the
  registry registers that posture for the connector and refuses the LOCK clause and UNLOCK at bind; READ locks (GR4,
  in the region), WRITE, REWRITE and DELETE hold the record they change and the unique key values they free (in the file;
  the bullets above), and the locks and holdings are released only by COMMIT, ROLLBACK and termination — a holding by the
  rollback the termination brings, if abnormal. A record the transaction changed is therefore readable by another connector
  only IGNORING LOCK (§2023:9.1.16), which is D.2.5's one tolerated inconsistency.
- **A second connector of the SAME run unit** on the same physical file that no APPLY COMMIT names (§2023:12.4.6.3.4 GR2 forbids only
  the same CONNECTOR being half-covered) changes records without before-images; the run unit's ROLLBACK restores only what its
  covered connectors changed, which is what D.2.5's *"components of the same run unit where the files are also accessed by
  independent file connectors that are not specified in APPLY COMMIT clauses"* describes.
- **The compiler half**, as built. The binder accepts the clause for a RELATIVE or INDEXED file
  (`ApplyCommitBinder.BindApplyCommitClause`, then `ResolveApplyCommit` once the data division is bound: §2023:12.4.6.3.3 SR1-SR11,
  one diagnostic, COBOL4709; SR6 for a factory or instance definition is `OoEnvironmentRules`'. A bare word is file-name-1
  only when the element's own FILE-CONTROL selects it; a word that resolves to no data item but IS a file of a containing
  element is SR11's (a GLOBAL file) or SR1's (any other) violation, and so is a container's GLOBAL record area, written bare
  or with its file-report-qualifier (SR11), found by `ScreenEnclosingFileOperand` through the unit's
  `InheritedGlobals`, which `InheritStep.Seed` gives it before it binds, never an undefined data-name), and the claimed
  clauses' antecedent family (LOCK MODE, SAME, OPEN sharing, READ/REWRITE lock phrases, UNLOCK) refuses its forbidden
  shapes in its own right (COBOL2974). The run unit's half of the statements is `TransactionControl`: each element
  instance's activated clause is a PARTICIPANT whose emitted `__CommitItems` answers WHERE its data items are (the
  listed identifiers and SR9's file status, LINAGE and RECORD DEPENDING items), never what they hold: every such item lives in a
  `StorageCell` (`PtrBindBasedAndAddressablesPass`), and `SavedDataItems` keeps one saved state per cell for the whole run unit, so an item
  several clauses name (an external item, a container's GLOBAL item, an argument and its formal) has one state and a later activation
  takes no second one. A formal whose argument is no area is known by its carrier (`CommitItem.Formal`). The states are
  saved at activation (a ROLLBACK before the first COMMIT restores the state at activation, §2023:14.9.36.4 GR3) and at every
  COMMIT that succeeds (§2023:14.9.7.4 GR5); a canceled element or a returned INITIAL program RETIRES its participant (no
  longer restored; deactivated by the next COMMIT or ROLLBACK, §2023:14.9.7.4 GR3, §2023:14.9.36.4 GR4-GR6), and the deactivation
  takes each file connector the clause named that no remaining active clause names OUT of commit control
  (`TransactionCoordinator.ReleaseCommitControl`, the inverse of `RegisterCommitControl`, putting back the file control entry's own
  lock posture): the file's later changes are no ROLLBACK's and item 8 does not apply to it. COMMIT and ROLLBACK
  are run-unit calls (`CobolFile.Commit` / `Rollback`, named by their full name, since a statement's element need
  describe no file); a refused file is answered by name with '30' in its status, or the I-O status of the OPEN a ROLLBACK could not
  make again (2.2.2.7), stored into the FILE STATUS item by
  the element that describes it, and handed to that file's exception processing. §2023:14.6.13.1.3 GR8's ROLLBACK is ONE
  rule (`SequentialIoEmitter.Item8Applies`), which every hook arm consumes: it is asked at the
  raise (`CobolFile.RollbackDueOnFatal`: checking for the raised condition not enabled, the status fatal, the file under
  commit control; asked before the declarative, whose own CLOSE would replace the status) and run after the declarative
  and before a RESUME transfers control or DOC-A.1-103 ends the run unit (`CobolFile.RollbackOnFatal`); never on a SORT
  or MERGE implicit transfer (item 2) nor after an ON EXCEPTION phrase that processes the condition (item 1). It is the
  ROLLBACK statement's general rules, so in a SORT input or output procedure it raises EC-FLOW-ROLLBACK (§2023:14.9.36.4 GR2;
  every input-output statement on a file under commit control declares the condition, `StatementRaiseDeclarations.NodeKindRaises`); its
  own refusal is not told to the program, and `TransactionControl.HasStatusItem` is a question that stores nothing (the
  refusal records whether a FILE STATUS item was told). The statement's
  node carries the files of its own element's clause under commit control (`BoundCommitRollback.Files`, read from
  `ApplyCommitModel.Files`: every file the clause names, of any organization), and they are
  its I-O files (`IoStatements.IoFilesOf`), so EC-I-O checking for one of them raises EC-I-O-PERMANENT-ERROR through
  `__IoCheckEc` exactly as at any input-output statement; a refused file of ANOTHER element has no file description
  here, so its condition is declared with no file and only a directive naming no file enables it
  (`SequentialIoEmitter.EmitForeignFileIoCheck`); a container's GLOBAL file the element CAN name (`BoundCommitRollback.ForeignFiles`)
  is an I-O file of the statement too, so a directive that names it (`>>TURN EC-I-O KF CHECKING ON` or `OFF`, §2023:7.3.25.4 GR6,
  GR8: *"checking is enabled only for exception conditions associated with that file-name"*) decides its checking in an arm
  keyed to that file (`TransactionEmitter.EmitStatement`, `SequentialIoEmitter.ForeignFileCheckedApart`). **The executing element's format 1 USE procedures apply to another
  element's refused file as they do to any input-output statement's file, with or without checking (§2023:14.9.49.4 GR4,
  GR6 a)-e)): the file-name tier when the element names the file (a containing element's GLOBAL file) and the open-mode
  tier by the file's open mode** - format 1 selection follows the I-O status, never EC checking (§2023:14.6.13.1.1: *"if
  checking for EC-I-O exception conditions is not enabled, there is no link between EC-I-O exception conditions and I-O
  status values"*, NOTE 1: *"I-O status indicators are always enabled and cannot be turned off"*), and GR6's open-mode
  phrases name no element. With checking not enabled the foreign arm therefore writes the same plain
  hook as an own file's (`SequentialIoEmitter.EmitPlainIoCheck`: the question, `__IoCheck`, item 8's ROLLBACK, the RESUME
  transfer), and the run unit then continues when a declarative ran or an element gives the file a FILE STATUS item; with
  no declarative qualifying DOC-A.1-103 decides (`CobolFile.TerminateOnRefusalWithoutStatusItem`). A refused COMMIT leaves the connector in permanent error until its
  CLOSE; a refused ROLLBACK closes the file if it was opened since the last COMMIT (2.2.2.7). A refused COMMIT saves no data item; a refused ROLLBACK still restores them. GR1 is asked before GR2: with no active clause both
  statements are CONTINUE wherever they run. EC-FLOW-COMMIT and EC-FLOW-ROLLBACK are read at the statement's entry;
  EC-FLOW-APPLY-COMMIT (§2023:12.4.6.3.4 GR3/GR4, Table 13's *"Invocation of a runtime element with an APPLY COMMIT clause in
  effect by a runtime element for which commit and rollback is not permitted"*) is the ACTIVATING element's: the CALL
  declares it, its guard sets the flag, `ProgramTable.CallProgram` latches it before the callee's checking scope opens
  (`ExceptionEngine.ActivatorFlowApplyCommit`), and the activation raises under the latch. With checking off a
  forbidden statement is not executed and a forbidden activation leaves the clause inactive. The condition's other cause, a changed
  address (§2023:12.4.6.3.4 GR6), is the SET ADDRESS OF or ALLOCATE statement's own: where its checking is enabled the address
  passes through `TransactionControl.ChangeAddress`, which raises when the based item is or contains an argument that a linkage
  item of an active clause stands for (`SavedDataItems.HoldsArgument`). Witnesses:
  `TransactionControlTests` (the refusing medium at every operation of a COMMIT, two files, item 8, the flow
  conditions, retirement), `CommitRollbackRefusalWitnessTests` (the same refusals through a COMPILED program: the
  own-file and foreign-file arms in every combination of a USE procedure, a FILE STATUS clause and EC-I-O checking,
  the foreign arm's open-mode and file-name format 1 declaratives with checking off and on, and item 8 after an
  ordinary statement's fatal status), the `pb3338_ec_flow_apply_commit_under_*` goldens (the
  activation latch through compiled CALLs) and the `pb3338_apply_commit_*` goldens. Sequential files under APPLY COMMIT (§2023:9.1.18.2 admits *"any type of file on a mass
  storage device"*) are the sequential journal's (2.2.2): the sequential organization has no ledger, and its commit facility is a separate design
  that gives a sequential transaction the same scope — 2.2.2, the transaction journal.

**2.2.1.11 Performance targets, and how a test measures them without a clock.** `PagedFile` counts its page reads, page
writes and syncs (`PagedFile.Counters`, cumulative: a witness takes the difference across a statement), and every witness asserts COUNTS, because a wall-clock test is a flake
generator (the repository's rule) and because a count is the thing the bar states. With d = the tree's depth (2.2.1.4 gives the
formulas), s = the pages a statement's splits add (one per level that splits, a root split included; a load's
statements together add exactly the pages its trees gain), ℓ = the ledger's path copy — its root and every ledger leaf
the statement's entries land on, at most the ledger tree's pages: 1 for a load whose pages are adjacent (an ascending
load), but the ledger is keyed by page number and a statement of scattered keys releases pages anywhere in the file, so
there ℓ grows with the ledger's fill up to the whole tree, which held at most 9 pages at R2's checkpoint in the measured workload (the ledger lists 1 024 entries plus the pages of the one statement that begins at it, and a leaf holds 213 of them when full, but the ledger is keyed by page number, so a scattered load splits its leaves at the middle, and the page count follows their fill, not the entry count: the tree keeps no least fill, because an append split leaves the appended entry alone in its leaf and a leaf that a deletion shrank is merged only below a quarter of a body; measured,
a random relative load writes ℓ ≈ 5 at 20 000 records, the ascending one 1, and the largest ledger of the twelve load
cells, 1 028 entries under two alternate keys, fills 9 pages; the load witness asserts that measured 9 for every statement of every cell
(`KeyedStorePerformanceWitnessTests.LedgerPagesAtCheckpoint`), and the OPEN-after-a-death witness asserts it for the
ledger tree it reads); the checkpoint, not the file's
size, bounds it — the free-tree batch ≤ 2 pages (taken once per statement at most), u = the UNDO tree's depth for a connector under commit control, and h = the HOLDINGS tree's depth (≤ 2
for a thousand open holdings), read only when page 2's holdings root is not empty:

| Statement | Pages read | Pages written | Syncs |
|---|---|---|---|
| OPEN (any mode, file present) | 3 + the ledger tree's pages and its `fresh` pages, each read once (R6's verification; after a CLOSE: the retirement's own, 2 measured; after a death: every `fresh` page the ledger lists, which R2's checkpoint bounds at 1 024 entries PLUS one statement's — `PagedFile.Begin` promotes only a ledger that already lists more than 1 024 when the statement begins, so the statement that begins at the checkpoint adds its own pages first: 1 028 entries measured under two alternate keys; the witnesses assert `LedgerCheckpoint` + the most pages one statement can list) + the transactions tree (≤ 2) | INPUT handle: 0. Writable handle: the fence, 1 (its claim) + 1 (a committed slot) + its retirement (≤ 2 ledger + 3 free tree + 1 meta); a dead transaction's rollback: its own statement. OUTPUT: 3 | writable: 2; INPUT: 0 |
| the coherent entry (every statement under the mutex, 2.2.1.7) | 1 (page 2) + when page 2's generation moved and the run unit's store is writable, the ledger tree's pages (it is loaded whole, so ≤ ℓ's bound; measured: a writer allocates from the ledger it adopts) + through a writable handle, when page 2's transactions root is not empty, ≤ 2 (the TRANSACTIONS tree) and one liveness probe per transaction of another run unit (a host lock test, no page) | a dead transaction found: its rollback's own statement | 0 |
| READ by key / by RRN | ≤ d + overflow pages of the record (+ the coherent entry when the mutex is held; + h for the holdings lookup of a READ not IGNORING LOCK, when holdings exist); by an alternate key, its tree's d + 1 when the prefix seek of its (key value, release ordinal) composite lands past a leaf's last entry (a value that begins the next leaf: 13 to 17 in 1 000 measured) + the prime tree's d | 0 | 0 |
| READ NEXT / PREVIOUS | ≤ 1 (+ d when the cursor crosses a leaf; + d for an alternate key's prime lookup; + h as above) | 0 | 0 |
| WRITE / REWRITE / DELETE (indexed, k alternate keys) | ≤ (k + 1) × d + h × (1 + the unique values inserted), when holdings exist | ≤ (k + 1) × d + s + ℓ + 2 (free batch) + 1 (meta) + 1 (the claim, under the mutex only); under commit control + u × (1 + the unique values freed, one path copy per leaf the UNDO entries land on) + h × (the same count, the holdings' path copies) + the before-image's overflow pages | 0 |
| WRITE / REWRITE / DELETE (relative; 2.2.1.20) | the table of extents is in memory (+ the slot under commit control) | one record of the log; a checkpoint writes each changed slot once | 0 |
| an unsuccessful statement: '22', '23', '51' (and each attempt of its RETRY), a replayed permanent error (§2023:9.1.13.1) | ≤ the paths it searched (+ the coherent entry); a replayed permanent error reads NOTHING — not the coherent entry's page 2, and it takes no store mutex: the statement *"does not touch the physical file"* (docs/CONFORMANCE.md DOC-A.1-105, §2023:9.1.13.1), so `KeyedConnector.BeginStatement` is inert while the condition is in effect and no lock question is asked before the verb replays it, the condition outranking a '51' | 0 | 0 |
| a promotion (CLOSE or checkpoint; COMMIT; normal termination; the fence at OPEN) | 2 (both committed slots) + ≤ 2 (the ledger) + 3 (the free tree's path) | 1 (the claim with PROMOTING) + 1 (a committed slot) + the retirement (≤ 2 ledger + 3 free tree + 1 meta) | 2 (CLOSE: 3) |
| COMMIT, per file with a transaction (on a store left without a file, first the OPEN row and a writable fence promotion: `AdoptAgainForTransaction`, 2.2.1.10) | ≤ 2 (the TRANSACTIONS tree) + the UNDO tree whole — u + its leaves, one walk, which lists every R and V holding | the promotion, whose retirement also removes the entry and the holdings the walk listed and releases the UNDO tree (+ ≤ 2 + the HOLDINGS pages those entries sit on, one path copy per leaf) | 2 |
| COMMIT, sync 2 refused (the reversal, 2.2.1.10 region 3) | as above | the reversal statement (the retirement's pages + the ROLLBACK row's) + a second promotion (its claim, slot and retirement) | + 2 |
| ROLLBACK, per file with a transaction (on a store left without a file, first the OPEN row and a writable fence promotion: `AdoptAgainForTransaction`, 2.2.1.10) | ≤ 2 + the UNDO tree whole (the same walk) + ≤ (k + 1) × d per before-image | ≤ (k + 1) × d per before-image + the HOLDINGS pages its entries sit on + the statement's own bookkeeping, paid once (ℓ + 2 free batch + 1 meta, + 1 claim under the mutex: the WRITE row's terms), in one statement; on a file marked UNACKNOWLEDGED + a promotion | 0; marked: 2 |

The witnesses: (a) **linearity** — a load of N and of 4N records (N = 5 000: the sizes straddle the prime tree's root
split) through `NO OTHER` and through `ALL OTHER`, ascending and random keys, RELATIVE and INDEXED with none and with two
alternate keys, asserts that no statement wrote more than its row (with ℓ the ledger tree's pages after it, and the
statements' excess over the no-split row summed over the load at most the pages the trees gained), that the ledger never
lists more than R2's checkpoint and one statement's pages, and that the mean pages written per statement at 4N exceed the
mean at N by at most the depth growth, the ledger's growth and the FREE batch — nothing that grows with the file;
(b) **OPEN reads the header** — opening a store of N or 4N records after a CLOSE reads ≤ 3 + 7 pages (the three slots, the
retirement's ledger and free-tree pages, the transactions tree; 5 measured), whatever N, and writes nothing through an INPUT
handle and ≤ 8 pages (the fence's claim, slot and retirement; 5 measured) through a writable one, syncing twice; after a
death, the OPEN reads 3 + the ledger tree's pages and its fresh pages, and adopts the dead run unit's completed statements
(R6); (c) **random READ is O(log n)** — 1 000 random READs on the 4N store read exactly d pages each, + 1 (page 2) under
the mutex, with the cache cold (`PagedFile.DropCache`, reached from a connector through `FileRegistry.PagedStoreOf`), and by
the unique alternate key its path, the prime tree's and the crossing row above. The READ NEXT walk reads every page of the
tree once and its AT END READ answers '10'; and every unsuccessful row above is a case beside its successful twin — a WRITE
refused '22', a READ and a DELETE refused '23', a WRITE the medium refuses ('30'), then the permanent error's replay by WRITE, READ, READ NEXT, START, REWRITE and
DELETE, one case each in both sharing modes, each reading, writing and syncing nothing (the unsuccessful row), a READ
meeting another run unit's lock ('51', a RETRY of three attempts, and a RETRY that sees the lock released and succeeds); (d) **no whole-store I/O exists** —
`src/WiseOwl.Cobol.Runtime/IO/Store/` is the ONLY code under
`Runtime/IO` that calls `RandomAccess.Read`/`Write`/`GetLength`/`SetLength` on a keyed handle, it never reads or writes
more than one page per call, and `ArrayPool<byte>.Shared.Rent` with a file-length argument appears nowhere under
`Runtime/IO`; (e) **a transaction costs its own records only** — a run unit's ROLLBACK after
m changed records writes ≤ m × ((k + 1) × d) + the HOLDINGS pages its entries sit on + the statement's own bookkeeping
(the ROLLBACK row above) and leaves every record of another run unit byte-identical; a COMMIT reads its UNDO tree once.
Witnesses (a) to (c) are `tests/WiseOwl.Cobol.Tests.Unit/Store/
KeyedStorePerformanceWitnessTests.cs` (one class per file shape for the statement witnesses and one per file shape and sharing mode for the load witness, the real connectors over `PageArrayMedium`,
an in-memory page array per physical file, so a load costs no host I/O and the counts are the same on every host); (e) needs
the transaction runtime and is `KeyedStoreStatementWitnessTests.A_transaction_costs_its_own_records_only` (40 records rolled back write 30 pages at d = 2 with no alternate key and 104 under two, and the COMMIT after them reads
its one-page UNDO tree once, 7 and 9 pages in all). For the
record, the wall-clock arithmetic: a million-record sequential relative load is about 6 page writes a statement at
8 µs, some 50 s of I/O before the tree's own work; a store that rewrote the whole file at every statement would need
10^6 × O(file) and not finish.

**2.2.1.12 The format's invariants and the scenarios that exercise them.** `PagedFile` is written over an `IPageMedium` — the
production medium is `RandomAccess` on the connector's `SafeFileHandle`; the test medium is an in-memory page array that
records which writes were SYNCED and can be asked to *lose every unsynced write* (a power loss) or to *keep them* (a process
death), to *tear* one named page, and to *serve an older version* of one named page (a lost write over a reused page), and
whose length is in BYTES (so a previous file of any length, a whole number of pages or not, is a case), and whose
per-run-unit handle kills or refuses that run unit at its n-th OPERATION (a write, a sync or the truncation) — before
it, after it, refused, or refused because the file cannot grow further — and refuses its n-th READ — so every crash and
refusal scenario is deterministic and runs on every host without a VM:
- R1: no write ever targets a page that the committed meta's tree OR the work meta's tree references (the medium records every
  write's page number; the test walks both trees after each statement);
- R2: the ledger lists exactly the pages allocated since promotion, with their last generation and state; a `released` page is
  reused only by a statement later than the one that released it; a statement never allocates after it starts writing the
  ledger (the medium's write order); the 4 097th statement after a promotion promotes before it stamps (the ceiling), and a
  ledger past 1 024 pages promotes at the next statement;
- R3: a page served at an older version under a stamped pointer is refused as torn by the next read of it, in a statement
  ('30') and at OPEN (the work slot rejected); and the corollary — the medium's write log never records one (page,
  generation) pair twice, across a rejection and a restart (a scenario: a fresh page of statement 105 reclaimed
  after a torn page of statement 110, the rerun's first stamp is the fence's), across a death mid-statement and a restart
  on the same reservation, and across a death mid-statement in one run unit and the next statement of ANOTHER run unit on
  the same open file (a scenario: A's WRITE claims g + 1, writes the lowest FREE page p and dies before page 2;
  B's WRITE finds the mint at g + 1, claims g + 2, reserves p and stamps it g + 2; the medium then keeps A's p and B's page
  2, and the OPEN rejects the work slot — the committed meta, never a torn state, at '00' for nobody); the same with A
  refused at its n-th write instead of killed; and a changing statement under the mutex writes page 2 twice — the claim before
  its first page write, with the roots unchanged, and the completion last; a NO OTHER connector's statement refused at its
  n-th write and then its CLOSE: the retirement's stamps lie above the refused claim, the medium's log holds
  no (page, generation) pair twice, and the power-loss variant that keeps the retirement's page 2 and loses its write of
  the page the refused statement had stamped rejects the work slot at the next OPEN; the same across a refused statement
  and the same run unit's next statement through a second connector of the same store; and no mint on page 2 — `stamp
  mint`, `transaction mint`, `release mint` — ever decreases across the medium's write log;
- R4: a page freed at generation G is not allocated before the promotion of G, the promoted ledger's own pages included
  (after a CLOSE and 10 WRITEs, no write targets a page the committed meta's ledger root reaches);
- R5: the committed slot's pages are all synced before the slot is written (the medium's sync log orders them), two
  consecutive promotions write different slots, a promotion reads both slots before it chooses (two run units promoting in
  turn never overwrite each other's committed meta), and every promotion is followed by its retirement — page 2 with the
  promotion's generation as its base and PROMOTING clear — before any further statement (the medium's write order); the
  restart: the promoter dies after each of its claim, its first sync, its slot write and its second sync, and after some of
  the retirement's page writes, and another live run unit's next statement completes the promotion (both slots and page 2
  then name it, the retirement's pages are stamped above the dead retirement's claim) before its own work; the same with
  the promoter REFUSED at each point instead of killed: a checkpoint or CLOSE promotion is completed by the next
  entry whatever the point; a COMMIT refused before its slot write is UNWOUND by the next entry — another run unit's
  statement, or the owner's own ROLLBACK, which then restores every before-image — and its transaction, UNDO tree and
  holdings are intact until then; a COMMIT refused in its RETIREMENT (after sync 2) reports success, and the next entry
  completes its retirement; a COMMIT whose SYNC 2 is refused (the medium accepting writes, refusing the
  sync) REVERSES under its own mutex hold and reports failure, and afterwards — through the owner's unconditional
  ROLLBACK, another run unit's next statement, the next OPEN, and a power loss — the records are as at the previous COMMIT
  and the HOLDINGS and TRANSACTIONS trees hold nothing of t (a COMMIT that answers after a LANDED reversal has had its
  reversal's promotion synced, and a sync makes every earlier write durable, so no subset of {the COMMIT's slot, the
  reversal's pages, the reversal's slot} is left to lose; a power loss DURING the reversal, which the owner never survives
  to be told, is 2.2.1.16's reversal rows: committed while it keeps the COMMIT's slot and loses the reversal's pages, rolled
  back once the reversal's promotion has synced — measured, `TransactionFaultMatrixTests`); the same with a second run unit's statement injected between the COMMIT's return and the
  owner's ROLLBACK (it meets the reversed state, never a landed COMMIT to complete); the same with the reversal's own page
  write refused, or its promotion's sync refused: the COMMIT reports failure, the ROLLBACK reports failure while the sync
  is refused and success once a sync lands, and NO run reports a ROLLBACK successful while the medium holds the COMMIT's
  slot as its highest valid slot; the owner killed in either state is rolled back in the first and left committed in the
  second; a power loss at each point gives the same two outcomes through R6 (a DESCENDANT with the flag: the fence
  unwinds; the PROMOTION SOURCE: the fence finishes); and in no run is a COMMIT reported failed with its transaction
  gone, or reported successful and then rolled back, or a ROLLBACK reported successful and its transaction found
  committed by any later OPEN;
- R6: the adoption matrix — rows {a CLOSE then an OPEN; process death after a completed statement; process death
  MID-statement (after some of its page writes, before its meta); process death between a promotion's slot write and its
  retirement's page 2; a fence landed and its retirement did not; power loss with every write durable; power loss losing the
  last k writes; a torn fresh page; a torn work slot; a torn committed slot (the one the promotion was writing); both
  committed slots torn; an OPEN by a second run unit while the first holds the file; an OPEN by a third run unit after one of
  two holders died; an INPUT OPEN of a crashed file, then a writable OPEN in another run unit while the reader is live; a
  death mid-statement in one run unit, a completed statement of another live run unit, then a power loss that keeps the dead
  statement's pages and loses the live one's; a promoter's death between its claim and its retirement's page 2
  while another run unit is live, then that run unit's statement} × columns {no transaction; a transaction open at the
  crash} → the expected cell: the work slot (= the last completed statement, a DESCENDANT) for the first four rows and for
  the second-run-unit row (nothing rolled back while the owner's liveness byte is held; a writable opener fences the live
  holder's last completed statement, and the holder's next statement adopts page 2); the committed meta — the same tree —
  for the promotion-source and fence-without-retirement rows, completed by the writable opener's retirement; the committed
  meta for the stamp-claim row (the live statement's page 2 names its own stamp on the page the dead statement's write survived
  under, R3 refuses it, and no record of either WRITE is reported present), and the work slot — the completed promotion plus
  the live run unit's statement — for the promoter's-death row; the work slot for the torn-committed-slot row (the other committed slot is the
  committed meta, and the work slot, synced before the tear, is a DESCENDANT that verifies); the committed meta (= the last
  promotion) for the lost-writes row unless every listed page verifies, and for the torn-fresh-page and torn-work-slot rows,
  with the rejected ledger's pages in the FREE tree after the fence; '30' at the OPEN for both committed slots torn; for the
  INPUT-then-writable row, the reader's statements walk the committed tree until the writer's fence lands and page 2's tree
  from then on, never the rejected tree; and in the transaction column, after the adoption, every before-image
  of the dead owner re-applied by the first entry — an OPEN's R6 step 5, a live run unit's coherent entry, or a reader's
  OPEN, which settles the dead owner through a writable handle of its own (2.2.1.10) —
  whichever comes first (the third-run-unit row: by the live holder's next statement if it comes before the OPEN, else by
  the OPEN, with the live holder's own records untouched either way) — with the file
  reading back a consistent tree in every cell, and every writable-handle cell ending with the committed meta (the
  fence's slot) and page 2 naming the adopted state (the other committed slot holds the meta the fence superseded);
- the statement's atomicity: a medium that refuses the n-th write of a statement leaves the file at the previous statement
  and the statement at '30';
- the layout: a golden hex dump of an empty relative store and of an empty indexed store with two keys (the three meta pages
  byte for byte), and the page checksum detecting a single flipped bit in every page kind;
- the engine's tree: a property test of insert/delete/seek/next/prev against a `SortedDictionary` model under every key order,
  including composite keys, overflow values and splits and merges at every level (`BTreeModelTests`, with the shape
  and I/O counts of 2.2.1.4 and 2.2.1.11 in `BTreeShapeTests` and a tree statement killed, killed just after and refused at
  each of its writes in `BTreeCrashTests`); a writer's coherent entry that adopts another run unit's page 2 reads the
  LEDGER tree whole (it is resident: allocation needs its released pages, R6 step 3 its fresh ones), at most the
  checkpoint's few pages;
- the transaction: two run units on one file, each under APPLY COMMIT, interleaving WRITE, REWRITE and DELETE on disjoint
  records; A's ROLLBACK restores A's records to A's last COMMIT and leaves B's as B left them; A's COMMIT then B's ROLLBACK
  restores B's; a run unit that CLOSEs and then ROLLBACKs restores the state at its last COMMIT; a first change under
  commit control refused at its n-th write: the run unit holds no liveness byte afterwards, page 2's
  `transaction mint` lies above the id it drew, and another run unit's first change draws the next id with no wait and no
  refusal; the same with the refused run unit killed instead of alive, and with its claim write refused (the mint
  unmoved, the byte given back, the other run unit draws the same id); a byte a stranger holds is skipped and the id above
  it drawn;
- the transaction's locks: A under APPLY COMMIT DELETEs K5 without a READ, B (not under commit
  control) WRITEs a record with prime key K5 → '51', and after A's ROLLBACK the file holds A's K5 as it was at A's last
  COMMIT; A WRITEs K1, B's READ K1 → '51' and READ IGNORING LOCK → the record, B's REWRITE K1 → '51'; A REWRITEs K1's unique
  alternate key from X to Y, B WRITEs K2 with X → '51', B WRITEs K2 with Y → '22'; A DELETEs K1 (unique key X), B WRITEs K2
  with X → '51', A ROLLBACKs → K1 reads back under X and K2 does not exist; the same four with B in the same run unit through
  a connector no APPLY COMMIT names; A's COMMIT releases every lock and B's refused statements then succeed; a transaction of
  300 changed records answers no '53' or '54'; **every holding is found**: A REWRITEs K1's unique key X → Y
  then Y → Z, and A WRITEs K8 with W then DELETEs K8, then COMMITs (or ROLLBACKs): B's WRITE with Y, and with W, answers
  '00' (no '51', no loop) and the HOLDINGS tree is EMPTY; the same with A killed instead and B's statement rolling A back;
  and the check that after EVERY statement of every scenario the HOLDINGS tree's key set equals the union of the
  TRANSACTIONS tree's UNDO trees' key sets (walked by the test through the trees, not through the engine's own
  enumeration);
- the dead owner: A under APPLY COMMIT DELETEs K5 (unique alternate key X) with no READ and is killed (the
  test medium and lock host release A's handle: its liveness byte; its K5 and X holdings stay in the file); B, not under
  commit control and live with the file open, WRITEs K5 → the entry rolls A back first, so K5 exists again with X and the
  WRITE answers '22'; B WRITEs K7 with X → '22'; B READs K5 → the record as at A's last COMMIT; the same with A's REWRITE of
  K1's unique key X → Y and B's WRITE of K2 with X ('22' after the rollback, not '00'); an INPUT connector of a third run unit
  entering between A's death and B's statement rolls A back first and finds K5 present; and
  a WRITE of B's that found no dead transaction (A's byte held, A alive and idle) answers '51';
- the holder's death at every point of another statement: the same A (DELETE K5, unique value X, idle) is
  killed, in turn, after B's entry probe found it alive, after B's region test, after B's holdings lookup, after B's claim,
  between two of B's page writes and after B's page 2 — the test lock host releasing A's byte at exactly that point — for
  B's WRITE K5 and B's WRITE K7 with X: the answer is '22' (A rolled back at B's test) or '51' (A alive at B's test; the
  next entry rolls A back, and B's RETRY then answers '22'), never '00'; K5 reads back as at A's last COMMIT in every case;
  and no record B wrote is ever overwritten by A's rollback (B's WRITE K9, unrelated, in every window: '00' and present
  afterwards). A holds nothing in the region but its liveness byte (its K5 and X locks are holdings, 2.2.1.10), so the
  region's release order plays no part (2.2.1.17's table of a holder's death);

**2.2.1.13 The coherence predicate, the codecs and the page cache.** The keyed connector's coherence
(`StoreHandle.Coherent`) asks `HostFile.AdmitsAnotherRunUnit` (2.2.1.7). `HostFile.AdmitsAnotherWriter` is the sequential
organization's question, "may another WRITER exist": `HostFile.OpenConnectorWriteStream` (the unbuffered shared append stream),
`EnsureReaderCoherent` (the reader's re-seek), `ReleaseRecord`'s ordinal (counted off the medium), the
EXTEND's mint seed and the journal's lock tests (2.2.2.4) ask it.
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

*The size of the caches* (`StoreMemory`). All stores of a process share one memory with one limit: the smaller of 256 MiB and an
eighth of `GCMemoryInfo.TotalAvailableMemoryBytes`, or what `WISEOWL_COBOL_STORE_CACHE` says. A cache takes pages as it reads them, up to 1,024 (4 MiB). Beyond that it grows only when a page is read again
that left the cache recently, for only then does more memory save reads: a pass over a large file leaves it as small as it was. Under memory pressure (`GCMemoryInfo.HighMemoryLoadThresholdBytes`)
nothing grows beyond the 1,024. At the limit 64 pages at a time come from the store whose oldest page was used longest ago, which is the least recently used page of all stores. Changed nodes, which no page on the medium has,
count as pages. The pages with slots of a relative file (2.2.1.20) are pages of the same cache. While a cache may not grow, a page with slots that is read for the first time is not kept: the READ takes the one slot from
the medium and the page is remembered, and a second use soon brings it in. So a random pass over a file larger than the memory costs one short read a record and displaces nothing. A page moves to the front of the
order of use only when an eighth of the cache has been used since it did, which saves a hit three writes to memory. The number of changed nodes that makes a checkpoint due is a constant (2,048), or half of a smaller memory: it does not grow with the cache, because a checkpoint's length is what a statement and the OPEN after a failure wait for.

**2.2.1.14 Where the engine lives.** The page layer and the ledger over `IPageMedium`:
`src/WiseOwl.Cobol.Runtime/IO/Store/` — `PagedFile`, `MetaPage`, `PageHeader`, `PagePointer`,
`Ledger`, `HandlePageMedium`, `PageCache`, `RunUnitPageMedium`, with the values its meta page records (`FixedFileAttributes`,
`KeySegment`); it uses the host
adapter `IO/Host/` and no type of `IO/` itself — with the simulator and its cases (the crash
matrix) under `tests/WiseOwl.Cobol.Tests.Unit/Store/`. The B+ tree over it:
`BTree`, `PagedTree`, `ResidentTree`, `BTreeCursor`, `BTreeNode`, `ValueStore`, `IKeyOrder`, `KeyOrders`, `OverflowChain`, with the LEDGER a resident tree and the FREE
set the FREE tree, and its model, shape and crash cases beside the page layer's. The two organizations: `RelativeConnector`
over `RelativeStore` and `IndexedConnector` over `IndexedStore`, both stores in `IO/KeyedStore.cs` over the
engine handle `KeyedStore`, with `KeyedStore.Change` the one multi-tree statement and
`PageMediumObserver` the one fault seam. The keyed lifecycle is written ONCE, in `KeyedConnector`
(`OpenCore`/`CloseCore`/`Attach`/`Detach`/`BeginStatement`/`InStoreMutex`), over the handle's `StoreHandle.Coherent`. The connector-level
crash, refusal and interleaving cases are
`tests/WiseOwl.Cobol.Tests.Unit/RelativeEngineTests.cs` and `tests/WiseOwl.Cobol.Tests.Unit/IndexedEngineTests.cs`, over `PageMediumObserver`. Page-granular coherence:
`StoreTable`, `KeyedStore`, a reader's entry through a shared
mutex, `PagedFile.Enter(exclusive)`, and the reader's re-adoption under the mutex, `KeyedConnector.Detach`, with the connector-level coherence cases in
`tests/WiseOwl.Cobol.Tests.Unit/StoreCoherenceTests.cs`.

**2.2.1.15 Who writes what, who reads what.** Every persistent structure of the
format and every in-memory state the rules depend on, its writers (the rule, the moment, the mutex) and its readers (and what
each reader relies on). A change to any rule above is checked against this table; a row with a reader no writer serves, or a
writer no reader expects, is a design defect.

| Structure | Written by | Read by |
|---|---|---|
| **Committed slots, pages 0 and 1** (one is the committed meta C, the other the slot the next promotion takes) | R5 only: every promotion — CLOSE, `CloseAll`, COMMIT, the checkpoint (R2's ceiling or 1 024 ledger pages), R6's fence — writes the slot that does NOT hold C, after a data sync and before a second sync; an ordinary promotion copies the work meta with `committed generation` := its generation, the fence copies the ADOPTED meta with generation and `committed generation` := G + 4 097. Under the exclusive mutex for a coherent connector; a NO OTHER connector has nobody to exclude. | R6 at OPEN (the higher valid generation is C, unless page 2 stands in for a lost newer slot; `MetaPage.Describes` for the fixed attributes takes the same decision, `MetaSlots.Basis`); 2.2.1.7 never (a live statement reads page 2 only). Readers rely on: a slot that validates names a tree whose every page is durable (R5's first sync) and untouched since (R1, R4). |
| **Work slot, page 2** | Every statement that changes the file (the retirement included), TWICE under the mutex: the CLAIM before its first page write (`stamp mint` := its generation, the other mints advanced past what it will mint, everything else as read; a promotion's claim also sets PROMOTING, a COMMIT's sets `committing`, and the fence's claim rewrites page 2 to the adopted meta at generation F) and the completion LAST, after its data, FREE-tree and ledger pages, with generation := its claim and `committed generation` := its base (PROMOTING clear); a NO OTHER connector writes only the completion; `OPEN OUTPUT`/creation writes the initial three pages. Under the exclusive mutex (coherent) or none (NO OTHER). Never by a promotion's slot write itself and never by an INPUT connector. | R6 at OPEN (classified DESCENDANT / PROMOTION SOURCE / FOREIGN by base and generation against C's G; the mint and the flag play no part); 2.2.1.7 at every coherent statement (one read; the roots adopted when `generation` differs from the one last seen, the next claim raised when `stamp mint` is above it, the promotion completed when PROMOTING is set). Readers rely on: a page 2 written while the mutex was held names a complete tree (a claim changes no root; a completion's pages landed first), and a torn page 2 fails its checksum. |
| **`generation`** (in page 2 and the slots) | Each completed statement: its claim; the fence: G + 4 097; a promotion copies it. | 2.2.1.7's comparison with the generation last seen; R6's classification; R3's stamps are drawn from it. Relies on: R2's ceiling (no history claims above its base + 4 096) and the fence (every history starts above the superseded one), so no (page, generation) pair repeats. |
| **`stamp mint`** (page 2 only) | The claim of every changing statement under the mutex, before its first page write: one above the highest of the generation last seen, the mint and the store's own last claim (a NO OTHER connector's claim is the memory alone); the completion and every promotion copy the claimed value. | 2.2.1.7 at every coherent writer's entry (a mint above the generation last seen means a dead or refused attempt stamped pages under it; the next claim goes above). Relies on: the claim landing before any page carries its stamp (the write order within one statement, under the mutex), and the memory keeping a refused claim for the connector that made it. |
| **PROMOTING** (page 2's flags bit 0) | Set by a promotion's claim; cleared by its retirement's page 2 (R5), by a COMMIT's reversal statement (which IS that COMMIT's retirement) or by an unwind (an unlanded COMMIT's claim). | 2.2.1.7 at every coherent writer's entry and R6 at OPEN (set under a free mutex = the promoter died or was refused: both slots are read; landed → completed, unlanded → run again or, for a COMMIT, unwound). Relies on: the promoter holding the mutex from the claim to the retirement's page 2 while it runs, so nobody else wrote page 2 in between; a promoter that answered '30' released it with the flag set, and the slots say what it had done — a COMMIT refused at its sync 2 reverses before it releases, so a flag beside a landed slot is never an unacknowledged COMMIT's. |
| **`committing`** (page 2 and the slots) | A COMMIT's claim sets it to the transaction's id; the slot write carries it; the fence's claim copies the adopted C's (0 for an adopted W); the retirement that removes the entry clears it; a reversal clears it; an unwind clears it; every other page 2 copies it as read (0 in the steady state). | R5's restart rule and R6 step 4 (an unlanded COMMIT's claim is unwound; a landed one's retirement removes the entry it names). Relies on: it is meaningful only in a committed slot — in page 2 it is a claim — and an entry whose owner is dead is rolled back unless the committed slot names it, which the restart resolves before the dead-owner step probes anything. |
| **The UNACKNOWLEDGED mark** (in the run unit's memory, per physical file) | Set by a COMMIT whose sync 2 was refused and whose reversal was then refused too (a page write or its promotion's sync); cleared by the first promotion of this run unit on the file whose sync lands. | This run unit's ROLLBACK (item 8's, or the termination path's): the reversal again if page 2 still carries the entry under the flag, then a promotion of page 2, the answer by its sync; '30' when the entry is gone and this run unit did not remove it. Relies on: the operating environment holding the COMMIT's slot as C until a higher slot lands, so a successful sync of any descendant of the reversed state settles the medium on the rollback. |
| **`committed generation`** (the base) | A promotion sets it to its generation in the slot; the retirement copies the promotion's generation into page 2; every later statement copies page 2's. | R6 (DESCENDANT = base equals G); the ledger's meaning (pages allocated since the base). |
| **`release mint`, `transaction mint`** | The CLAIM of the statement that mints an ordinal or begins a transaction (in the store's memory; on page 2 under the mutex, before its first page write) and its completion; promotions copy them. | WRITE/REWRITE (the next ordinal), the first change under commit control (the next transaction id, DRAWN by taking its byte; a held byte is skipped). A rejected history's values are discarded with it: an ordinal re-minted orders only the live tree; a transaction id is never written without its byte having been taken first, so a stranger's held byte is skipped, never contended. |
| **`page count`** | The statement that grows the file, in its completion; promotions copy it. | Allocation (growth). A page written past it by a dead or refused statement is reached by nothing and reused by the next growth. |
| **Root pointers** (prime/record tree, alternate trees, FREE, LEDGER, TRANSACTIONS) | The statement that path-copies that tree, in page 2; promotions copy them. | Every tree walk, through R3's stamp check. |
| **The LEDGER tree** | Every statement, path-copied, written after its data and FREE-tree pages from the reservation (R2); the retirement writes the post-promotion ledger (the promoted ledger's fresh entries dropped, its released and freed pages gone to the FREE tree, the promoted ledger's own pages `freed` — the committed slot references them until the next promotion, R4 — and the retirement's own new pages fresh). | R6 step 3 (every `fresh` page verified before a DESCENDANT is adopted); the retirement (what to move); the allocator (released pages); R4 (freed pages quarantined). Relies on: the ledger root in the meta the reader holds names a ledger whose own pages verify by stamp. |
| **The FREE tree** | The retirement (adds the retired pages and, at a fence after a rejection, the rejected ledger's never-committed pages); an allocation that takes a batch of its lowest pages (path-copied by the taking statement). | The allocator, after the in-memory ledger's released pages and before growth. Relies on: a page in the committed FREE tree is referenced by no slot's tree (the older committed slot is dead once a promotion's second sync completed, R5). |
| **Data pages** (internal, leaf, overflow) | The statement that changes them, always to a page neither slot's tree references (R1), stamped with the statement's generation, before page 2. | Every statement through stamped pointers (R3: checksum, `self`, generation); R6 through the ledger's `fresh` list. |
| **The TRANSACTIONS tree and the UNDO trees** (an UNDO tree: (kind, identity) → R: the before-image; V: the entry alone) | The first WRITE/REWRITE/DELETE of a run unit under commit control on the file (the entry), each later such statement (the before-image under R unless present, a V entry per unique value freed, in the same statement as the change), COMMIT (its promotion's retirement walks the UNDO tree, removes the entry and the holdings the walk listed, and releases the UNDO pages, after the slot write that decided it; a reversal does the same but re-applies the images), ROLLBACK and the dead-owner rollback (the same walk: the R images re-applied, every key removed from the HOLDINGS tree, the entry removed) — all ordinary statements under R1-R3. | ROLLBACK, COMMIT's retirement and the dead-owner step at every writable connector's coherent entry and at R6 step 5 (which transactions exist, whose owner is dead by the liveness byte; read only when page 2's transactions root is not empty; the walk is the ONE enumeration of a transaction's holdings). Relies on: a before-image exists for every change that completed (same statement); every identity and unique value a rollback restores or frees is an entry here AND a holding in the file (the next row), so no writer passes it while the owner lives and none after its death without the rollback running first, and nothing is left in the HOLDINGS tree once the walk has run. |
| **The HOLDINGS tree**: (kind R record identity / V unique key value, ordered by the file's key orders: `HoldingsKeyOrder`) → transaction id — the file's INDEX, by identity, of every open transaction's UNDO entries | The statement that changes a record under commit control (its identity and every unique value it frees, in the same statement as the change and the UNDO entries with the same keys); COMMIT's retirement, ROLLBACK, a reversal and the dead-owner rollback remove the keys their UNDO walk listed, in their statement. Path-copied like every tree; its root in the meta page. Invariant: its key set = the union of the UNDO trees' key sets after every statement. | The lock test of READ (not IGNORING LOCK), WRITE, REWRITE and DELETE of every connector, under the mutex, when page 2's holdings root is not empty: own transaction → proceed; another's → its owner's byte probed at the test ('51' held; free → rolled back there, then the test again). Never enumerated by transaction: it has no such index, and needs none. Relies on: a holding is written by the same statement as the change it protects and the UNDO entry that lists it, and is removed only by the walk that restores or commits it — so the set of identities a rollback touches IS the set the test refuses, whatever the operating environment did with the owner's handle, and a holding never outlives its transaction (the leak, and the endless rollback of an entry-less transaction it caused at the next lock test). |
| **The transaction-liveness byte** (2^62 + 2^61 + id mod 2^60) | Taken exclusively through the owner's writable handle when the transaction is DRAWN — before its id is claimed and before the entry is written, in the same statement; kept with the handle a CLOSE under commit control keeps, and moved by the connector's re-OPEN to its own handle inside the attach's mutex hold (shared on a handle that cannot hold it exclusively; 2.2.1.10 As built (3)); a held byte is skipped and the next id tried; given back at COMMIT after the entry's removal and its promotion, at ROLLBACK after its statement, by a first change refused before its page 2 (no entry carries the id), and by the operating environment when the owner dies. | The dead-owner step (every writable coherent entry, R6 step 5), the lock test that meets another transaction's holding, the drawing of an id and `CloseAll` (held = alive; a run unit probes only other run units' transactions). Relies on: a transaction visible in the tree has its byte held by a live owner or by nobody, never by a stranger — the byte was taken before the id was claimed or written, and a held byte is never drawn. |
| **The record-lock region** (2^62 + 2^60; a record identity) | READ under automatic locking (the commit posture's READ locks included); the explicit postures; released by UNLOCK/CLOSE for explicit postures and ONLY by COMMIT, ROLLBACK and termination for the commit posture; published through the holder's handle. A change under commit control publishes nothing here: its lock is its holding (the row above). | READ, REWRITE, DELETE and WRITE of every other connector, at DOC-A.1-104's point of their order, beside the HOLDINGS lookup; `IGNORING LOCK` bypasses both for READ. No ceiling for the commit posture's READ locks (DOC-A.1-154/155). Relies on: nothing a rollback restores is protected here, so a lock lost with a dead handle protects nothing that outlives it. |
| **The store mutex and the Table 19 column bytes** | Taken for every statement and the OPEN of a coherent connector, exclusive through a writable handle and shared through a reader's. | The same. |
| **The page cache, the generation last seen and the store's own last claim** (in memory, one `KeyedStore` per physical file per run unit) | The cache: filled by reads, DROPPED by 2.2.1.7 when page 2's `generation` changed; the generation and mints last seen: set at OPEN (page 2's, adopted or not) and at every adoption of page 2 and every own statement; the own last claim and the mints it advanced: recorded at the claim, whether or not the statement completes. | Every statement of every connector of the run unit on that file; every page 2 the store writes is written from this memory. Relies on: within the run unit there is one store, so a sibling's change is visible instantly, and a refused statement's claim is remembered by the store that made it until the store is detached — after which page 2, written from the memory by the CLOSE's promotion, carries it. |

**2.2.1.16 Every crash point.** For each path that writes, a process death BEFORE and
AFTER each write and each sync: the state the medium holds (a process death keeps every write handed to the operating
environment, in order; a POWER LOSS keeps an unordered subset of the unsynced ones and is the second column's variant),
the rule that recovers it, and why the bar holds — the file reads as the state after the last COMPLETED statement, never
torn, and an active APPLY COMMIT transaction whose owner died is rolled back (§2023:9.1.18.5). "Next writer" is the first
coherent statement through a writable handle in any live run unit (2.2.1.7); "OPEN" is R6. Every row's outcome is a cell
of 2.2.1.12's matrix or of its R-tests; a row with none would be a design defect.

| Path | Death before / after | State on the medium (process death; power-loss variant) | Recovered by | Why the bar holds |
|---|---|---|---|---|
| A changing statement (coherent) | before its claim | nothing written; page 2 = the previous statement | nothing to do | the previous statement is the last completed one |
| | after the claim, before any page | `stamp mint` above `generation`; no page carries the claim | next writer: claims above the mint (no drop); OPEN: a DESCENDANT, adopt, fence | no page changed; the claim named a generation nobody else will stamp |
| | after some data, FREE-tree or ledger pages, before page 2 | pages stamped with the claim on pages no slot references; page 2 = the previous statement | next writer: claims above (R3's corollary); OPEN: a DESCENDANT (the previous statement's ledger lists none of the dead pages), adopt, fence; the dead pages stay allocatable, since the reservation never took effect (`released`/FREE-tree entries unchanged); grown pages beyond `page count` are reused by the next growth. Power loss: the same, or page 2 torn → FOREIGN → C (the statements since the last sync, the accepted loss) | the dead statement's change is invisible (R1: its pages are reached by no pointer page 2 names) and its stamp is never reissued |
| | after page 2 | complete | none | it IS the last completed statement |
| A changing statement (NO OTHER; the claim in the store's memory) | as above, the claim being a memory write | as above | this run unit's own next statement, CLOSE included, claims above the memory; OPEN: the fence lies above every stamp (R2's ceiling) | as above |
| A promotion (CLOSE, checkpoint, COMMIT, `CloseAll`) | before the claim | nothing | nothing | — |
| | after the claim (PROMOTING set), before or after sync 1, before the slot write | page 2 = the meta being promoted, flagged; slots unchanged | next writer: R5 restarted from page 2 (both slots read, the lower written, both syncs, the retirement); OPEN: a DESCENDANT (base = C's generation), adopt, fence | the state being promoted is the last completed statement's; the flag is the only change |
| | after the slot write, before sync 2 | the slot names page 2's generation (in the operating environment's cache); power loss: the slot torn or absent → the other slot is C | next writer: R5 restarted — the slot is left as it is, the syncs run, the retirement follows; OPEN: the PROMOTION SOURCE (slot valid) or a DESCENDANT (slot absent or torn), adopt, fence | the committed slot's pages were synced before it (sync 1); a torn slot leaves the other whole |
| | after sync 2, before any retirement page | as above, durable | as above | as above |
| | during the retirement, before its page 2 | retirement pages on no-slot pages, stamped with its claim | next writer: R5 restarted — the retirement claims above the dead claim and stamps its pages afresh; OPEN: the PROMOTION SOURCE, C adopted, its fence re-runs the retirement from C's ledger (whose own pages R4 kept) | the promoted state is durable and whole; the retirement's pages were reached by nothing |
| | after the retirement's page 2 (flag clear, base = the promotion) | complete; CLOSE's third sync may be unlanded (power loss: the retirement's few pages → the PROMOTION SOURCE, as above) | none / OPEN as above | — |
| A CLOSE that owes no promotion (no statement completed since the store's last promotion, its OPEN's fence included; 2.2.1.7): ONE sync, no write, no read | before the sync / after it | nothing written; page 2 = the last promotion's retirement, untouched | nothing to do; OPEN: a DESCENDANT or C as the state was | nothing changed, so the last completed statement is what it was. A sync the host REFUSES is the CLOSE's '30' (§2023:9.1.13.6 GR1), never '00': the program must not believe a file durable that the host refused to flush (`PagedFileCrashMatrixTests`' `CloseUnchanged` path) |
| The fence (R6 step 4; a promotion of the ADOPTED meta at F) | the same six points | the claim rewrote page 2 to the adopted meta at F (C's content after a rejection), so page 2 holds no rejected slot from the moment the fence began | the next OPEN: before the slot landed, a DESCENDANT of C with generation F (its `fresh` pages are C's own, present) and a fence at the same F (harmless when repeated; the retirement claims above the dead one's mint); after it, the PROMOTION SOURCE. A live INPUT reader adopts page 2 when its generation becomes F — the same tree it held | the fence changes no record; the superseded history's stamps lie below F (R2) and are never reissued |
| COMMIT (2.2.1.10): the promotion with `committing` = t — the claim → sync 1 → the slot write → sync 2 → the retirement that removes t's entry and holdings → the byte and READ locks given back | before the claim | the entry, the UNDO tree and the holdings stand; the owner is dead (the byte free) | the dead-owner step (next writer or OPEN) rolls it back | the COMMIT never began; §2023:9.1.18.5's rollback applies |
| | after the claim, before the slot write (before or after sync 1) | page 2 flagged with `committing` = t; the slots unchanged; the entry stands | next writer: the restart rule finds no slot naming page 2's generation and `committing` = t → UNWINDS the claim, then the dead-owner step rolls t back; OPEN: W is a DESCENDANT with the flag → the fence writes `committing` 0, step 5 rolls t back. Power loss: the same, or page 2 torn → FOREIGN → C (which carries the entry → rolled back) | the one durable write never happened, so the COMMIT is "not at all": the run unit never saw a result, and §2023:9.1.18.5's "rolled back" is the outcome |
| | after the slot write, before sync 2 | the slot names page 2's generation with `committing` = t (in the operating environment's cache); the entry stands in both trees | next writer: the restart finds the slot landed → completes (syncs, the retirement removes t); OPEN: the PROMOTION SOURCE → C (`committing` = t) → the fence's retirement removes t. Power loss: the slot survived → as OPEN above; the slot torn or absent → the other slot is C, W (the claim) a DESCENDANT with the flag → unwound and rolled back | whole or not at all, decided by the slot alone (the same durable write that decides every promotion); either outcome is a consistent tree and the standard fixes neither for a run unit that died inside its COMMIT |
| | after sync 2, before the retirement's page 2 | durable with `committing` = t; the entry stands; the owner may have been told success or died first | next writer: completes the retirement (removes t); OPEN: PROMOTION SOURCE → fence → retirement removes t | committed: the durable write landed and nothing rolls back an entry the committed slot names (R5's restart rule, the `committing` row of 2.2.1.15) |
| | after the retirement's page 2, before the byte is given back | complete; the byte is freed by the handle's close | nothing (no entry to roll back; the step probes only entries) | — |
| COMMIT, sync 2 REFUSED and the owner alive (the reversal, 2.2.1.10 region 3): the reversal statement → its promotion (claim, sync, slot, sync, retirement) → the answer | during the reversal statement, before its page 2 | the slot landed in the operating environment, flagged with `committing` = t; page 2 = the claim; the entry stands; reversal pages on no-slot pages | next writer: the restart finds the slot landed → completes the retirement (removes t); OPEN: the PROMOTION SOURCE → C → the fence finishes it | committed; the owner died inside its COMMIT, untold, so either outcome is a consistent tree the standard does not choose between (the row "after the slot write" above) |
| | after the reversal statement's page 2 (base = the COMMIT's generation, flag clear, t rolled back), before its promotion's slot lands | C = the COMMIT's slot (t named); page 2 = a DESCENDANT of it holding the pre-COMMIT records, no entry | next writer: adopts page 2 (generation moved) — the reversed tree — and, when the reversal's promotion claim had set the flag, runs that promotion again (a checkpoint); OPEN: W a DESCENDANT of C, verified → adopted → fence → durable rollback; power loss tearing a reversal page → C → the fence finishes the COMMIT | rolled back wherever the reversal's pages survived; committed where a power loss lost them — again untold; and once the reversal's slot syncs (the next row) only the rollback survives |
| | after the reversal's promotion landed and synced | both slots durable, the reversal's the higher; or the COMMIT's lost: the same meta | OPEN: C = the reversal; the retirement as any | rolled back: what the owner was told ('30'), for every later crash |
| ROLLBACK (one statement), and the dead-owner step (the same statement run by another run unit) | before its page 2 | the entry and the UNDO tree stand; some restored frames on no-slot pages | the dead-owner step redoes it (idempotent); a live run unit refused mid-way ('30') is in §2023:9.1.13.1's permanent error with its transaction intact | nothing of the half rollback is reachable (R1) |
| | after its page 2 | the records are as at the last COMMIT, the entry and its holdings gone; the READ locks go with the handle | none | the state is a completed statement's |
| ROLLBACK on a file marked UNACKNOWLEDGED: the reversal if page 2 still carries t, then a promotion | at any point | as the reversal rows above | as the reversal rows above | the answer was not yet given; whichever state the medium keeps is one the owner was never told the opposite of |
| A transaction's first change (the byte taken, then one statement: the entry, the UNDO tree, the record) | before page 2 | no entry; the byte went with the handle | nothing | the change is invisible; an entry is never visible without its byte having been taken first |
| `OPEN OUTPUT` (creation, 2.2.1.4: over a file of 0 bytes page 2 first → sync → the two slots; else the empty meta at N into the slot not holding the previous committed meta → sync → page 2 (→ sync, over a file longer than three pages) → the other slot → `SetLength` to three pages → sync) | before the commit slot's write was handed over (the reads included) | the previous file, untouched | the next OPEN finds the previous store (or, over a file with no store, answers '30'); OPEN OUTPUT recreates | the creating OPEN never began to change the file |
| | after the commit slot's write, at any later point | the commit slot holds the empty store at N, the higher generation; page 2, the other slot and the length as far as the creation got (an old page 2 is FOREIGN: its base is not N) | the next OPEN adopts the EMPTY store and fences it; power loss before the commit's sync: the slot lost → the previous file; after it: the empty store | §2023:14.9.27.4 GR18's file "contains no records"; the previous store's pages past three are reached by nothing and carry stamps below N |
| Growth (a write at `page count`) | between the write and page 2 | the file is longer than `page count` | the next growth writes the same pages | pages past `page count` are reached by nothing |
| Every sync point, power loss between two | — | the unsynced statements, or some of them | R3 refuses a lost or torn page at its read; R6 falls back to C when W fails | 2.2.1.2's contract: at most the statements since the last sync are lost, and never a torn state |

**Every statement REFUSED part-way, and every continuer.** A host refusal — a full
medium, a quota, a revoked handle — at the n-th write of each path that writes, the run unit ALIVE afterwards (in §2023:9.1.13.1's
permanent error for a record statement, DOC-A.1-105: every later statement on that connector replays the status and touches
nothing, until CLOSE); then the SAME connector's next statement, its CLOSE and the next OPEN, and ANOTHER connector's next
statement. A refusal differs from a death in exactly two things — the run unit keeps its memory and its handle, and it is told
— and every row is decided by the claim in memory, the drawn byte, the holdings in the file or the
slot (`committing`).

| Path refused at | The file after the refusal | The same connector's next statement · its CLOSE · the next OPEN | Another connector's next statement |
|---|---|---|---|
| A changing statement (coherent), at its CLAIM write | nothing changed; page 2 = the previous statement; the memory's claim raised, wasted | '30' replayed, nothing touched · CLOSE: when a statement completed since the store's last promotion, promotes, its claim above the memory, and retires; when none did, only syncs (2.2.1.7), since the wasted claim reached no page; the condition ends either way · OPEN: the fence | its entry finds page 2 unchanged and claims from page 2; the wasted claim never reaches a page |
| A changing statement (coherent), at a data, FREE-tree or ledger page | page 2 holds the claim (mints raised, roots unchanged); pages under the claim on no-slot pages; a drawn byte given back | '30' · CLOSE: when a statement completed since the store's last promotion, the promotion claims above (memory and page 2 agree); when none did, only syncs (2.2.1.7), and page 2's raised mints serve the next claim; the refused pages stay allocatable either way (the reservation never took effect) · OPEN: the fence | claims above `stamp mint`; a first change draws above the claimed `transaction mint` |
| A changing statement (NO OTHER), at any page | the memory's claim raised; page 2 unchanged | '30' · CLOSE: when a statement completed since the store's last promotion, the promotion claims above the memory and writes page 2 from it, so the retirement never re-stamps the refused pages; when none did, only syncs (2.2.1.7): page 2 is that promotion's retirement, no retirement runs, and the next OPEN's fence lies above the refused pages' stamps (R2's ceiling), as after a death · OPEN: the fence | none exists |
| A transaction's first change, at any page | as the row above; the byte given back; no entry, no holdings | '30' · the fatal condition's unconditional ROLLBACK (§2023:14.6.13.1.3 GR8) finds no transaction · CLOSE / OPEN as above | draws the next id from the claimed mint; a byte still held is skipped |
| ROLLBACK, at any page | the entry, the UNDO tree and the holdings stand; restored frames on no-slot pages | '30' · the unconditional ROLLBACK is refused again while the medium refuses, and the run unit terminates (item 8): the dead-owner step restores when the medium allows · CLOSE: promotes the state with the entry, keeps the handle · OPEN: R6 step 5 | its lock tests meet the holdings: '51' while the owner lives; rolled back at the test or the entry once it is dead |
| COMMIT, at its claim, sync 1 or its slot write | the claim with `committing` = t may stand (flag set), the slot does not; the transaction intact; the COMMIT unsuccessful | the unconditional ROLLBACK: its entry unwinds the claim (no slot, `committing` = its own) and restores from the intact UNDO tree · CLOSE: its promotion's entry unwinds first · OPEN: a DESCENDANT with the flag → the fence writes `committing` 0; step 5 rolls t back if its owner is dead | its entry unwinds the claim (R5's restart rule) and proceeds; t stands, held by its live owner |
| COMMIT, at sync 2 (UNACKNOWLEDGED) | the slot in the operating environment (every live run unit reads it as C), the medium's state unknown; the COMMIT, still holding the mutex, REVERSES: the retirement-as-rollback statement, then a promotion of the reversed state | reversal landed and synced: the COMMIT answers '30', the unconditional ROLLBACK finds no transaction on the file, and every future reads the rollback · CLOSE and OPEN: ordinary. Reversal refused (a page write, or its promotion's sync): the file is MARKED; the COMMIT answers '30'; the unconditional ROLLBACK reverses again if the entry still stands under the flag, promotes page 2 as it stands and answers by the sync — '30' while it is refused, '00' once one lands, and '30' if the entry is gone without this run unit's doing; the termination path's rollback the same · OPEN: R6 finishes a landed COMMIT slot and rolls back anything else | sees nothing while the reversal runs (the mutex); after a refused reversal that left the flag beside the landed slot, its entry completes the COMMIT in the operating environment (it cannot tell), after which the owner's ROLLBACK answers '30' — unknown to the owner, settled by whoever next syncs |
| COMMIT, in the reversal's promotion, before its slot write (the reversal statement landed) | page 2 = the reversed state as a DESCENDANT of the COMMIT's slot, flagged for the reversal's promotion (`committing` 0) | the file is MARKED, as above; the ROLLBACK's promotion runs the flagged promotion again | its entry runs the flagged promotion again (a checkpoint, harmless), which — if its sync lands — settles the medium on the rollback before the owner's own ROLLBACK does |
| COMMIT, in its retirement | the slot names page 2's generation with `committing` = t: committed; the flag stays; the COMMIT reports success | its entry completes the retirement (removes t) · CLOSE: the same · OPEN: the PROMOTION SOURCE → C → the fence's retirement removes t | its entry completes the retirement |
| A promotion (CLOSE, checkpoint, `CloseAll`), before the slot write | the flag set, `committing` 0; the slots unchanged | CLOSE: answers '30' and the connector is closed (a CLOSE ends the condition itself) · a checkpoint: the statement that needed it answers '30' before its own claim; its next entry runs the promotion again · OPEN: a DESCENDANT with the flag → the fence | its entry runs the promotion again (harmless when repeated) |
| A promotion, after the slot write (sync 2 or the retirement) | landed | its entry completes the retirement · OPEN: the PROMOTION SOURCE → the fence completes it | its entry completes the retirement |
| The fence (R6 step 4), at any point | the OPEN is unsuccessful ('30'); the connector is left closed (DOC-A.1-105) | the next OPEN: before the slot landed, a DESCENDANT of C at F with the flag (the fence runs again); after it, the PROMOTION SOURCE (the fence completes it) | the same at its OPEN; a live INPUT reader follows page 2's `generation` only |
| The dead-owner rollback run at A's entry, at any page | B's entry stands; A's statement answers '30' | A: '30' replayed · CLOSE · OPEN as a record statement | the next writer's entry redoes it (idempotent) |
| `OPEN OUTPUT`, at any read, write, sync or the truncation but the last sync | the previous file, byte for byte: the pages written get their previous bytes back (a page the file held only part of too) and a file shorter than three pages its length to the byte, then a sync (§2023:14.9.27.4 GR25, *"the file is not affected"*) | the OPEN answers '30' and the connector stays closed · the next OPEN finds the previous store (or '30' over a file with none) · OPEN OUTPUT recreates | the same |
| `OPEN OUTPUT`, at its last sync | the empty store, committed and truncated; the medium's state unknown | '30' · the next OPEN adopts the empty store | the same |
| `OPEN OUTPUT`, at any refusal above whose UNDO is refused too (a restore write, the length) | not the previous file: every page whose restore landed is back (the undo goes on past a refused one), the rest are the creation's; a commit slot left holding the empty meta at N makes the file the empty store, and one restored with page 2 refused leaves the previous committed store beside a foreign work slot | '30', the file REPORTED REPLACED (`PagedFile.Create`'s `replaced`): what a CLOSE under commit control kept over the previous store ends with it (2.2.1.10) · the next OPEN adopts by R6 | the same |
| Any path, a refused READ (OPEN's meta pages, R6 step 3's verification, a statement's entry, the promotion's read of both slots, the retirement's chains, a tree page) | unchanged by the read; whatever the path wrote before it stands as at a refused write at that point | '30' (§2023:9.1.13.6 GR1): a refused read is no verdict on the page — it never rejects a work slot, never chooses a slot for a promotion, never reads as zeros | the same |
| A changing statement, at its reservation or a write the host refuses because the file cannot grow further (2.2.1.9) | the reservation: nothing claimed, nothing written; a refused write: as a refused write at that point | the BOUNDARY, the file unchanged: a WRITE or REWRITE answers '24' with the invalid key condition (§2023:9.1.14); a DELETE answers '30' with no invalid key condition (§2023:9.1.13.6 GR1: §2023:9.1.13.5 GR4's '24' is a write's, and §2023:14.9.10.4 GR3/GR4 give a DELETE the invalid key condition only for a record the file does not contain); the same connector's next statement that fits succeeds | the same; a promotion, a CLOSE and an OPEN meeting either boundary answer '30' (they have no '24') |
| The reader's re-adoption when the run unit's last writable connector CLOSEs and an INPUT sibling stays (2.2.1.7), a refused read | unchanged by the read; the CLOSE's promotion, when one ran, landed before it | that CLOSE answers '30' (§2023:9.1.13.6 GR1) and the connector is closed · the store keeps the writable meta it holds, its fence OWED: the run unit's next writable OPEN opens it again and fences (R6) | the INPUT sibling's next statement enters as a reader over the trees the store holds: '00' |
| Any path, a sync failure | the medium's state unknown | '30', permanent error; R3 and R6 decide the state at the next read or OPEN, never a torn one | the same |

**2.2.1.17 Every two-run-unit interleaving over one file.** A and B are run units
with the file open; the column "ordered by" names the mutex or lock that serializes the pair and "outcome" the state each
sees. A NO OTHER connector has no row: Table 19's column bytes refuse every other opener, so no second run
unit exists. Two connectors of ONE run unit share one `KeyedStore` and are serialized by `FileRegistry`'s statement wrapping
(2.2.1.7, "Within a run unit") and have no row either.

| Pair | Ordered by | Outcome |
|---|---|---|
| A's statement ∥ B's statement (any two record statements) | the store mutex: exclusive through a writable handle, shared through a reader's — so two readers overlap and a writer waits for every reader | the later writer's entry finds page 2's `generation` moved → adopts page 2 (roots and ledger), drops its cache, claims above the mint; a reader entering after a writer sees the writer's complete tree (page 2 is written last, under the mutex); two readers see the same tree |
| A's statement dies mid-way ∥ B's next statement | the mutex (freed by A's death) + the claim | B finds `stamp mint` above the generation it last saw, claims above it, reuses A's reserved pages under a higher stamp; A's change is invisible |
| A's statement is refused mid-way ('30') ∥ B's next statement | the same | the same; A is in §2023:9.1.13.1's permanent error; was A's statement a first change under commit control, A gave its byte back and B's first change draws from the claimed mint |
| A's statement ∥ B's writable OPEN (R6 + fence) | the exclusive mutex | B's R6 sees a complete DESCENDANT (A's last completed statement), adopts and fences it; A's next statement adopts page 2 (base F), replaces its ledger with the retirement's (its `released` pages moved to the FREE tree) and drops its cache |
| A's statement ∥ B's INPUT OPEN | shared vs exclusive | B reads a complete W; B follows page 2 from then on (generation changes only) |
| A's statement ∥ B's COMMIT (a promotion) or checkpoint | the mutex | A's next statement adopts the retirement's page 2: new base, new ledger, cache dropped; A's own uncommitted changes became durable with A's UNDO tree (harmless, 2.2.1.10) |
| A's promotion ∥ B's promotion | the mutex + R5's read of both slots before the write | each writes the slot holding the lower valid generation; the second never overwrites the first's committed meta; the second's retirement runs on the second's base |
| A's promotion dies between its claim and its retirement's page 2 ∥ B's next statement | the mutex (freed by A's death) + PROMOTING | B completes the promotion (R5 restarted from page 2) before its own work; without the flag B would have continued on the old base and released pages the new committed slot referenced |
| A's statement ∥ B's ROLLBACK (B alive) | the mutex + B's holdings in the file (record identities, deleted identities, freed unique values) | A's statements on B's records answered '51' (RETRY applies); B's ROLLBACK, one atomic statement, restores only B's records; A's completed statements stand |
| A's COMMIT ∥ B's ROLLBACK | the mutex | either order ends with A's changes durable and B's restored; A's promotion carried B's UNDO tree with B's changes |
| A's COMMIT, sync 2 refused (the reversal) ∥ B's statement | the mutex, held by A from its claim through the reversal statement and its promotion | B waits; B's entry then finds page 2's generation moved and adopts the reversed state (A's records as at A's previous COMMIT, no entry of A's), and PROMOTING only if the reversal's promotion was refused part-way (`committing` 0: B runs it again, a checkpoint). B never sees A's landed slot under a flag, so B never completes a COMMIT A was told failed |
| A's reversal refused at a page write (the flag left beside the landed slot) ∥ B's statement, before A's ROLLBACK | the mutex (released by A's refusal) + the slots | B's entry completes A's COMMIT in the operating environment (restart rule: landed → complete); A's ROLLBACK, finding the entry gone, answers '30' — A is told "unacknowledged", which is the truth: the medium keeps the COMMIT if B's or anyone's later sync lands, and the pre-COMMIT state with A's entry (rolled back by the fence) if none does |
| A's reversal landed, its promotion's sync refused ∥ B's promotion | the mutex | B's promotion (its own COMMIT, CLOSE or checkpoint) promotes a descendant of the reversed state; when B's sync lands the medium is settled on the rollback, and A's next ROLLBACK's promotion then answers '00' if its own sync lands — never '00' while the medium's highest valid slot is A's COMMIT's |
| B dies with a transaction ∥ A's next writable statement or OPEN (the death before A's entry) | the mutex + the liveness byte | A's entry finds B's byte free, rolls B back before A's own statement; A's records untouched; B's records as at B's last COMMIT; a second writer entering later finds no entry |
| B dies with a transaction ∥ A's statement already past its entry (the death at any later point of A's statement) | the mutex + B's holdings in the file + the liveness byte probed at A's lock test | A's test meets B's holding and probes B THEN: free → B rolled back inside A's statement before A's change, the test repeated ('22' where the rollback re-created the identity); held → '51', and the next entry rolls B back. An identity with no holding is nobody's and no rollback touches it, so a death after the test cannot reach A's change. The point-by-point rows are in 2.2.1.17's round-4 table |
| B dies with a transaction ∥ C's INPUT statement between the death and A's entry | the shared mutex | C's entry finds B dead (`FindDeadOwner`), lets the shared mutex go, rolls B back through a handle opened for the purpose and enters again; C reads the restored state, as does A after its entry |
| B's transaction begins ∥ A's dead-owner step | the mutex; the byte taken before the entry is written, in B's statement | A probes only entries in the tree; an entry B wrote has B's byte held (B alive) → left as it stands |
| B's COMMIT gives its byte back ∥ A's dead-owner step | B removes the entry (statement) and promotes before releasing the byte | A never sees an entry with a free byte for a live B |
| A's writable OPEN ∥ B's writable OPEN (recovery ∥ recovery) | the exclusive mutex | the second R6 reads the slots and page 2 fresh under the mutex: C = the first's fence F, W = its retirement (a DESCENDANT); it adopts and fences again at F + 4 097 (harmless) |
| A's writable OPEN ∥ B's INPUT OPEN of a crashed file | shared vs exclusive | B before A: B adopts C in memory and follows page 2 from A's fence claim (generation F = the same tree), never the rejected tree; A before B: B reads A's fenced state |
| A's lock test (READ, WRITE, REWRITE, DELETE) ∥ B's lock publication | the record-lock region, publish-then-test | '51' with RETRY outside the statement |
| Both run units' statements ∥ page 2's fields | the mutex | a `generation` change is a complete tree (adopt); a `stamp mint` change alone is a dead or refused attempt (claim above, keep the cache); PROMOTING is a dead or refused promotion (resolve it by the slots and `committing`: complete, run again or unwind); an INPUT connector acts on `generation` only |

**A lock holder's death at every point of ANOTHER run unit's statement.** B owns a
transaction with holdings on K5 (deleted) and the unique value X (freed), is idle and holds no mutex, so its kill can land at
any instant of A's statement. A is any writer (under commit control or not) running WRITE K5, WRITE K7 with X, or WRITE K9
(an identity B does not hold). The one rule: a holding is a page of the file and a rollback touches holdings only, so A's change can be reached by B's rollback only through a holding, and every holding A meets is decided at A's own
test by B's byte at that instant.

| B dies ... | Ordered by | Outcome |
|---|---|---|
| before A's entry | the mutex + B's byte at the entry | A's entry rolls B back; K5 → '22', K7/X → '22', K9 → '00' |
| after A's entry probe found B alive, before A's lock tests | B's holdings in the file + B's byte at the test | A's holdings lookup meets B's holding and probes B then: free → B rolled back inside A's statement, A's conditions evaluated again from the invalid-key conditions on: K5 → '22', K7/X → '22'; K9 meets no holding → '00' |
| between A's region test and its holdings lookup, or between two of A's lookups (a WRITE with several unique values) | the same | the first lookup that finds B dead rolls B back and A's conditions are evaluated again from the start; the region's release order plays no part, since no holding is in the region |
| after A's test found B alive ('51' answered for K5 or X) | the next entry's probe | A's statement changed nothing; the next entry (A's RETRY re-entry, or any writer) rolls B back; A's retry → '22' |
| after A's test met no holding of B's (K9) — before A's claim, during A's writes, after A's page 2 | nothing needed | K9 is nobody's: B's rollback, whenever it runs, restores K5 and re-inserts X and touches K9 never; A's '00' stands |
| while A draws a transaction id (A's own first change) | the claimed `transaction mint` | A draws from page 2's mint upward, above every id ever written; B's freed byte is never re-drawn |
| B held a READ lock only (the region, §2023:12.4.5.9.4 GR4) | the region | the lock goes with the handle; nothing restores a READ, so A's REWRITE of that record proceeds |
| B's COMMIT was refused before its slot write (the flag set, `committing` = B's id) ∥ A's entry | the mutex + the slots | A's entry unwinds the claim; B alive: A's tests meet B's holdings → '51'; B dead: A's dead-owner step rolls B back |
| B's COMMIT landed and its retirement was refused ∥ A's entry | the mutex + the slots | A's entry completes the retirement: B's entry and holdings gone, B's changes committed; A's tests meet nothing of B's |
| B's first change was refused ∥ A's first change | the claimed mint + the byte | A draws the next id with no wait and no refusal |
| A rolls B back at its test ∥ C's INPUT statement | the mutex (C shared, A exclusive) | C waits; after A's page 2, C adopts page 2 and reads the restored state |

**2.2.1.18 Who finds what, and what an answer promises.** The structural test: for every identifier, lock and before-image the format carries, who finds it at COMMIT, at ROLLBACK,
at the dead-owner rollback and at OPEN, through which index, at what cost — a thing nobody finds is a leak, and a thing found
through an index that cannot list it is a defect; and, for every answer a program can be given, what the file holds after
any later crash — an answer the medium can later contradict is a defect.

| Thing | Where it lives | Found at COMMIT (the retirement) by | Found at ROLLBACK and the dead-owner rollback by | Found at OPEN (R6) by | Cost |
|---|---|---|---|---|---|
| a generation / `stamp mint` | page 2; every page header and pointer | copied into the slot; the retirement claims above it | the statement claims above it | the slots' and page 2's `generation`; the fence claims G + 4 097 above all | 0 (fields of pages already read) |
| a transaction id | page 2's `transaction mint`; the TRANSACTIONS tree (id → UNDO root); `committing` | `committing` in the claim and the slot; the entry by key | the entry by key (the owner knows its id; the dead-owner step walks the tree) | the TRANSACTIONS tree walked whole at step 5; `committing` in C and W at step 4 | ≤ 2 pages (the tree); 0 for the fields |
| its liveness byte | the region (2^62 + 2^61 + id) | given back after the retirement | given back after the statement; the dead-owner step probes it per entry | probed per entry at step 5 | one host lock test per entry |
| a release ordinal | page 2's `release mint`; a frame's ordinal vector; an alternate tree's composite key | nothing (committed with the pages) | the before-image's own vector, re-applied; the mint never decreases | nothing | 0 |
| PROMOTING, `committing` | page 2 flags and field; the slots | cleared by the retirement (or the reversal) | a flag met at the entry is resolved first (R5's restart rule) | step 4: unwind an unlanded COMMIT's claim, finish a landed one | 0 |
| a record holding R | the HOLDINGS tree (R, identity) → id, AND the owner's UNDO tree (R, identity) → image | the retirement's walk of the UNDO tree, every R key removed from the HOLDINGS tree | the same walk: the image re-applied, the key removed | step 5's rollback of a dead owner, the same walk | u + the UNDO leaves to read; one HOLDINGS path copy per leaf touched |
| a value holding V | the HOLDINGS tree (V, key index + bytes) → id, AND the owner's UNDO tree (V, ...) → nothing | the same walk, every V key removed | the same walk, removed (the value is free after the images are re-applied, or held again by the restored record) | the same | the same walk (a V key left in the index only would leak) |
| a before-image | the owner's UNDO tree (R, identity) | released with the UNDO pages (`freed`) | re-applied, then the pages `freed` | step 5, the same | (k + 1) × d per image re-applied |
| a READ's lock | the region (a record identity, through the holder's handle) | released after the retirement | released after the statement; a dead holder's went with its handle (nothing to restore) | nothing | one host lock release |
| the §2023:9.1.15 file lock of a CLOSEd connector | the kept handle (`KeptFile`) | released (GR4) | released (§2023:9.1.15's last sentence) | nothing | 0 |
| the UNACKNOWLEDGED mark | the run unit's memory | set when a COMMIT's sync 2 and its reversal are both refused | consulted: promote and answer by the sync | nothing (a dead run unit's mark died with it; R6 settles by the slots) | a promotion |

| The program is told | What the file holds in the operating environment | After a later process death | After a later power loss | What R6 finds |
|---|---|---|---|---|
| a record statement: '00' | the statement's pages and page 2, handed over | the same | the statement, or any earlier completed one, never a torn state (the stated contract: at most the statements since the last sync) | a DESCENDANT adopted, else C |
| a record statement: '30' (a refused write, or a refused sync) | the previous statement; the claim | the same | the same, or earlier | the same |
| COMMIT: '00' | the slot, synced; the retirement handed over | committed; the retirement completed by the next entry | committed (the slot is durable); the retirement redone by the fence | the slot is C (or the PROMOTION SOURCE), finished |
| COMMIT: '30' refused before the slot write | the claim at most; the entry intact | the claim unwound and t rolled back by the next entry | the same, by the fence | a DESCENDANT with the flag → unwound, t rolled back |
| COMMIT: '30' refused at sync 2, the reversal acknowledged | the reversal's slot, synced | rolled back | rolled back | C = the reversal |
| COMMIT: '30' refused at sync 2, the reversal refused — "unacknowledged" (the mark; the ROLLBACK '30' while no sync lands) | the COMMIT's slot as C, or page 2 holding the reversed state above it | whichever a later sync, anyone's, settles | the highest valid durable slot: the COMMIT's (→ committed) or the pre-COMMIT one with t's entry (→ rolled back) or the reversal's (→ rolled back) | the same three, each a consistent tree; the program was told neither outcome |
| ROLLBACK: '00' (an ordinary file) | the rollback statement, handed over; the entry gone from page 2 | rolled back | rolled back (the committed state carries the entry, idempotent) | the statement, or C with the entry → rolled back by the fence |
| ROLLBACK: '00' (a marked file) | the reversal's slot, synced | rolled back | rolled back | C = a descendant of the reversal |
| ROLLBACK: '30' | the entry intact (an ordinary refusal), or the marked file's unknown state | rolled back by the next entry; or unknown, as above | the same | the same |
| CLOSE: '00' | the promotion, synced | the same | the same | the retirement or the PROMOTION SOURCE |
| CLOSE: '30' | the promotion's claim at most, or a slot unsynced | the next entry's restart | the last synced promotion, or the statements since it | a DESCENDANT or C |
| nothing (the owner died) | whatever was handed over, in order | t rolled back by the next writable entry unless a COMMIT slot names it | the same by the fence | step 5 |

The one determination the tables surface that the standard does not settle (a COMMIT over several files, one refused) is
written at the COMMIT bullet: all or nothing (kb/Work PB3454).

**2.2.1.19 The engine has a second client: the message store, and the statement core both clients share (DESIGN-communication-facility.md §8).** The first client is `KeyedStore`, behind a file connector. The message control
system's store (`mcs.store`, DESIGN-communication-facility.md §6) is the second, with no connector, no record frames, no FD and no
transactions, and it takes the engine whole (pages, ledger, shadow-paged statement, adoption rule R6), with no
second path. Five things serve both:
- **The store KIND.** The meta page's organization byte (offset 40) is the store's `StoreKind`: `R` and `I` (a file of §2023:9.1.6's
  organizations, whose `FixedFileAttributes` the meta records) and `M`, the message store, which has none. `PagedFile.Create` takes a
  `StoreKind`; `MetaPage` carries it in place of the attributes. An `M` page writes `M`, record type `F`, the minimum (42) and maximum
  (46) record sizes 0 and the key count (50) 0, so it has no key descriptors and no alternate roots; `MetaPage.Decode` reads `M` with
  any other value in those four fields as a slot that does not validate (null), as it reads an unknown organization byte. The
  work slot's classification (R6) treats a different kind as FOREIGN, as it treats conflicting attributes. `MetaPage.Describes`
  answers `StoreFormat.Message` for a committed `M` slot (a keyed OPEN reads it as a conflict, a sequential I-O or EXTEND OPEN as a paged store), so a RELATIVE or INDEXED OPEN of it other than OUTPUT, and a sequential OPEN I-O or EXTEND, answer '39' (§2023:14.9.27.4 GR10's conflict); a sequential
  OPEN INPUT reads bytes and OPEN OUTPUT replaces the file; `PagedFile.Open(..., messageStore:)` adopts only a store of its own family and answers '30', writing nothing, for the other
  (a keyed file someone put at `mcs.store`; the MCS answers it 92 until `cobol mcs reset`).
- **The statement core.** `Store/StatementLanding.Complete(file, trees, ordinals, drawnTransaction, addition)` is the
  transaction-free half of a changing statement: it sizes the statement
  (`StatementBound.Of`), begins it (`PagedFile.Begin`, the caller's entry already made), flushes every tree and sets its root,
  completes it with page 2 last, and discards every pending edit on any refusal; it answers `Ok` only when the statement landed.
  `TreeChange` and `Edit` live beside it. `KeyedStore.Change` keeps its transaction steps (the draw, the HOLDINGS addition, the
  give-back; the addition is an `IStatementAddition`, so the core knows no transaction) and calls the core for the rest: one sequence
  for both clients. (`StoreStatement` is another thing: the connector's hold on the store mutex.)
- **One medium seam.** `Store/PageMediumObserver` is the per-flow wrapper of the medium every client opens its store through
  (`Observe`, read by `KeyedStore`'s constructor and by the message store's), the one seam the fault-injecting media
  (`DyingPageMedium`, `RefusingPageMedium`) reach both clients through.
- **The mutex's answer.** `HostRegionLocks.HoldStoreMutex` returns the `RegionLockResult`: a keyed connector reads anything but `Ok`
  as "no protection" (DOC-A.1-75), and the message store reads `Unavailable` as status 92. Still the one way the mutex is taken.
- **A presence byte.** `HostRegionLocks.McsPresenceByte` (`RegionBase + 0x103`), held shared by every open message store session and
  tested exclusively by `cobol mcs reset`. `HostRegionLocks.McsStartByte` (`RegionBase + 0x104`) is the 2023 messaging facility's
  activation lock (DESIGN-message-control.md §5.4.5), held through `start/<N>.lock` of its socket directory and never on `mcs.store`.

What the message store does NOT need and does not get: `RunUnitPageMedium` (its one handle is a `HandlePageMedium`), record frames,
release ordinals, alternate trees, the TRANSACTIONS and HOLDINGS trees and the dead-owner step. A refused handle is reopened with
`PagedFile.Open` over the same medium, which runs the adoption rule: the adopted page 2's generation equals the one the refused
statement stamped exactly when the statement landed, provided the reopen is READ-ONLY (`writable: false`, which adopts in memory and
writes nothing); a writable reopen promotes above the stamp and retires, so its generation never equals it. Witnesses: `unit:StoreKindTests` (the `M` layout and its refusals, `Describes`,
`Open`'s family check, the core landing and refusing at every page write for a client with no transaction, and the reopen's
equality at every refusal point, refused before and after the write); `PagedFileCrashMatrixTests`, `TransactionFaultMatrixTests` and
the keyed stores' tests.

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
  of its record while it is built: the store puts it into the entry when it applies the record (`ISlots.TakeExtentEdit`), and a recovery
  does the same. An extent that the conversion made has birth 0.
- **The extent.** The slots of neighbouring numbers, 64 KiB or fewer, on whole pages anywhere in the file. The prime tree has an entry
  for each extent with a record in it: its first page, its birth and one bit a slot. **Only the bit says that there is a record**: a new extent can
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
- **An extent that is emptied** is given up like the pages of a tree.
- **Version 6** (`FormatSixRecords`). The first OPEN that may write walks the old tree in order and writes each extent once, whole, on
  pages the old state does not need; the new meta is written when all of it is durable. An OPEN INPUT reads the old tree as it is, for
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

#### 2.2.2 The sequential organization under APPLY COMMIT — the transaction journal

⛔ **STATUS.** IMPLEMENTED: the journal is `IO/Sharing/FileJournal.cs`, the
run unit's transactions `IO/Sharing/FileJournals.cs` (owned by `FileRegistry`), the covered connector
`IO/SequentialConnector.CommitControl.cs`, the entry step `FileConnector.EnterPhysicalFile`, the seam `IO/Host/IHostMedium.cs`, and
its rows run over real bytes in `SequentialJournalTests` and `SequentialCommitControlTests` through the fault-injecting medium
(`FaultHostMedium`, 2.2.2.12). The protocol below is
EXECUTED by `scripts/models/sequential_journal_model.py` (2.2.2.12), a hand-run model, over every program of
up to four statements, every fault at every operation, every power-loss outcome and a second run unit at every operation
boundary. The section gives a SEQUENTIAL file under an active APPLY COMMIT
clause the same transaction as 2.2.1.10 gives a keyed file — the same scope, the same three COMMIT regions, the same dead-owner
rollback — over a format that has no ledger. **The
journal's home is the owner's decision ("option a approved"):** it lives in TRANSIENT files
beside the physical file (2.2.2.4); kb/Work PB802's "no sidecar of any type" refused a persistent
fixed-file-attribute catalog consulted at every OPEN and does not cover a journal that exists only while a transaction is
open, as the lock files of `SidecarLockFiles` exist only while a holder lives. The shapes the owner rejected are kept in
2.2.2.11 with what each loses.

**2.2.2.1 What the standard requires, and what it leaves to the implementor.** §2023:9.1.18.2: *"Apart from sort-merge files and
report writer files, any type of file on a mass storage device may be specified"* — and §2023:12.4.5.9.3 SR1 names the organization
outright: the implicit lock posture of a file under APPLY COMMIT applies *"including for sequential files"*. So a SEQUENTIAL
file (record sequential, fixed or RECORD VARYING; line sequential; a print file written with ADVANCING or under a LINAGE
clause) named in an APPLY COMMIT clause is subject to everything 2.2.1.10 derived for a keyed file: COMMIT makes its changes
permanent *"so that they will remain in that state even in the event of subsequent abnormal termination"* (§2023:9.1.18.3) and
*"permanently applies any changes made to the files specified in all the active APPLY COMMIT clauses and releases all record
locks associated with those files"* (§2023:14.9.7.4 GR3); ROLLBACK restores it *"to the state they were in at the execution of the
last COMMIT statement or the start of the run unit if no COMMIT statements had previously been executed"* and *"This includes
the setting of all file and record locks on those files"* (§2023:14.9.36.4 GR3); abnormal termination rolls back *"all file changes
made since the previous commit or, if none, the beginning of the run unit"* (§2023:9.1.18.5) and normal termination commits them
(§2023:14.6.11 GR1: *"An implicit COMMIT statement is executed for the files specified in all active APPLY COMMIT clauses in the run
unit"*); the CLOSE keeps the file lock (§2023:14.9.6.4 GR9: *"Except when the file is specified in an APPLY COMMIT clause, the file
lock and any record locks associated with the file connector referenced by file-name-1 are released by the execution of the
CLOSE statement"*) until the COMMIT (§2023:14.9.7.4 GR4: *"For files specified in active APPLY COMMIT clauses that have been closed
and not reopened prior to the COMMIT statement, the file locks are released"*; §2023:9.1.15: *"where a file has been closed and not
reopened prior to a commit, the file lock is removed by the COMMIT statement"*) or the ROLLBACK (§2023:9.1.15's last sentence); the
OPEN's SHARING phrase is forbidden (§2023:14.9.27.3 SR7: *"The sharing phrase shall not be specified for a file subject to an APPLY
COMMIT clause"*), so the posture is the file control entry's SHARING clause or the implementor's default; a DELETE FILE of
such a file is allowed and undone by a rollback (§2023:14.9.10.4, the NOTE under GR15: *"Such files can still be deleted, however
if they are, then in the event of a rollback they will be restored to the state they were in at the last commit or, if none,
the start of the run unit"*); and a fatal condition on it runs item 8's unconditional ROLLBACK (§2023:14.6.13.1.3 GR8: *"a ROLLBACK
statement is executed unconditionally"*). The scope is 2.2.1.10's, derived there from §2023:9.1.17, §2023:9.1.16 and Annex D.2.5 and
settled by the precedence survey: the RUN UNIT's own changes through its covered connectors, and nothing of another run unit's
is committed, restored or discarded by this one. What the standard leaves to the implementor, and this section decides: where
the before-state is kept (§2023:9.1.7.2 lets the implementor add *"information ... to the record on the physical storage medium"*
and 2.2 chose to add none to a sequential file — it is plain bytes, or plain text, for interchange), what a sequential
transaction locks (§2023:9.1.16: *"The implementor may specify circumstances other than a locked logical record that result in the
return of a locked record status"*), what a connector sees of its own file after a rollback that removed it (GR3 restores the
file and its locks and says nothing of the connector's open mode), and when a dead run unit's transaction is rolled back
(2.2.1.10's survey: at the first contending access, Micro Focus; retained until backout, IBM; GnuCOBOL has no commit control).

**2.2.2.2 What a sequential file's changes are — the whole list, and the composition derived from their ORDER.** A
sequential connector changes a physical file in exactly five ways, each a verb arm of `SequentialConnector`: (a) a
WRITE under OPEN OUTPUT or EXTEND APPENDS bytes at the end — a fixed-width block, a length-framed VARYING frame, a delimited
line, or the print-control stream's record with its line ends, form feeds and LINAGE margins (`WriteRecord`,
`WriteAdvancingRecord`, through `ReleaseRecord`); (b) a REWRITE under OPEN I-O OVERWRITES one record IN PLACE and at its own
size — §2023:14.9.35.4 GR16 refuses a record sequential replacement whose byte count *"is not equal to the number of bytes in the
record being replaced"* with '44', and GR17 c) space-fills a shorter line sequential record to the replaced line's length
(`OverwriteInPlace`, the ONE in-place overwrite); (c) an OPEN OUTPUT of an EXISTING file TRUNCATES it to nothing (§2023:14.9.27.4
GR18: *"After the creation of the file, the file contains no records"*; `OpenWriter(FileMode.Create)`); (d) a DELETE FILE
(§2023:14.9.10 format 2) REMOVES a closed file; (e) a CREATION — an OPEN OUTPUT of an ABSENT file (GR18: *"the successful execution
of the OPEN statement creates the file"*), and an OPEN EXTEND or I-O of an absent OPTIONAL file (GR17: *"the OPEN statement
creates the file. This creation takes place as if the following statements were executed in the order shown"* — an OPEN
OUTPUT and a CLOSE — and *"the I-O status value associated with file-name-1 is set to '05'"*; `OpenWriter(FileMode.Append)`,
`HostFile.OpenAuxiliary(FileMode.Create)`). There is no DELETE of a record, no key, no reordering, and no change to a byte
before the record being rewritten. **The composition is derived from the ORDER the changes run in, and it has two phases.**
In the BASE phase the file is the committed file with (a) appended past its committed length and (b) overwritten below it,
in any interleaving: the state at the last COMMIT is **L, the committed length** — the byte length of the file at the
transaction's FIRST APPEND, read at that statement and never at its begin (2.2.2.3 says why: at an append no other transaction
lives, so the length then is the committed one; at the begin it may count another transaction's uncommitted appends, present
or still in flight), to which a rollback TRUNCATES, undoing every append whatever its framing; a
transaction that never appended has no L and truncates nothing — and **the before-images of the records REWRITTEN that are
not its own appends** — (ordinal, byte offset, length, the bytes), the FIRST image of each ordinal only (a second REWRITE of
the same record adds nothing, as 2.2.1.10's "the first image is the one to restore"; a REWRITE of a record the transaction
itself appended lies at or past L and needs none, the truncation removes it). The first (c) or (d) ENDS the base phase: it CAPTURES the
file as it then stands — the committed file with the base phase's appends and overwrites in it — as **the before file**, and
from that point the file is REPLACED: every byte of it is the transaction's own, and every later verb, (a) to (e) alike (a
second OPEN OUTPUT, a DELETE FILE after an OPEN OUTPUT, an OPEN OUTPUT that creates the file again after a DELETE FILE, a
REWRITE of a record written since the capture), changes nothing the rollback needs to know, because the rollback discards the
replaced file whole and restores the before file, then re-applies the base phase's images to it and truncates it to L when
it has one. A transaction whose first change is (e) is REPLACED from the start with NO before file: the state at the last COMMIT is "no
file", and its rollback REMOVES the file. **Why by phase and not by a list of entries in time order:** an image taken after
the capture describes the REPLACED file, not the committed one — an OPEN OUTPUT, three WRITEs, a
CLOSE, an OPEN I-O, a READ and a REWRITE, journaled after the capture, would roll back to the committed file with the
replaced file's first record written over its first record — so the design journals nothing after a capture, and the
executable model (2.2.2.12) holds that composition for every order of the five verbs up to six statements deep.

**2.2.2.3 The transaction, and what it holds.** A TRANSACTION is one run unit's open unit of work on one physical file,
exactly as in 2.2.1.10: it begins at the first change — the first WRITE, REWRITE, OPEN OUTPUT, DELETE FILE or creation the
run unit executes through a connector under commit control on that file; a run unit that only reads has nothing to undo and
no transaction (it keeps its handle, 2.2.2.9, since GR9 keeps its file lock). Its HOLDINGS, the locks that outlive its
statement and that every other connector's lock test meets, are: (R) every ORDINAL it rewrote that is not its own append (the
record's §2023:9.1.16 identity on this organization, `LastReadRecordId`; the image's ordinal), (END) the APPEND POINT and, once it
has appended, every ordinal at or past n(L), the record count at L — the records it appended — and, once REPLACED, (ALL) the
whole file. **Why the end of the file is a
holding (the determination §2023:9.1.16's latitude grants):** a sequential record's identity is its ordinal, and a record removed
from the MIDDLE of a sequential file renumbers every record after it, so the only rollback that keeps every other connector's
record identities true is a TRUNCATION, and a truncation is only the undo of the transaction's appends if no other connector's
record lies past L. Holding the append point makes that so: a WRITE through any other connector — another run unit's under
`SHARING WITH ALL OTHER` (§2023:14.9.51.4 GR19's concurrent extenders), or this run unit's through a connector no APPLY COMMIT
names — answers '51' while ANY transaction on the file lives, with the RETRY phrase applying as GR16 provides *"for the case
where resources needed to write a record are locked by another run unit"*; GR19's own *"otherwise in an undefined order"*
is what makes this a scheduling of the appends and not a change to any record. **Why every live transaction holds the end,
not only the one that appended — and why L is read at the first append, never at the begin:** an appending transaction's
rollback truncates to ITS L, so an append by another transaction after that L was read would be cut by it. So two
transactions never append to one file at once, and a transaction that only rewrites blocks another's appends until its COMMIT
— a coarser lock than the records it touched, stated as the determination it is; a transaction that rewrites a record the
other neither rewrote nor appended proceeds beside it (2.2.1.10's scope: its change is its own, outside the other's rollback).
That second transaction's L, were it read at its BEGIN, would count the first's uncommitted appends: those already in the file,
which the first's ROLLBACK then removes — a rollback truncating to that L after it would EXTEND the file with zero bytes, a
garbage record in a fixed-length file, NULs in a line sequential one, a misframed length word in a VARYING one — and the one still IN FLIGHT between the first's begin (under the entry mutex) and its write (outside it),
which that L would not count, so a rollback truncating to it would cut the first's record, committed or not. Read at the
first append, under the lock test that found no other live transaction, L is the committed length and nothing of anyone
else's can lie at or past it; a transaction that never appends has no L and never truncates; the model's interleavings
hold both cases (2.2.2.12). A READ not IGNORING LOCK of a held ordinal, and a
REWRITE of one, answer '51' as a region lock answers them. **(ALL):** a REPLACED transaction holds every byte: another
run unit's writable OPEN of the file answers '61' until the COMMIT or ROLLBACK, and an OPEN OUTPUT or a DELETE FILE by anyone
also needs no other connector's handle on the file (Table 19's OUTPUT rows and DOC-A.1-75's exclusive request),
which is what lets a capture copy the file with no one writing it (invariant I4 of the model). The transaction's READ locks
(the implicit AUTOMATIC posture's, §2023:12.4.5.9.4 GR4, on records a covered I-O connector READ) stay region locks as in 2.2.1.10,
released by COMMIT, ROLLBACK and termination. **The lock test** of READ (not IGNORING LOCK), WRITE and REWRITE, at
DOC-A.1-104's point of their order, under a posture that admits another writer (`HostFile.AdmitsAnotherWriter`, `SHARING
WITH ALL OTHER`; under `NO OTHER` and `READ ONLY` the host refuses the other connector's handle and no test is needed), lists
the file's open journals (2.2.2.4): this run unit's own transaction through a covered connector proceeds; any other
transaction's holdings — another run unit's, or this run unit's through an uncovered connector — are READ FROM ITS JOURNAL
(the journal of a live transaction is readable; its holder is not) and its owner's HOLDER is probed AT THE TEST: held, '51'
(RETRY applies); free, the owner died and the transaction is settled THERE (2.2.2.8), under the entry mutex the tester takes
for it, before the tester's own change, and the statement's conditions are evaluated again. The reasoning is 2.2.1.10's: no probe closes a window between itself and a test of a different lock, so the holding and the
liveness probe are read in the same step, and the holding is a durable record, never a region byte the operating environment
releases with a dead handle. A WRITE's first change — the test, the drawing of the journal, the reading of L and its record
— runs under the entry mutex as ONE step, so no other transaction begins on the file between the test and the header (the
model's interleavings at every operation boundary are what hold this). **So does the change of a connector no APPLY COMMIT
names** under a posture that admits another writer: its
lock test and its WRITE or REWRITE, through the RELEASE of the record to the operating environment, are one step under the
entry mutex. Tested outside it, another run unit's covered WRITE could begin and read its L between the test and the write,
so the uncovered record would land at or past L, outside every holding, and that transaction's ROLLBACK (or the settle after its
death) would cut it — a record GR19 and GR12 keep; under it a transaction begins either before the test, which meets its END
holding ('51'), or after the release, whose bytes its L counts (and its image of a rewritten record holds the uncovered
bytes). Where this host cannot hold the mutex (a lock directory the process may not create), the uncovered statement
proceeds without it, DOC-A.1-75's rule for a waiting hold; a covered first change there is refused '30', so no transaction
of this process begins beside it either. The price is the mutex held per such statement, serializing the WRITEs of
the uncovered writers that share one file across run units (`unit:SequentialCommitControlTests`
`An_uncovered_writers_record_is_never_cut_by_a_transaction_that_begins_during_its_write`: the covered WRITE run at the
uncovered one's release, through the fault-injecting medium's `BeforeOperation` seam). **⛔ A STATEMENT NEVER MAKES,
RENAMES, LISTS OR OPENS ANYTHING FOR THE MUTEX.** The connector owns ONE endpoint for its life (`EntryMutex`, from `IHostMedium.EntryMutex`: made by
its first statement that needs it, disposed at the CLOSE or the abandonment of its OPEN, `SequentialConnector.GiveUpEntryMutex`), and the endpoint
keeps the mutex's lock file open. A hold is one lock call of the host (Windows `LockFileEx`, Linux an open-file-description lock, elsewhere `flock`),
exclusive for a change and shared for a retrieval.
*The listing* is spared by a COUNT: the length of the lock file is twice the number of transactions that have begun on the physical file, or were refused its end because of unsent
records (below), since the lock file was made. `FileJournal.Begin` raises it under the exclusive hold before it makes any file of the transaction
(`EntryMutex.AnnounceTransaction`). An endpoint that listed the lock directory under a hold and met no transaction remembers the count
(`NoteNoTransaction`), and while the count stands no transaction has begun, so the directory is not listed again (`NoTransactionSince`). The count is in the file and
not in a lock, because a transaction whose owner died holds no lock and must be found all the same. It is remembered only from a listing made
under a hold: outside one, a transaction may have been counted whose files are not there yet.
*What needs the hold is a transfer to or from the file.* At COBOL-85, where no other connector is owed a record at once
(`OtherConnectorsMayShare`), a WRITE that leaves its record in the connector's areas changes nothing in the file: it asks the count alone, meets a transaction with '51' like any other
WRITE. A WRITE that sends the areas holds the mutex and has made the test.
*No transaction takes the end of the file over unsent records.* A transaction's L is the length of the file at its first append, and a ROLLBACK cuts the file back to it, so a record
sent behind L would go with the transaction though its WRITE answered '00' (§2023:14.9.51.4 GR12). The connector whose WRITE leaves the first record in empty areas
therefore takes the UNSENT byte of the lock file (`EntryMutex.HoldUnsent`), shared, under the hold of the mutex with which it found no transaction, and gives it back when
the areas are sent: a cost per area and not per record. A transaction asks for the byte before it reads L (`SequentialConnector.UnsentKeepsTheEnd`), under the exclusive hold, so no record comes to wait
between the question and L. The unsent records of its own run unit are sent first, before it takes the mutex (`FileJournals.SendUnsent`). Those of another run unit are a record operation conflict: '51', the RETRY phrase
applying (§2023:9.1.13.8 GR1). A transaction that only rewrites records does not ask until its first append.
So whoever has unsent records may send them at any moment and asks nobody: the CLOSE, the points where the run unit waits, and the signal thread at the end of
the process never meet a transaction that could take them back, and never wait for one. Each send holds the mutex exclusively, as a WRITE's does (`HoldToSend`), so a READ of another run unit
finds all of it or nothing. The signal thread has an endpoint of its own for it, because the connector's belongs to the run unit's thread, and tries a bounded number of times. A killed run unit's byte goes with its process. Where the host does not give the byte
(no mutex, 2.2.2.3's refusals) the record does not wait: its WRITE sends it. A record for a device waits without the byte, because no ROLLBACK could cut a device back.
*Nobody waits with unsent records in hand.* A statement that waits under its RETRY phrase sends the run unit's records first (`RetryDiscipline.RetryLoop`), and so does a WRITE that
answers '51', because the holder may be waiting for them. With the points of `FileRegistry.ReleaseWaitingRecords` (an OPEN, a DELETE FILE, an ACCEPT from the console or the screen, a CONTINUE AFTER, a
RECEIVE) a covered program is kept out only while the other one computes or writes.
*A program that goes on writing lets a refused transaction in* (`UnsentRest`). Its areas never become empty by themselves, because the WRITE that fills them sends the earlier records and leaves its own. So a transaction that is
refused because of unsent records leaves a sign: it raises the count (`EntryMutex.AnnounceRefusal`), at most once in half a RETRY interval for one connector. Every WRITE reads the count for its own question, so the connector that
holds the unsent byte finds the sign with no further call to the host (`EntryMutex.UnsentIsAwaited`). It sends its areas with its own record, gives the byte back, and begins a rest: for ten RETRY intervals (one second) nothing stays in
its areas and each WRITE sends its record under the mutex. A transaction that waits under its RETRY phrase asks ten times in that time. A program without the phrase may ask again later than that: a sign that comes after a rest begins
one of twice the time since the last rest began, at most a minute, so a program that asks at least once a minute is let in at its third try at the latest. The rest ends by itself, so a refused run unit that was killed leaves nothing to
clear, and the areas are then used as before. Several writers each find the sign, and several refused transactions each leave one.
*A program that computes lets a refused transaction in* as well, though it executes no statement that would find the sign. While a connector of the run unit has unsent records a timer (`FileJournals.NoteUnsent`) looks at the
count of its lock file once in a RETRY interval, and where a transaction was refused it sends the areas and gives the byte back, as the next WRITE would have (`SequentialConnector.SendIfAwaited`). It does so only between two
statements: each statement that can find or leave records in the areas (WRITE, CLOSE, an OPEN that is abandoned, one that sends them) holds the connector's own lock, the timer's thread takes that lock only when it is free, and it does not wait
for the mutex, so it is in no cycle. With no refused transaction it sends nothing, and with no unsent records it does not run.
*A file has more than one name.* The lock directory belongs to the file's name, so a connector that came through a hard link has another mutex, and one whose user may make no file in the directory has none. What the two sides
of a ROLLBACK have to know of each other is therefore said on the data file too, by a CLAIM (`EndClaim`): a byte of a range of the region map, chosen at random and held exclusively on the connector's own handle, as a Windows column is.
There are two. A connector claims that it has UNSENT RECORDS while it holds the unsent byte. A transaction claims the END OF THE FILE from its first append, or from the OPEN that created or replaced the file, until its COMMIT is
done or its ROLLBACK has cut the file; it claims through the connector's kept handle, so a CLOSE leaves the claim, and a handle that an OPEN takes in its place claims again (`ClaimWhatTheTransactionHas`). Each side asks for the other's
claim under the end of the file (`AppendByte`) and keeps that until its own claim is made or its record is written: a WRITE that sends (`AddAtTheEnd`), the first record that is to wait (`FirstRecordInTheAreas`), and a transaction before
it reads L (`TakeTheEnd`). A claim that stands is the conflict '51', and the RETRY phrase applies. A run unit that has the file by two names does not wait for itself: its own transaction is told by the identity of the
physical file (`FileJournals.ClaimsTheEndOf`), and its own unsent records are sent first.
*What a claim does not reach.* It goes with its handle, so a transaction whose run unit was killed claims nothing until somebody who has the first name settles it, and records that are added by another name meanwhile lie behind its L (PB11869). A host without byte-range locks (macOS) has no claims.
*A file with more than one name leaves nothing in the areas.* The sign of a refusal is in the lock file, so a connector by another name would not find it and would keep the transaction out until its CLOSE. `TakeUnsent` therefore asks
the host for the number of the file's names (`HostFileIdentity.HasAnotherName`) before a record comes to wait, and begins a rest when there is more than one: that is one question for each filling of the areas, and one for each rest. The timer
asks it too, for a name that the file gets while records wait. A sign beside the claim, on the data file, was not chosen: it would be a lock and go with its handle, so a program that closes the file after a '51' and tries again later
would take its sign away each time. A name that the host does not count (a single file mounted into a container) still meets the claims, and loses no record; it waits until the areas are sent.
*A transaction has its claim or does not begin.* Another program's lock on the whole file covers the claims' bytes. `TakeTheEnd` answers '51' then, although the mutex would let the write through, because a connector by another name would see
nothing of the transaction and its ROLLBACK would take that connector's records. An OPEN OUTPUT claims before it captures the file (`BeginCoveredOpen`) and is unsuccessful without the claim. A handle that an OPEN took while such a
lock stood owes its claim, and the transaction's next statement that changes the file makes it or answers '51' (`ClaimIsOwed`).
*The open line of a print file* is in the file already; only its end is not, and it can stay open for as long as the file does, so it keeps nobody out. Who appends a record behind a line that
another connector left open ends that line first (`EndTheLineTheFileEndsIn`), a transaction before it reads L, so the line stays ended after a ROLLBACK; the first line of the
appending WRITE's own advance is then behind it. The CLOSE ends the line only while the file still ends in it (`EndIsMine`), in one step under the mutex. A connector under commit control
whose line the last COMMIT left open begins a transaction for the line end, which its ROLLBACK takes back; when it meets a conflict it ends the line outside one.
*Two connectors never add at one place* (§2023:14.9.51.4 GR19), whoever holds the mutex. The look for the end of the file and the write are one step under a lock on the data file's own
handle, `HostRegionLocks.AppendByte`. `SharedAppendStream.Write` takes it, the one place where the end is found, so every send has it: the WRITE that fills the areas, the CLOSE and the
implicit CLOSE of a STOP RUN, the points where the run unit waits, an append and a COMMIT under commit control (which hold no mutex: their transaction holds the end), a second try after
a refused write, and the signal thread. It needs no lock directory, so it is there where the mutex cannot be had. It is the innermost lock: nothing is asked for under it, so it is in no cycle.
A host without byte-range locks (macOS) does not have it, and there the mutex alone keeps two writers, and a writer and a ROLLBACK, apart; a WRITE that has neither the byte nor the mutex nor a transaction is unsuccessful ('30') on every host. A device has no end to look for and takes no lock.
*Another program's lock is not waited for.* A backup or a `lockf` locks the whole file, this byte with it, for as long as it likes. So the byte is never waited for in the host. One that is held is
asked for again after a pause, for as long as a connector holds it, which is one write. A lock that also covers a byte no connector takes is another program's
(`HostRegionLocks.HoldTheEnd`, `IsLockedWhole`). Then, and where the file system has no locks, the write goes on at once if the connector has the mutex or its run unit's transaction holds the end. Else, and on Windows
whatever else is held, because Windows refuses the write itself under such a lock, the byte is asked for again for about half a second, because such a lock usually goes away; after that a record whose WRITE is in progress is not written and the statement answers '30', and records whose
WRITE was successful are sent all the same (`SharedAppendStream.HoldTheEnd`): kept back they would be lost for certain. While a process is being ended a connector's hold has the same bound.
The lock file of the mutex is treated alike: where another program has locked the whole of it, this process has no mutex (`EntryMutex.Ask`), and nothing is read as a connector's byte.
What depends on the end is decided under the same hold. A line sequential WRITE beside another writer holds the end from the look for a line that is still open to the end of its own
record, and the CLOSE of a print file from the question whether the file ends in its line to the line end. A transaction reads L under the hold, because a host may show a part of a write in progress. The ROLLBACK restores the file and cuts it back under the hold too
(`FileJournal.RollBack`), because a connector that cannot have the mutex would write at the old end and leave zero bytes before its record. An OPEN that finds the file ending inside a record asks once more under a shared
hold of it (`SequentialConnector.IsSoBetweenWrites`), because a host may show the length of a file before all of a write is in it.
A READ whose record is whole in the areas takes it and then asks the
count: the areas were filled under a hold that met no transaction, so they hold committed records (`FrameInTheAreas`). Areas that were filled while a
transaction lived are filled again before the next READ, because a ROLLBACK may have taken back what is in them.
*Making and removing the lock file* is safe once per endpoint and not once per statement. Every endpoint holds the USE byte shared for its life. The one that
closes gives it back and asks for it exclusively without waiting; the one that gets it is the last: it makes the length odd, removes the file and
retires the directories. What processes left there that were killed as they published or removed a name goes first (`SidecarLockFiles.RetireDirectory`). An endpoint that opened the file in between has the lock of a file nobody else will open. So once it has the lock it opens the name again and asks the host whether both handles
are on one file (`HostFileIdentity.AreOneFile`: device and inode, or volume and file id). A lock that is met under the name proves nothing about that, because it may be another endpoint's on the
new file. When they are one file, the lock asked for through the second handle is refused, which proves that this host carries it on this file system.
A race that is lost is no finding about the host: the endpoint tries again, with growing pauses. A try that waited for another endpoint (for the lock, or for one taking the file away) starts the count of the lost ones again, on every kind of host;
`EntryMutex.LostTries` in a row that waited for nobody are a finding, because a name that leads nowhere, or a file that another program has open and does not share, loses every one of them. `Unavailable` is said then, and of
a lock file the host refuses, of a name that is no regular file's, of a lock that is not met on the one file, and of a host that does not tell which file a handle is on (a Unix for which the runtime has no binding of
`statx` or `fstat`): there an endpoint cannot tell its own lock from another's, so none holds the mutex, no transaction begins ('30' for the OPEN under commit control), and two never hold it. Windows needs
no telling, because it lets no name be taken from an open file. The endpoint remembers a refusal only to spare the pauses that tell a denial from a name whose removal is under
way: every later hold tries once, so the first one after a denial was lifted has the mutex. A killed run unit leaves the file behind with no lock on it: the next endpoint uses it and takes it away, and
so does an OPEN that finds it in its listing (`EntryMutex.RetireUnused`). On Windows a name is changed to `gone-<guid>` before it is deleted; one that a killed process left in between is
deleted by the next endpoint that takes the directory away (`SidecarLockFiles.RetireDirectory`). An operator who removes the directory under an endpoint makes it join again
at its next statement; Windows refuses that removal.
*A waiting change is let in before new retrievals*: a request for the exclusive hold that is refused holds the TURN byte while it waits, and a retrieval that finds the
turn taken waits for it first. On a host that locks whole files the turn is a `flock` on the lock directory.
*Another version of the runtime.* The lock file is `.wolk-<id>/txn-0.live/mutex`. Previews 1 and 2 hold the mutex through one file per endpoint
(`r…0102-…`) and list the directory for `txn-*` at every statement; the directory `txn-0.live` is to them the holder of a transaction that they cannot observe,
which holds the whole file. So while an endpoint of this version stands, and after a kill until this version opens the file again, a statement of theirs that would have to agree with it is refused, '51' for a record, '61'
for a writable OPEN, '62' for a DELETE FILE; none goes on beside it unseen. An endpoint of this version waits, when it joins, for a statement of
theirs that is under way (`AwaitOlderHolders`), and the settle of a dead transaction takes their form of the mutex too. A transaction has the same files in
every version, so each meets the other's holdings.
`unit:EntryMutexTests` holds the exclusion, the order, the life of the file and the count, with the host's lock and with the whole-file lock; and the cost by structure: for every organization, no WRITE, READ or REWRITE after a
connector's first makes or removes a name, lists the lock directory or opens the lock file. `unit:SharedFileRaceProcessTests` runs the
races between processes. **The RETRY phrase (§2023:14.7.9.3 GR4b, as built in
`SequentialConnector.JournalLockTest`):** every journal arm of the test — WRITE, REWRITE and READ, covered or not — is ONE
attempt function under `RetryDiscipline.RetryLoop` with the statement's phrase, so a statement that meets a holding waits and
attempts again exactly as one that meets a region lock does. Each attempt is a whole entry step (a dead owner met on a later
attempt is settled there); an attempt that needs the entry mutex (a covered connector's first change) takes it for that
attempt alone and gives it back before the wait, so a waiting statement never keeps another run unit's entry step — or the
holder's own retirement — out. An attempt that finds a dead owner settles it through the endpoint it holds the mutex with (`FileJournal.Enter`): a shared
hold is given back and asked for again exclusively, so no statement waits for its own hold, and the directory is listed again under it. A holding of the tester's OWN run unit's transaction (met through a connector no APPLY COMMIT
names) cannot end while the statement runs, so the attempt is `RetryAttempt.InRunUnit`: no wait, and RETRY FOREVER ends
with '52' (A.1 item 109) — the region lock's rule for a holder inside the run unit (`unit:SequentialCommitControlTests`
`A_statement_meeting_another_run_units_journal_holding_retries_under_its_retry_phrase` and
`A_holding_of_this_run_units_own_transaction_is_not_waited_for`).

**2.2.2.4 The journal: where it lives, what it holds, and why nowhere else will do.** The journal of a transaction on physical
file F is THREE transient files in F's lock directory — `.wolk-<16 hex>/` beside F, named by `HostFile.PhysicalFileKey`
exactly as `SidecarLockFiles.LockDirectoryOf` names it, created on every host with the permissions `HostFile.CreateLockDirectory`
gives it (on macOS the directory already exists while any holder lives; on Linux and Windows it is created for the journal
and retired with its last file by `SidecarLockFiles.RetireDirectory`'s rule): **`txn-<id>.live`, the HOLDER** — a lock file in
`SidecarLockFiles`' sense on EVERY host, published pending-then-renamed and held open with the exclusive advisory lock
`HostFile.OpenLockHolder` takes for the life of the transaction, probed shared by `HostFile.ProbeLockFile` and refused exactly
while its owner lives, so "is this transaction's owner alive" is the one test the lock-file primitive already answers, with
the liveness the kernel gives a descriptor (a killed run unit holds nothing); **`txn-<id>.journal`, the RECORD** — opened by
everyone with read and write sharing, readable while its owner lives, which is what lets another run unit's lock test read
the holdings (2.2.2.3) and the entry step read a dead owner's decision; and **`txn-<id>.before`, the BEFORE FILE** — F's bytes
copied whole at the capture, with no header, present only once a transaction has captured. *Why not inside F:* 2.2 made a
record sequential file plain bytes and a line sequential file plain text on purpose (*"a header would stop a record
sequential file being plain bytes and a line sequential file being plain text, which is the interchange property those shapes
exist for"*, `RecordFraming`), and a fixed-length file has nowhere to put a byte that is not a record; the keyed engine keeps
its UNDO in the file only because its format is its own. *Why not in the run unit's memory alone:* §2023:9.1.18.5 rolls back the
changes of a run unit that terminates abnormally, and 2.2.1's bar — "crash-consistent in the same sense
as 2.2.1" — includes the terminations the runtime cannot see (a kill, a power loss); an UNDO that dies with the process leaves
a killed run unit's uncommitted appends in the file for ever and makes "restored at the next entry" a promise the keyed
organization keeps and the sequential one breaks. §2023:14.6.12's *"The circumstances of abnormal termination may be such that
execution of some or all of these operations is not possible"* licenses the runtime to do less when it CANNOT; it does not
license a design that cannot. *Why the lock directory:* it is the one place beside a physical file this runtime already owns,
keyed by the same name rule two spellings of one file share, created and retired by rules already measured for races
(`SidecarLockFiles`); a journal is as transient as a lock file — it exists from the transaction's first
change to its retirement, and a leftover is consumed by the next entry (2.2.2.8) — and it describes no attribute of F that a
program reading F without this runtime would need: a copy of F taken without its journal is F as it stands, committed. That
transience, and that F stays byte-identical to what a program with no transactions would write, is what distinguishes it from
the catalog kb/Work PB802 refused ("no sidecar of any type": a `.cbattr` file describing every data file for ever,
consulted at every OPEN); the owner decided that those words do not cover it ("option a approved"; kb/Work PB802
carries the clarification), and 2.2.2.11 keeps the rejected shapes. *Why the liveness is a holder file and not a byte of F's region* (2.2.1.10's `OwnerLivenessByte`,
which stays the keyed engine's): a byte of F's region is held through a handle on F, and this transaction's F may be DELETED
(a DELETE FILE under commit control removes the physical file, and its kept handle with it) or not yet EXIST (a creation's
first change precedes the file); a holder in the lock directory is independent of F's existence, and the one primitive gives
it the same liveness on every host. *Why the record is not the holder:* a live holder's content cannot be read by another
process (Windows' mandatory share modes; .NET's exclusive advisory lock on Unix refuses a reader's shared one), and the
holdings must be readable while their owner lives. **The ENTRY MUTEX** (`EntryMutex`) — one per physical file, `EntryMutexByte`
(2^62 + 0x102, a byte kind of 2.2.1.8's map) of a lock file in the lock directory and not of F, because the file it guards may not exist —
is taken for: every
writable OPEN (the entry step through the host open or creation), every DELETE FILE, every first change, every capture and
every rollback. An ordinary WRITE or REWRITE of a covered connector takes it for its first change only; a READ under `SHARING WITH ALL
OTHER` holds it shared for its one record (2.2.2.15, rule 5). **The format of the record** (little-endian, like 2.2.1.4's): a
HEADER of 24 bytes — magic `WOLJ`, format 1, the transaction id (8), the START (`P`, the file was present, or `A`, absent), a
CRC-32 of the header — written and synced once, with the lock directory synced after it, before the first byte of F changes;
then RECORDS, each with a CRC-32 and each appended and synced before the change it precedes: `L` (the length 8), at most one,
the transaction's first append (R3); `R` (ordinal 8, offset 8, length 4, the bytes), one per rewritten ordinal of the base
phase that is not the transaction's own append; `K` (the kind, `O` for an OPEN OUTPUT or `D` for a DELETE
FILE, and the before file's length 8), at most one, the capture; and `D` (the decision, `C` committed, `O` open again after a
reversal, `R` rolled back), the LAST whole one of which is the transaction's decision, and none is `O`. A torn tail (a short
record, a failed CRC, an `R` length word the rest of the record file cannot hold — judged in 64-bit arithmetic and against the largest array before anything is allocated) ENDS the records, exactly as a torn frame ends a stream file's data: the record's step had not changed F
when the death fell (2.2.2.5), so F is as the records before it say. **The transaction id** is DRAWN under the entry mutex:
a random non-negative 63-bit integer with neither a holder nor a record file in the directory. No mint is needed because the
files ARE the transaction's entry, their names carry the id, and no name is used for a second transaction (2.2.2.15, rule 2). **The handle that holds the §2023:9.1.15
file lock across the CLOSE.** A covered sequential connector takes its host handle at its first OPEN after the last COMMIT or
ROLLBACK and KEEPS it — across its CLOSE (§2023:14.9.6.4 GR9) and across a re-OPEN in the same transaction, whose reader or writer
is rebuilt over the kept handle (an OUTPUT re-open truncates it after the capture, an EXTEND re-open seeks to its end, an INPUT
or I-O re-open seeks to its start) — until the COMMIT (§2023:14.9.7.4 GR4) or ROLLBACK (§2023:9.1.15's last sentence) releases it, as
`KeyedConnector` keeps its handle in its `KeptFile`; the two exceptions are a DELETE FILE, which closes it
before the physical file is removed (a Windows handle not opened for deletion blocks the removal, and after it there is no
file to lock: the (ALL) holding is what refuses the next opener), and a creation, which opens it. It is opened READ-WRITE
where the host grants it (every mode of the transaction must be servable through it; a host that refuses the write grants a
read-only handle, and a later OPEN OUTPUT through it is the '37' §2023:14.9.27.4 GR3 gives a file the run unit may not write),
with the posture's share mode, and it is the data handle too: the capture reads F through it, the restore writes F through it.
*Why the capture is a COPY and not a rename:* a handle follows the file it was opened on, so a rename of F to the before file
would leave the kept handle — the file lock — on the before file and F's name unguarded until a second handle took it, which
is the gap 2.2.1.10 forbids; and Windows refuses the rename of a file whose handle was not opened for it. The copy costs F's
size once per transaction, at the first OPEN OUTPUT of an existing file or DELETE FILE under commit control — the keyed store
pays the same through its UNDO pages for the same verbs — and nothing for a transaction that only appends and rewrites.
**The posture of a covered connector with no SHARING clause** is the implementor's (§2023:9.1.15): `SHARING WITH NO OTHER` for
every open mode, including INPUT — the one handle serves every mode of the transaction, and the stricter of the two defaults
(`FileLockPosture`: READ ONLY for INPUT, NO OTHER otherwise) is the only one that serves OUTPUT. A program that
wants concurrent readers of a file under commit control writes `SHARING WITH READ ONLY` or `ALL OTHER` in the file control
entry (SR7 forbids it on the OPEN).

**2.2.2.5 The write-ahead rules — five, each held by the model at every operation.** **R1 — the
header before the first change.** Under the entry mutex: the holder published, the record created, the header (START) written
and SYNCED, the lock directory synced — all before the first byte of F changes or the file is created. A holder that cannot be
published refuses the statement ('30', §2023:9.1.13.6 GR1; an OPEN leaves the file unaffected, §2023:14.9.27.4 GR25) for either of two
causes the medium's `PublishHolder` answers with the publication's `RegionLockResult`: `Unavailable`, the host
takes no lock here, and `Held`, every try lost its race to another run unit (a failure to publish, not a finding about the
host): `SidecarLockFiles.Publish` counts three ways to lose a try, the unit removed the lock directory, or reaped the pending
holder file, or held it as it was locked or renamed; `Begin`'s refusal names the cause that happened. The model's mutation
`R1`, the header not synced, is RED on its witness row (2.2.2.12: "first WRITE under EXTEND"): a power loss after an append
with no durable header leaves the append in F for ever.
**R2 — the image before the overwrite.** A covered REWRITE in the base phase of a record that is not the transaction's own
append (every ordinal before its first append; one below n(L) after it) appends its `R` record and SYNCS it before
`OverwriteInPlace` writes F; the first record for an ordinal is the only one written (the connector keeps the set of ordinals
it has journaled in this transaction; a run unit that rewrites a million distinct records holds a million ordinals, as the
keyed transaction holds a million holdings — D.2.5's deferred commits make it unbounded by design). The data write itself is
not synced at the statement: a power loss that loses it leaves the record as its image, which the rollback re-applies anyway
(idempotent), and the COMMIT syncs F once. A REWRITE in the REPLACED phase, or of an ordinal at or past n(L), writes no record
(2.2.2.2). **R3 — the first append writes L; no append writes more.** The transaction's FIRST append reads F's length through
the kept handle after its lock test, which found no other live transaction (2.2.2.3), so that length is the committed one;
it appends the `L` record and SYNCS it before the record is written (for a first change that is a WRITE, under the same hold
of the entry mutex as the header). Every later append, and an append in the REPLACED phase, writes nothing: the committed
length is the undo of every append, so a WRITE under commit control pays nothing at the statement beyond what its posture
already pays (`ReleaseRecord`'s flush under a sharing posture, nothing under `NO OTHER`). The model's mutation `R3`, the
record not synced, is RED on the same witness row: a power loss that drops it keeps the append for ever. **R4 — the capture's order.** Under the entry mutex, with no other connector's handle on F: the
before file created and F's bytes written into it through the kept handle, the before file SYNCED, the lock directory synced,
THEN the `K` record appended and SYNCED, and only then F truncated (an OPEN OUTPUT) or removed (a DELETE FILE). So every death
leaves one of two states the settle reads unambiguously: no whole `K` — F is intact and a before file, if any, is litter
(deleted); a whole `K` — the before file is whole (its sync preceded the record's) and F is restored from it whatever F now
holds. The model's mutation `R4`, the `K` synced before the before file, is RED on its witness row ("DELETE FILE then COMMIT"):
a power loss between the two leaves a capture naming a before file that does not exist. **R5 — a refused sync of the record is fatal.** A record handed to the operating environment
whose sync is refused (the `L` of a first append, the `R` of a REWRITE, the `K` of a capture) may or may not be on the medium,
and the run unit cannot know which; the statement answers '30' (EC-I-O-PERMANENT-ERROR), item 8's unconditional ROLLBACK follows (§2023:14.6.13.1.3 GR8,
and nothing more changes through the transaction: the rollback reads the record as the operating environment shows it (the
handed-over `K` present: the before file holds what F still holds, since F was not yet truncated; the `R` present: the image
is F's record, since the overwrite never ran; the `L` present or absent: the append never ran, so F is right either way), and
a power loss that drops the handed-over record drops nothing F needed. So a capture so refused
keeps its before file: deleting it would leave the cached `K` naming a file that is gone. Scenarios: R1 by a journal medium that dies before the header's sync at a first WRITE (F intact, no journal), R2
by a death between the record's sync and the overwrite and between the overwrite and the next statement (both restore the
image), R3 by one record and one sync on a transaction's first WRITE and no journal write on its later ones (the medium's
write log) and by a death between the record's sync and the append (F at L), R4 by a death between the before
file's sync and the `K`'s (F intact, the before file reaped) and after the `K`'s (F restored), R5 by a refused sync of a `K`
whose write succeeded (item 8's rollback, F intact, no litter).

**2.2.2.6 COMMIT — decided by one durable write, answered by its sync, in 2.2.1.10's three regions.** For every physical file
on which the run unit has a transaction, sequential and keyed alike in the one order of the run unit's open files
(`TransactionCoordinator.Commit`): (1) F is synced through the kept handle (the writer's buffer flushed, `FlushFileBuffers` /
`fsync`), so every append and overwrite since the last COMMIT is durable, and F's DIRECTORY is synced, so a file the
transaction created or removed is created or removed on the medium too (a created file whose directory entry was never synced
is absent after a power loss, and a removed one is back); (2) THE DECISION: the record `D C` is appended and the journal
synced — one durable write, which is what 2.2.1.10's slot write is; (3) THE RETIREMENT: the before file (if any), the record
and the holder are deleted in that order and the lock directory synced (the directory retired with its last file), the
connector's READ locks released (`RecordLockTable.ReleaseAll`), the kept handle of a connector CLOSEd since the
last COMMIT released (GR4). The regions: **(1) refused before the decision's sync** — F's sync, the directory's, the `D C`
write itself refused: the journal still reads open, the transaction is intact, the COMMIT is unsuccessful — 2.2.1.10's
determination (the commit row): the fatal EC-I-O-PERMANENT-ERROR for F with '30' in F's status item, so §2023:14.6.13.1.3 item
8's unconditional ROLLBACK follows and restores from the intact journal. **(2) the decision synced:** committed, and the COMMIT
answers success whatever becomes of the retirement — a journal left reading `C` is completed (deleted) by the next entry
(2.2.2.8), and by its own holder's next entry step while that holder lives (to every other run unit its holder is alive, so
only the owner can finish it before it exits). **(3) the decision's write handed to the operating environment and its sync
REFUSED — the unacknowledged COMMIT.** Every live process reads `C` through the operating environment while the medium holds
open or `C`. As in 2.2.1.10 the COMMIT makes "not committed" true before it answers: under the entry mutex it REVERSES —
appends `D O` and syncs, then runs the rollback of 2.2.2.7 (whose material is intact: no retirement ran) — and answers
unsuccessful, so item 8's ROLLBACK finds no transaction on F. When the reversal is refused too (the `D O` write or its sync),
the transaction's fate on the medium is unknown: the registry MARKS F unacknowledged in the run unit's memory, the COMMIT
answers unsuccessful with '30', and the only statements this run unit then runs on F are item 8's ROLLBACK and the
termination path's file-only rollback, each of which repeats the reversal under the mutex and touches F only once its own
sync succeeds; a later entry settles the medium's state (a `C` is completed, an open journal is rolled back), and the model's
invariant for the row is that F then holds exactly one of the two states and never a third. A journal whose header the next
entry finds torn is litter with nothing to undo (the header's CRC is checked before its decision is believed: a torn header
preceded the first change, R1). **What the program is told** is 2.2.1.10's determination, and
so is a COMMIT of several files: all or nothing.

**2.2.2.7 ROLLBACK — one idempotent sequence under the entry mutex, run by whoever settles the journal.** For every physical
file on which the run unit has a transaction (the ROLLBACK statement, §2023:14.9.36.4 GR3; item 8's unconditional one; §2023:14.6.12's
file-only one at abnormal termination; and the entry step for a transaction of a run unit that died, 2.2.2.8), under the
entry mutex, from what the record says: (1) a whole `K`: F is REPLACED by the before file — created if absent, truncated to
nothing if present, the before file's bytes written in through the writer's handle (the owner's kept handle; the entering run
unit's own writable handle, opened for the purpose, when the owner is dead) — and a before file with no whole `K` is deleted
(litter: F was never truncated, R4); (2) START `P`: every `R` record's bytes are written at its offset (one below F's current
length; an offset at or past it is left to the truncation), F is truncated to L (`SetLength`) when the journal has an `L`
record — F is never shorter than that L, because only an appending transaction's rollback truncates, to its own L, and two
transactions never append at once (2.2.2.3), which the model asserts at every rollback and reaches only under its mutation
`J3`, on the witness row 2.2.2.12 names for it; a journal with no `L` record truncates
nothing (an L read at the begin would count another transaction's appends, and a
`SetLength` to it after that transaction's own rollback would EXTEND F with zero bytes) — F is synced and its
directory synced; START `A`: F is removed (the owner closes its kept handle first) and its directory synced — the state at the last
COMMIT had no file, so a later OPEN INPUT answers '35', or '05' for an OPTIONAL file (GR17's creation undone: the file is removed, never truncated to an empty file where the standard requires none); (3) the record `D R` is
appended and synced, so a journal found with it is retired and never rolled back again — in particular one that a power loss
resurrects after its before file was deleted (the deletions of step 4 reach the medium only with the directory's sync, and a
resurrected `K` with no before file would otherwise name a restore that cannot run); (4) the retirement of 2.2.2.6 (3): the
before file, the record, the holder, the directory sync, the READ locks, the kept handles of connectors CLOSEd since the last
COMMIT (§2023:9.1.16, §2023:9.1.15's last sentence). Every step is idempotent and every death between steps leaves the journal present
and reading open (or `R`, retired by the next settle), so the next entry runs the same sequence again from step 1; the model
executes a refusal, a death and a power loss at every one of these operations and reads F equal to the state at the last
COMMIT after each. A rollback the OWNER runs that is refused midway is OWED: the transaction stays open, its holder held, and
the owner's next ROLLBACK, and its termination path, run the sequence again, what a CLOSE kept of a keyed file staying for it, and a COMMIT — the
program's, or the implicit one of a normal termination — is REFUSED ('30', item 8's ROLLBACK following), never applied: the
half-run restore a refused step leaves (F truncated by a capture's restore, images written back without the truncation to L)
is never made permanent, and the before file is never retired under it (the keyed rule of 2.2.1.10 (5), held in the one
place, `TransactionCoordinator.CommitHolder`; witness `unit:SequentialCommitControlTests`
`A_transaction_whose_rollback_the_medium_refused_is_never_committed`). A handle the owner's rollback opened for the purpose
(no covered connector holds F) is closed whatever the rollback did, so a refused rollback never leaves one to refuse its own
retry's START `A` removal; a kill leaves it to the next entry. **F shorter than L**: in a run of the protocol it cannot be, but L is read from the operating environment's view of F, which counts another
connector's appends that were released and never synced (an uncovered writer's CLOSE flushes; it does not sync), and a power
loss takes them; then none of the transaction's appends survived (they all lie past L), so step (2) truncates nothing and
leaves F as it stands — a truncation would extend F with zero bytes, and a refusal left the dead transaction unsettled, every
later writable OPEN answering '30' until an administrator removed the directory (witness
`A_dead_transaction_whose_file_is_shorter_than_its_committed_length_is_settled`). **Whether a file is open is part of the state** (GR3 restores the file *"to
the state they were in at the execution of the last COMMIT statement"* with *"the setting of all file and record locks on those
files"*, and §2023:9.1.15 releases the file lock of a file not open then; for every organization). `FileConnector.Committed`
(`CommittedState`) holds what a ROLLBACK restores of the connector: whether a CLOSE WITH LOCK locks it, and the OPEN that
stood (its number, the physical file, the open and sharing modes, an OPTIONAL file's absence, the position and WRITE anchor of its
organization). `TransactionCoordinator.Commit` takes it for every covered connector once the COMMIT succeeded, and the clause's
activation (`TransactionCoordinator.RegisterCommitControl`) takes the first; the end of the runtime element that owns an internal
connector drops it (`TransactionCoordinator.EndWithItsElement`: §2023:14.9.5.4 GR9 closed the file, and there is no connector to restore), and an external one keeps it. The
number of the OPEN (`FileConnector.OpenNumber`) tells the same OPEN from a CLOSE and OPEN since. `TransactionCoordinator.Rollback`
then runs in this order: (i) a file with a journal: its connectors opened since are CLOSED before step 1, so what the CLOSE
writes (a print file's last line end, `SequentialConnector.EndTheOpenLine`, a journaled change) goes with the transaction and no
handle keeps a file step 2 removes; a keyed file without one: its transaction rolled back (2.2.1.10), then its connectors
closed, the CLOSE promoting the restored store; (ii) every other file opened since closed (`CloseOpenedSince`); (iii) every kept
state given back, except what the CLOSE of the COMMIT's own OPEN kept, which the OPEN takes over, and what is kept of a file a
ROLLBACK is still owed; (iv) every file open at the COMMIT and closed now opened again in the order of the OPENs
(`ReopenClosedSince`, `OpenStatement.MakeAgain`: the one Table 19 arbitration, an OUTPUT file opened as EXTEND opens it so
that its records stay, then put in the OUTPUT mode), its organization's state put back (`ResumeAsCommitted`). The connector that
stayed open: an OUTPUT or EXTEND writer's stream is repositioned at the restored end, and every WRITE anchor (a print file's
LINAGE page and device line, a relative file's last released record number, an indexed file's last prime key) is the COMMIT's
(`RestoreWriteAnchor`), since the records released after it are gone; its file position indicator is unchanged (§2023:9.1.11), so a
REWRITE after the ROLLBACK targets the record the last READ made available and a position past the restored end reads AT END. The
data items of the LINAGE and RECORD clauses and the file status items are the compiler's (§2023:14.9.7.4 GR5). The CLOSE and OPEN run
outside the program (`FileConnector.OutsideTheProgram`): no I-O status is left by them, except the status of an OPEN that is
refused, which is told as a refused ROLLBACK is (2.2.1.10), the file closed and the next ROLLBACK attempting it again. The refused
file keeps the mode it was closed in or was to be opened in until the statement ends, for the USE procedure of §2023:14.9.49.4 GR6b to GR6e
(`OpenModeMachine`). An abnormal termination closes and rolls back and opens nothing. **The dead-owner rollback is this same
sequence** run by the entering connector of ANY run unit through ITS writable handle, which is why a leftover journal must be
readable and F writable by that run unit: a journal this process may not read is a holder it cannot observe (the
determination of DOC-A.1-75 for a lock file applies): the statement's lock test answers '51' and a writable OPEN of F answers
'61', loudly, until the owner or an administrator removes the `.wolk-*` directory — a refusal, where a silent grant would lose
a dead run unit's rollback. A lock directory this process may not even LIST (on Linux, the directory of F at mode 000 hides
it, and F with it) is no holder known to conflict: the entry step lacks the authority it needs, so a writable OPEN answers
'37' (§2023:9.1.13.6 GR6b, *"insufficient authority exists to access the file"*) and a covered DELETE FILE '37' (§2023:14.9.10.4 GR16)
— the answer the OPEN's own presence probe gives such a file (`Holdings.Unlistable`; `FileAuthorityPresenceTests`).

**2.2.2.8 The entry step, and what a file not under APPLY COMMIT pays.** At every WRITABLE OPEN of a sequential file (OUTPUT,
EXTEND, I-O; any posture, any run unit, covered or not), at every DELETE FILE, and at a covered connector's first change —
under the entry mutex, which the statement then keeps through its own host open, creation, capture or drawing — the
connector lists F's lock directory for `txn-*` names and, for each transaction id: its holder held → a live transaction,
whose holdings the entering statement's test then meets (a REPLACED one: '61' to a writable OPEN and '62' to a DELETE FILE,
§2023:9.1.13.9 GR2's file sharing conflict of that statement; a base one:
'51' to a WRITE, to a READ or REWRITE of a held ordinal, and '61' to an OPEN OUTPUT or '62' to a DELETE FILE, which need no other
transaction on the file at all); its holder free → SETTLED, from the record: no record, or a torn header → litter (the holder,
a before file, the record: deleted); the decision `C` or `R` → the retirement completed; open → the rollback of 2.2.2.7. At the
entry of every WRITE, READ not IGNORING LOCK and REWRITE through a connector whose file lock admits another run unit's writer
(`HostFile.AdmitsAnotherWriter`, `SHARING WITH ALL OTHER` only — the one posture under which a transaction can begin and
its owner die between two of this connector's statements), the same listing and probes run WITHOUT the mutex (a live
transaction's holdings are read from its record; a dead one is settled under the mutex, taken for that alone, before the
statement proceeds). The cost to a file NOT under APPLY COMMIT: ONE directory listing per writable OPEN and DELETE FILE (the
price §2023:9.1.18.5 exacts from every writer so that a killed run unit's transaction is rolled back by the next writer of the
file — the keyed engine pays a page-2 read for the same promise; a directory that does not exist is the common answer and
costs one failed open), and under `ALL OTHER` one listing per changing statement, beside the seek and the count that posture
already pays per release; no mutex, no journal, no holder, no sync. A connector opened INPUT runs the entry step at its OPEN
and settles (§2023:9.1.18.5 rolls the changes back before it releases the dead run unit's locks, so a reader that
opens after the death never meets them): the rollback writes through the entering run unit's own short-lived writable handle
(2.2.2.7), never the reader's read-only one, and a live transaction's holdings refuse nothing at an OPEN INPUT. A lock directory
the process cannot list is '37' there too. Its READ of a held ordinal not IGNORING LOCK answers '51', and every READ of a
reader whose share mode admits another run unit's writer (`SHARING WITH ALL OTHER`) settles the dead transactions before it
reads, IGNORING LOCK and ADVANCING ON LOCK included (`SequentialConnector.ReadHoldingsGate(previous)` before the retrieval, and
`NextFrameNotHeld` settles again with the record's bytes in hand): the lock-ignoring phrases ignore a live owner's holdings
(§2023:14.9.30.4 GR12, GR22), not a rollback that is owed. ADVANCING ON LOCK passes over a record another transaction holds, as it passes
over a locked one. A settle the host refuses is an I-O status, never an escaping exception: '37' at the OPEN when the
refusal is the authority the process lacks (§2023:14.9.27.4 GR3; the keyed reader's answer too), '30' otherwise and at a READ's entry
(§2023:9.1.13.6 GR1; a permanent error, as `KeyedConnector.Enter` gives); a file-system root named by a dynamic target (a directory
with no lock directory beside it) lists no transactions, so its OPEN is answered by the probe (`FileJournal.Enter`).

**2.2.2.9 CLOSE, re-OPEN, DELETE FILE and termination under commit control.** A covered connector's CLOSE releases its records
(the writer's buffer flushed, an open print line ended), disposes its reader or writer, and KEEPS the host
handle with its region endpoint — the §2023:9.1.15 file lock and the transaction's READ locks — as a `KeptFile`
does for the keyed organizations; the holder file is the REGISTRY's, held from the first change to the retirement
whatever the connector does. A re-OPEN before the next COMMIT or ROLLBACK rebuilds the reader or writer over the kept handle
(2.2.2.4), and an OPEN INPUT of the file by the same run unit in that interval reads its own uncommitted changes (D.2.5; the
one handle sees its own writes). A DELETE FILE under commit control captures (R4) when the transaction is in its base phase,
closes the kept handle, removes the physical file and syncs its directory; the (ALL) holding refuses every other opener until
the COMMIT or ROLLBACK, and the run unit's own OPEN OUTPUT of the name in the same transaction creates the file again (a new
kept handle; REPLACED already, so nothing is journaled), its OPEN INPUT answers '35' (or '05' if OPTIONAL) and its OPEN EXTEND
'35' (or creates, if OPTIONAL), as the standard's file-not-present rules say of a file that is not there. Normal termination
commits every transaction (§2023:14.6.11 GR1, then closes; the runtime's abnormal-termination path runs the file-only rollback of
2.2.2.7 before the process exits, retrying one that is owed; a kill is the entry step's. A SORT or MERGE
whose GIVING file is a covered connector writes through that connector under its transaction (the sort's OPEN OUTPUT is a
capture, its WRITEs are appends); the EC-FLOW conditions of §2023:9.1.18.7 are the compiler's.

**2.2.2.10 LINE SEQUENTIAL and the print stream are COVERED, with the same journal** (an explicit decision;
`docs/CONFORMANCE.md`'s commit row states it). §2023:12.4.5.10.3 GR2 makes a line sequential record *"terminated
by an implementor-defined line delimiter"* and nothing else, so its two changes are the two the journal already undoes: an
append (truncated by L) and an in-place same-span overwrite (GR17 c), the image of the line's bytes at its anchor
`LineRecordCodec.LastStart`, length `LineRecordCodec.LastBytes`). A print file's WRITE ADVANCING arm and a LINAGE file's margins and form feeds are
appends. The byte-order mark of a UTF-8 line sequential file (DOC-A.1-115) is written at creation and is part of the before
file or lies below L, never inside a record. Nothing in the journal is organization-specific but the ordinal a record names
(a line's ordinal is its line number, as `_readOrdinal` counts it), which is why one journal serves the three framings and the
print stream.

**2.2.2.11 The shapes the owner rejected ("option a approved"), kept with what each loses
so they are not re-asked.** The owner was shown four, with the costs of 2.2.2.13 and the losses below, and chose (A), this
section. **(B) Memory-only undo:** the same transaction, holdings and lock test (2.2.2.3) with the record kept in the run
unit's memory (`FileRegistry`), the before file replaced by an in-memory copy of F (O(file) memory at an OPEN OUTPUT of an
existing file or a DELETE FILE), and the COMMIT reduced to F's sync. What it loses: a run unit that is KILLED or loses power
under an open transaction leaves its uncommitted appends and overwrites in F for ever (no entry can roll them back: nothing
durable says what they were), other run units' lock tests cannot see a dead owner's holdings (they died with its memory),
and the keyed organization's §2023:9.1.18.5 promise does not hold for the sequential one — a program's indexed file rolls back
after a crash and its sequential file beside it does not; `docs/CONFORMANCE.md` would record it under §2023:9.1.18.5 as a
documented determination with the cause, and the crash rows for the kill and the power loss would be witnesses
of that determination rather than of a restoration. The runtime's own abnormal-termination path (a fatal exception
condition, §2023:14.6.12) still restores under it, since the process still runs it. It is cheaper by one directory listing per
writable OPEN and one sync per covered REWRITE, and by every line of 2.2.2.4 to 2.2.2.8 that touches a file; the model of
2.2.2.12 would still apply to it with the medium's "die" and "power" modes re-read as witnesses of the determination.
**(C) The journal elsewhere** — a per-machine or per-user directory keyed by the file's physical name: nothing beside the
data file and no write permission needed there, but the crash promise holds only when the next entry runs on the same
machine as the same user; two machines sharing a file, or two users on one machine, silently get (B)'s behaviour, a reader
cannot tell which case it is in, and the lock directory's measured rules (`SidecarLockFiles`) give
way to a new location rule. **(D) A header inside the file:** rejected in 2.2.2.4 — it stops a record sequential file being
plain bytes and a line sequential file being plain text, the interchange property 2.2's shapes exist for. **Why (A):**
PB802's words targeted a persistent catalog consulted at every OPEN; the journal has none of the properties that made the
catalog objectionable (it is transient, consumed by the next entry, and describes no attribute of F, which stays byte-identical
to what a program without transactions would write), its mechanism already exists in the runtime, and (B) is the only shape
honest about what it gives up, which is the one promise a transaction exists to keep.

**2.2.2.12 Every crash point and every interleaving, executed — the model, and the rows it names.** The owner's rule for a
concurrent design is an executable model, reviewed only
once it passes. The model of this section is **`scripts/models/sequential_journal_model.py`**, a hand-run model: it runs the protocol of 2.2.2.4–2.2.2.9 — the three files, the entry mutex, the kept
handle, the region READ locks, the holder's liveness, every write, sync, directory sync, create and delete in the order the
rules state — over a medium that REFUSES any one operation (the process continues), KILLS the run unit at any operation (its
locks and handles go, its unsynced writes stay in the operating environment's cache), or LOSES POWER at any operation (every
file keeps a prefix of its unsynced writes, a file created without a directory sync vanishes, a file deleted without one
returns), with a second run unit — outside commit control, and under its own: committed, rolled back, and left open across
the rest of the first's program and then committed, rolled back, killed, or appending first — run at every interleaving
point of the first: before every medium operation, and before every statement, where a ROLLBACK, a writable OPEN, a DELETE
FILE or a COMMIT takes the entry mutex as its first act (offered the points before medium operations only, the second run
unit could never begin between an append and the ROLLBACK that undid it, and the row named for J3 would be a dead witness) — and after "the next entry" (a fresh run unit's writable OPEN) asserts four invariants: **I1** F holds exactly the state at the
last COMMIT (the journal open, or torn) or exactly the state the COMMIT made durable (its decision synced), never a third, and
the program was told success only in the second case; **I2** nothing another run unit changed is undone, and a record another
run unit holds a lock on is never written by a rollback; **I3** no holder, record, before file or lock directory is left
behind; **I4** a capture or a DELETE FILE never runs while another connector holds the file. A run sweeps the named
rows below and every legal program of up to four statements over an absent and a present file, OPTIONAL and not — 333,000
runs in about twenty seconds; a hand run (`--depth 5`) sweeps 684,000. **Its worth is proved in the same run**: the model applies each named MUTATION of the protocol — each composition error put in (`J1`, an `R`
record journaled after a capture; `J2`, a creation journaled as a truncation to nothing; `J3`, L read at the begin) and
R1's, R3's and R4's write-ahead order broken — each naming the rows below that must catch it, its WITNESSES, and requires
each witness RED under its mutation on its own (a RED from some other row proves nothing about the row named for the
finding), so a change that weakens the oracle, the fault injector or a row shows as a
watchdog that does not bite (`--mutations` runs that arm alone, `--mutation <name>` applies one to a hand sweep). It models the PROTOCOL, not the bytes (a record is a token,
L a count, a checksum "the record is whole or it is not"); the bytes are the runtime's, whose **`IHostMedium` seam** (`IO/Host/IHostMedium.cs`) — `HostFile`'s
roles that change a file or a name (`OpenConnectorStream`, `OpenConnectorWriteStream`, `OpenAuxiliary`, `OpenTransient` for the
journal's files, `OpenRerunDevice` for a RERUN clause's device (§2.2.4), `OpenMessageDevice` for a message device (DESIGN-communication-facility §6 "Devices"), the removal of a file, `SyncDirectory`, the lock-directory listing, the holder's publication and probe, the
retirement of a name and of the directory, the entry mutex) made instance-scoped on the run unit (`FileRegistry.Medium`, handed
to every sequential connector and journal through `FileJournals`; the production implementation is
`HostMedium.Production`, which is `HostFile` and nothing else, as `RunUnitPageMedium` is the production `IPageMedium`), with a
test medium (`FaultHostMedium`, the unit tests') that logs every operation, REFUSES the n-th, DIES at it (the run unit's handles
and holders closed as a killed process's, its unsynced writes kept), or LOSES POWER at it (every file keeps its last synced
bytes and, only when a directory sync made it durable, its name — or, in the adversarial mode, every physical file keeps what
the operating environment was handed while the journal's files keep only what was synced), and no host change past the medium in
the connector and the journal, making the seam complete — re-runs the same rows over real files, framings and CRCs. The
keyed organizations keep their own seam (`IPageMedium`, 2.2.1.12). The
rows, each a named scenario of the model and each run there in the refusal, death and power-loss modes at every operation and
with the second run unit at every boundary; the expected state in every row is I1's:

| row (the model's name) | the program | what it holds |
|---|---|---|
| J1 capture then REWRITE | F = C1 C2 C3; OPEN OUTPUT, WRITE X1 X2, CLOSE, OPEN I-O, READ, REWRITE Y1, ROLLBACK | nothing after the capture is journaled; F = C1 C2 C3 (the mutation `J1` gives X1 C2 C3) |
| J1 append then capture | F = C1 C2; OPEN EXTEND, WRITE X1, CLOSE, OPEN OUTPUT, WRITE X2, ROLLBACK | the before file holds C1 C2 X1; truncated to L after the restore: C1 C2 |
| REWRITE then capture | F = C1 C2; OPEN I-O, READ, REWRITE Y1, CLOSE, OPEN OUTPUT, WRITE X1, ROLLBACK | the base phase's image applies to the restored file: C1 C2 |
| J2 OPTIONAL created by OPEN EXTEND | F absent, OPTIONAL; OPEN EXTEND ('05'), WRITE X1, ROLLBACK, CLOSE, OPEN INPUT | the file removed; the OPEN INPUT answers '05' (the mutation `J2` leaves an empty file: '00') |
| J2 created by OPEN OUTPUT | F absent; OPEN OUTPUT, WRITE X1, ROLLBACK, CLOSE, OPEN INPUT | removed; '35' |
| DELETE FILE then re-create then ROLLBACK | F = C1 C2; DELETE FILE, OPEN OUTPUT, WRITE X1, CLOSE, ROLLBACK, OPEN INPUT | the re-creation is REPLACED-phase and unjournaled; the before file restores C1 C2 |
| DELETE FILE then COMMIT | F = C1 C2; DELETE FILE, COMMIT, OPEN INPUT | absent, durably (the directory synced before the decision); '35' |
| create, DELETE FILE, re-create, COMMIT | F absent; OPEN OUTPUT, WRITE X1, CLOSE, DELETE FILE, OPEN OUTPUT, WRITE X2, COMMIT | X2; a refusal or death anywhere before the decision: absent |
| first WRITE under EXTEND | F = C1 C2; OPEN EXTEND, WRITE X1, COMMIT | no journal and F intact / header torn: nothing to undo / F at L after the entry's rollback / committed only after the decision |
| REWRITE twice, ROLLBACK | F = C1 C2; OPEN I-O, READ, REWRITE Y1, REWRITE Y2, ROLLBACK | one image (C1); the record torn → ignored and F's record as it was |
| COMMIT then more, ROLLBACK | F = C1; OPEN EXTEND, WRITE X1, COMMIT, WRITE X2, ROLLBACK | C1 X1: the second transaction's L is the first's committed length |
| CLOSE under commit, then COMMIT | F = C1; OPEN EXTEND, WRITE X1, CLOSE, COMMIT | the handle kept through the CLOSE (another run unit's `NO OTHER` OPEN '61' until the COMMIT), released by the COMMIT |
| J3 a transaction begun beside another's append, undone | F = C1 C2; the first: OPEN EXTEND, WRITE X1, CLOSE, ROLLBACK; the second, covered, at every point of the first: OPEN I-O, READ, REWRITE BY1, CLOSE, left open, and after the first's program ROLLBACK · dies · OPEN EXTEND, WRITE B2, ROLLBACK or COMMIT | the second's journal has no L until its own first append, so after the first's ROLLBACK its rollback restores C1 and truncates nothing — C1 C2, never C1 C2 and zero bytes (what an L = 3, read at a begin between the first's append and its ROLLBACK, would give: the mutation `J3`'s first witness, a point only the statement boundary reaches); its own append after the first's ROLLBACK writes L = 2 and is undone to C1 C2, committed to BY1 C2 B2 |
| J3 a transaction begun beside another's append, committed | F = C1 C2; the first: OPEN EXTEND, WRITE X1, CLOSE, COMMIT; the second as above | after the first's COMMIT the second's rollback cuts nothing of X1, even begun between the first's begin and its write (an L = 2 read at the begin would cut it: the in-flight twin, the mutation's second witness) — C1 C2 X1 after its rollback, BY1 C2 X1 after its commit |
| every row × the COMMIT's regions | F synced · directory synced · `D C` written · `D C` synced · the retirement's deletes | region 1: unsuccessful, F at the previous COMMIT after item 8's rollback; region 2: success, the retirement completed by the next entry or the holder's own; region 3: reversed and rolled back, or marked and settled by the next entry — never a third state |
| every row × the second run unit | append · rewrite of ordinal 0 · rewrite of ordinal 1 · truncate · DELETE FILE · read; plain, and covered with COMMIT, with ROLLBACK, and left open across the rest of the first's program and then committed, rolled back, killed, or appending and then committed or rolled back; at every medium operation and every statement boundary of the first | '51' to a WRITE while any transaction lives; '51' to a REWRITE of a held ordinal and '00' to one below L the first did not touch, which the first's ROLLBACK leaves (I2); '61' to an OPEN OUTPUT, a DELETE FILE and every writable OPEN of a REPLACED file; a read sees F as it stands; the first run unit's death after the second's statement is settled before the second's next change |
| a journal this process may not read | B's WRITE entry · B's OPEN EXTEND | '51' / '61', never a silent proceed (the `IHostMedium` rows; the model has no permissions) |
| a lock directory this process may not list | a writable OPEN · a covered DELETE FILE | '37', F unchanged (`unit:SequentialCommitControlTests.A_lock_directory_this_process_may_not_list_is_the_authority_an_open_or_delete_file_lacks`) |
| a lock directory the process may not create | the first covered change | '30' at that statement (R1 refused), F unchanged |

**2.2.2.13 What the journal is made of, and what it costs.** Every file an APPLY COMMIT clause names is under commit control, whatever its organization.
The verb arms are `SequentialConnector`'s own, with `OverwriteInPlace` the one in-place overwrite,
`ReleaseRecord` the one release and `SharedAppendStream` beneath them; the entry mutex is `EntryMutexByte` of 2.2.1.8's
map, expressed by `SidecarRegionLocks` on every host; the holder file follows `SidecarLockFiles`' holder, probe and retirement
rules. The journal's own parts are `IO/Sharing/FileJournal.cs` (the three files, the drawing of the id, the
five rules, the settle), the kept handle under commit control, the entry step, the lock test's journal arm, the `IHostMedium`
seam and its simulator, and the model `scripts/models/sequential_journal_model.py`, which holds a row for every case the
implementation has. Measured without a clock, through the medium's
operation log: a covered WRITE adds zero journal operations after the transaction's first, which adds one append and one
sync (R3); a covered REWRITE in the base phase adds one append and one sync; a capture adds one copy of F, two syncs and one directory sync; a COMMIT adds one sync of F, one directory sync, one
write and one sync of the record, and the retirement's three deletes and directory sync; a writable OPEN of an uncovered file
adds one directory listing and nothing else, and its WRITE nothing under a posture that admits no other writer (under
`SHARING WITH ALL OTHER`, one hold of the entry mutex and one question for its count, 2.2.2.3's uncovered change); a rollback of a transaction with m rewritten records and a appended ones writes
m records, one truncation when a > 0 and one sync, never a byte of another connector's record.

**2.2.2.14 The DELETE FILE of a relative or indexed file, and its creation, have the sequential file's notes (`DeleteFileStatement.DeleteCovered`, `RunUnitChanges.Create`).** An OPEN OUTPUT of such a file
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

**2.2.2.15 The protocol between run units, one for every organization.** The two engines keep a transaction in different places, a
sequential file and a captured keyed one in the journal beside the file, a keyed file in its own pages. What one run unit may conclude about
another is the same in both. ENTRY MUTEX below is `EntryMutexByte` for a journal and the store mutex for a keyed file; LIVENESS is the
holder file `txn-<id>.live` and the byte `OwnerLivenessByte`.

1. **Who may recover, and when.** A transaction is rolled back or completed for its owner only by a run unit that (a) holds the entry
   mutex exclusively, (b) has read the state of the file AFTER it got the mutex, the directory listing and the record for a journal, page 2 for a
   store, and (c) finds in that state an entry whose liveness is free at that moment. A liveness that cannot be asked is held. State read
   before the hold proves nothing: the owner may have committed since and others may have built on its pages. So every entry of a store, an OPEN that finds
   the store live in its run unit included, reads page 2 again (`KeyedStore.Open` enters as a statement does) before the dead-owner step.
2. **A name belongs to one transaction for ever.** COMMIT removes the files of its own journal without the entry mutex, and a prober
   removes the files of a dead one, so a removal can come late. It must then find no other transaction: a journal's id is a random 63-bit number,
   never a number that became free, and a keyed id comes from the mint of page 2, which only rises. A lock holder removes its name once
   (`SidecarLockFiles.LockFileHolder`), and again only when the first removal did not take the name.
3. **How an owner proves it lives.** Its liveness is taken before the first page or record of the transaction is written and given back
   after the last one is retired. In between it is held through a handle that stays: the holder file for a journal, and for a store the handle of the
   covered connector that made the first change, which a CLOSE keeps until COMMIT or ROLLBACK. It moves only to the handle that takes the place of
   that one (a re-OPEN of the same connector) and never to the handle of another connector of the run unit that opens the file, whose CLOSE would end it.
4. **What a record keeps from its first change to COMMIT or ROLLBACK.** The transaction holds it, by what identifies the record and not by where its bytes
   are: the ordinal for a sequential file, whatever its framing, the prime key or the relative record number for a keyed one. It holds with it every record it appended
   (all from L on), every unique alternate value it freed, and the whole file once replaced. The holding is written before the change is. A COMMIT ends it and with
   it the locks of the READs, so a record that is rewritten after a COMMIT is held by the REWRITE alone, and every later test must find it there.
   A journal whose holder lives and whose record is not there, or has no complete header, holds nothing: its transaction has changed nothing yet, because the record is on the
   medium before the first change, or it has ended, because the record goes before the holder does. That is true however long its run unit takes between the two steps (a
   directory sync on a loaded disk, a stopped process), so nobody waits for it and an OPEN that shares the file is not refused '61'.
5. **A test and the act it permits are one step.** A change tests the holdings and begins its transaction, or makes its record, under one hold of the entry
   mutex. A covered REWRITE whose transaction stands takes the record's lock and asks the holdings again with the lock held, before it takes the image. A READ of a
   sequential file under `SHARING WITH ALL OTHER` holds the entry mutex SHARED from the listing to the last byte of its record, so no transaction begins, rolls back or
   is settled in between and readers do not wait for each other; a transaction that was there before can still write, so its holdings are read again after
   the bytes, and what it announced in between is not delivered. A keyed READ holds the store mutex shared for the same span. A run unit that waits for the entry
   mutex exclusively is let in before new readers. A record that is in the connector's areas already needs no hold (2.2.2.3).
6. **What a connector may assume of the other connectors of its run unit.** They share the run unit's transaction on the file and, for a keyed file, the store
   object. That object is never known to be current, because another run unit can have written since its last statement. Their handles are their
   own: closing one ends nothing of the transaction. A connector that no APPLY COMMIT clause names meets the run unit's own transaction as any other.
7. **The order of the locks, and who waits for what.** ENTRY MUTEX (the journal's), then STORE MUTEX, then RECORD LOCK, then the journal's own files. A run unit waits
   without a time limit for the two mutexes alone; it asks for a record lock without waiting whenever it holds a mutex. So a record lock may be held while a mutex is
   waited for (a sequential READ has its record's lock before its retrieval takes the entry mutex shared, and a transaction holds the locks of all its READs), and
   no second endpoint of the run unit asks for a mutex that one of its endpoints holds, because a step is given the endpoint its caller holds the mutex with.
   This closes no circle: whoever holds a mutex waits for no record lock and gives the mutex back at the end of the attempt. A record operation or
   file sharing conflict ends the attempt, and every mutex goes back BEFORE the statement's RETRY phrase waits: `RetryLoop` waits outside
   `EnterChange`'s and `JournalLockTest`'s step, `DeleteCovered`'s attempt and the keyed statement (`WaitOutsideStatement`). A REWRITE ... RETRY FOREVER whose record another
   run unit has locked therefore leaves the entry mutex free, and the holder's READ, REWRITE, UNLOCK, COMMIT, ROLLBACK and CLOSE proceed. A wait for a mutex ends with the
   attempt of the run unit that has it (at the longest the copy of a file that is replaced, or a dead transaction's rollback) or with that run unit, so a READ without a RETRY
   phrase ends with its status. While a mutex is held, the only waits are the bounded one of rule 4 and the instant in which another run unit asks about an announcement
   byte.
8. **A lock is asked for, and asked about, only for a record that is there.** A sequential READ at the end of the file names a record that the next WRITE brings; a lock on it, held for the
   length of the READ, would refuse that WRITE with a '51' that depends on the moment. So the READ first asks, under one shared hold of the entry mutex, whether the file has data where
   the record starts and whether a live transaction holds it (`ReadHoldingsGate`). A record that is there and held by none stays: only its own transaction could take it away. When
   there is none, the READ asks nothing about a lock, and if the retrieval then finds one that has come since, the READ runs again. A keyed READ and a keyed WRITE exclude each other by the
   store mutex. The question whether a record is locked takes nothing on any host: Linux asks with `F_OFD_GETLK`, the lock files are listed, and Windows reads the byte, which a mandatory
   lock refuses.

`unit:SequentialJournalTests`, `unit:SequentialCommitControlTests` and `unit:CommitRollbackRuntimeTests` hold the rules one by one with two owners in one process; the race of
rule 2 and the readers of rule 5 need two processes that run freely. `unit:WriteWithLockCompetitionTests` holds rule 7: the competing READ runs in a thread of its own, as in another
run unit, because on the statement's own thread it would wait for the mutex its caller holds, which no other process can bring about.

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
