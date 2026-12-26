// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.Messaging;
using WiseOwl.Cobol.Runtime.Screens;

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// The single owner of all run-unit-lifetime state (ISO §2023:14.6.1 run unit; DESIGN-runtime-library §2.1).
/// Replaces the five independent process-global static stores: one instance per run unit owning the program
/// table, the EC engine, the EXTERNAL store, the MODULE-NAME stack, the file registry, the clock, and the FUNCTION RANDOM
/// sequence (the sixth store). The
/// ambient current run unit is an <see cref="AsyncLocal{T}"/> so a host that thread-hops or runs run units
/// concurrently each see their own (uniform threading model — the former <c>[ThreadStatic]</c>-vs-plain-static
/// split is gone). The pre-existing static facades (<see cref="ProgramRegistry"/>, <see cref="ExceptionState"/>,
/// <see cref="CobolFile"/>, <see cref="CobolModule"/>, <see cref="ExternalStore"/>) remain the emitted surface
/// as thin delegators over <see cref="Current"/>, so generated code is byte-stable pre-G8. <b>A new run unit is a
/// NEW <see cref="RunUnit"/> object, on every path</b>: the emitted driver's
/// <c>ProgramRegistry.Reset()</c> is <see cref="Begin"/>, and a host's <see cref="Run"/> constructs one too — so no
/// member can be forgotten by a hand-written reset list (the switch, locale and report-flow state all were, and
/// survived into the next run unit a host began in the same process). The §2023:14.6.11 implicit CloseAll and the
/// §2023:14.6.12 abnormal-termination surface are runtime-side — <see cref="ProgramTable.RunMain"/> and <see cref="Terminate"/>.
/// </summary>
[GeneratedCodeCallable]
public sealed class RunUnit
{
    private static readonly AsyncLocal<RunUnit?> _current = new();

    /// <summary>The ambient current run unit — lazily established if none (the delegating static facades reach
    /// state through this, so a plain generated <c>Main</c> works without ever naming <see cref="RunUnit"/>).</summary>
    [GeneratedCodeCallable]
    public static RunUnit Current => _current.Value ??= new RunUnit();

    /// <summary>The ambient current run unit, or null when none has been established (diagnostic/host use).</summary>
    internal static RunUnit? TryCurrent => _current.Value;

    /// <summary>⛔ THE ONE QUESTION A COMPILE-TIME FOLD ASKS OF A RUNTIME BODY (kb/Work PB6898): does it complete from its arguments
    /// alone? <paramref name="body"/> runs with NO ambient run unit established; if it reads <see cref="Current"/> at all (the clock,
    /// the random sequence, the locale, the last-exception register, the checking flags an argument error consults, the activation's
    /// edition) the lazily created run unit shows it, and a body that throws is not constant either. Either answers false and the
    /// caller keeps the run-time call, so a call that can raise an exception condition, or whose value is run-unit state, keeps exactly
    /// its run-time behaviour: the same body, not a second implementation, decides. The prior ambient run unit is restored.</summary>
    public static bool TryRunAmbientFree(Action body)
    {
        var prior = _current.Value;
        _current.Value = null;
        try
        {
            body();
            return _current.Value is null;
        }
        catch (Exception)
        {
            return false;
        }
        finally
        {
            _current.Value = prior;
        }
    }

    public RunUnit()
    {
        Screen = new RunUnitScreen(this);
        Files.Owing = NoteOwing;
        Messaging = new MessagingPeer(() => MessagingSettings);
        Exceptions = new ExceptionEngine(Modules);   // the staged-RAISING slot names its activation
        Programs = new ProgramTable(this);
        Transactions = new TransactionControl(Files, Modules, SortFiles, Exceptions);
        // ⛔ No setting is read here: an unreadable one stops the run, and no activation boundary encloses
        // a constructor, so the stop would escape as a raw CLR exception. CollationRuntime.Initialize runs at the
        // boundaries (ProgramTable.RunOnThisThread, CallFromHost); the other settings are read at their first use.
    }

    /// <summary>The run-unit program registry (name resolution, §2023:14.6.2.3 state model, CANCEL).</summary>
    public ProgramTable Programs { get; }

    /// <summary>The run-unit-wide LAST EXCEPTION STATUS register + propagation slots (§2023:14.6.13.1.1).</summary>
    public ExceptionEngine Exceptions { get; }

    /// <summary>The run-unit EXTERNAL data store (§2023:8.6.7 / §2023:13.18.22).</summary>
    public ExternalTable External { get; } = new();

    /// <summary>The FUNCTION MODULE-NAME call-name stack (§2023:15.65).</summary>
    public ModuleStack Modules { get; } = new();

    /// <summary>The external-switch store (§2023:12.3.7.4 GR4 NOTE 1 — switch scope is the run unit).</summary>
    public SwitchStore Switches { get; } = new();

    /// <summary>What this run unit has rendered as slot-image tokens, so a file's pointer and message-tag leaves read back as the
    /// references they were written from (<see cref="PointerImage"/>, <see cref="MessageTagImage"/>).</summary>
    internal SlotImageTable SlotImages { get; } = new();

    /// <summary>The run-unit file-connector registry (§2023:9.1; owns the physical-file sharing table).</summary>
    internal FileRegistry Files { get; } = new();

    /// <summary>The run unit's commit and rollback (§2023:9.1.18): its active APPLY COMMIT clauses and the
    /// COMMIT and ROLLBACK statements over them and <see cref="Files"/>.</summary>
    internal TransactionControl Transactions { get; }

    /// <summary>The run unit's dialogue with the message control system (ISO/IEC 1989:2002 Annex A.2): the portions of messages
    /// it has begun to send or receive, which ISO/IEC 1989:2002 14.5.10 rule 2 eliminates when the run unit ends.</summary>
    internal Communication.MessageControlSession MessageControl { get; } = new();

    /// <summary>The run unit's peer of the 2023 asynchronous messaging facility (ISO §2023:14.9.38 SEND, §2023:14.9.31 RECEIVE; docs/rearchitecture/DESIGN-message-control.md §5.5): a cheap shell whose socket directory, transport and protocol exist from the run unit's first messaging statement, or from its beginning when
    /// <see cref="MessagingSettings.ServedName"/> is set. <see cref="Terminate"/> ends it (design 5.6). Independent of <see cref="MessageControl"/>,
    /// the communication facility's.</summary>
    internal MessagingPeer Messaging { get; }

    /// <summary>What the host decides about this run unit's 2023 messaging: the MCS directory, the name it serves, its notify socket, the time source of a CONTINUE AFTER
    /// deadline and the server definitions (docs/rearchitecture/DESIGN-message-control.md §5.5). HOST CONFIGURATION like <see cref="Clock"/> (<see cref="HostConfiguration"/>):
    /// two run units of one process can differ, and the one <see cref="Begin"/> starts inherits it.</summary>
    public MessagingSettings MessagingSettings { get; set; } = new();

    /// <summary>The run unit's sort-merge file stores (ISO §2023:14.9.40 / §2023:14.9.24) — the in-memory SD
    /// buffers of the SORT/MERGE statements this run unit executes, which no other run unit can see or mutate.</summary>
    internal SortFileTable SortFiles { get; } = new();

    /// <summary>The run unit's ONE current FUNCTION RANDOM sequence (ISO §2023:15.75.3 AR4 — the implementor seed belongs
    /// to "the first reference to this function in the run unit").</summary>
    public RandomSequence Random { get; } = new();

    /// <summary>The run unit's Report Writer control-flow state: the USE BEFORE REPORTING range
    /// (ISO §2023:14.9.49.4 GR10 — <see cref="ReportFlowState"/> records why the range is the RUN UNIT's).</summary>
    public ReportFlowState ReportFlow { get; } = new();

    /// <summary>The run unit's clock (ISO §2023:14.9.1.4 GR7; injectable — a test may set a fixed clock). HOST
    /// CONFIGURATION, not run-unit state: a run unit <see cref="Begin"/> starts inherits it from the ambient run unit
    /// it replaces (<see cref="HostConfiguration"/>).</summary>
    public IClock Clock { get; set; } = SystemClock.Instance;

    /// <summary>The run unit's terminal: the device of its screens (ISO §2023:9.2.1; docs/rearchitecture/DESIGN-screen-facility.md
    /// section 4.2). A run unit that a host embeds has none (a <see cref="NoTerminal"/> of its own) until the host assigns one; a
    /// process entry installs the console's. HOST CONFIGURATION like <see cref="Clock"/> (<see cref="HostConfiguration"/>): a run
    /// unit that another one starts has the same terminal object, and with it the same screen, because the screen and the screen
    /// mode belong to the terminal.</summary>
    public ITerminal Terminal { get; set; } = new NoTerminal();

    /// <summary>The run unit's use of its terminal's screen, which begins at its first screen statement and ends in
    /// <see cref="Terminate"/>.</summary>
    internal RunUnitScreen Screen { get; }

    /// <summary>The run unit uses its terminal's screen: it owes the terminal its leaving, at its own boundary or at the process's
    /// (<see cref="EndAtProcessExit"/>).</summary>
    internal void NoteTerminalUse() => NoteOwing(true);

    /// <summary>The run unit's LOCALE state (ISO §2023:8.2.1 / §2023:14.6.6; DESIGN-locale-facility §4.3): the two implementor
    /// defaults (determination L2) and the locale current per category — what a LOCALE-based collating sequence
    /// resolves at each use (<see cref="LocaleCollation"/>).</summary>
    [GeneratedCodeCallable]
    public LocaleState Locale { get; } = new();

    /// <summary>The X3.23-1985 OBJECT-TIME (run-time) debug switch (the '85 debug module — deleted 2002, absent 2023;
    /// WiseOwl COBOL models the facility only at <c>--std 85</c>, VCR Table 7 row 7.17). §1985:XV.1.3.4: "This switch
    /// cannot be addressed in the program; it is controlled outside the COBOL environment", and "Recompilation of the
    /// source program is not required to provide or take away this facility". The COMPILE-time switch (SOURCE-COMPUTER …
    /// WITH DEBUGGING MODE) gates whether the debug scaffolding is emitted at all; this one gates whether the emitted
    /// triggers fire, and the emitted <c>__RunDebug</c> helper reads it at each trigger. Unless a host sets it, its value
    /// is the environment variable <see cref="DebugSwitchVariable"/>, read at its first use in the run unit: <c>OFF</c>
    /// takes the facility away from a program built WITH DEBUGGING MODE, and <c>ON</c>, empty or unset gives it (the
    /// CCVS posture), so a user of a built program turns it either way with no recompilation. A value
    /// that is neither stops the run (an input the runtime cannot resolve; the rule for the clock pin).
    /// HOST CONFIGURATION like <see cref="Clock"/> (<see cref="HostConfiguration"/>).</summary>
    [GeneratedCodeCallable]
    public bool DebugMode
    {
        get => _debugMode ??= DebugSwitchFromEnvironment();
        set => _debugMode = value;
    }

    /// <summary>The value a host set, or the one <see cref="DebugSwitchVariable"/> gave at first use; null until then, so
    /// a run unit <see cref="Begin"/> starts carries over the host's choice without reading the environment for a
    /// program that has no debugging section.</summary>
    private bool? _debugMode;

    /// <summary>The environment variable that turns the object-time debug switch (<see cref="DebugMode"/>):
    /// <c>WISEOWL_COBOL_DEBUG</c>. Registered in <see cref="RuntimeConfig"/>.</summary>
    public const string DebugSwitchVariable = "WISEOWL_COBOL_DEBUG";

    /// <summary>The switch as <see cref="DebugSwitchVariable"/> sets it: OFF is off; ON, empty or unset is on (compared
    /// without regard to case, surrounding spaces ignored); any other value stops the run, naming the variable.</summary>
    private static bool DebugSwitchFromEnvironment()
    {
        string value = (Environment.GetEnvironmentVariable(DebugSwitchVariable) ?? "").Trim();
        if (value.Length == 0 || value.Equals("ON", StringComparison.OrdinalIgnoreCase)) return true;   // not a COBOL word: an environment variable value
        if (value.Equals("OFF", StringComparison.OrdinalIgnoreCase)) return false;   // not a COBOL word: an environment variable value
        throw EnvironmentSetting.Unreadable(DebugSwitchVariable, value, "ON or OFF (the object-time debug switch, §1985:XV.1.3.4)",
            "leave the switch on");
    }

    /// <summary>The names of the members that are HOST CONFIGURATION rather than run-unit state: set by the host
    /// (or a test) that embeds the runtime, not by any COBOL statement, and carried from the ambient run unit into
    /// the one <see cref="Begin"/> starts in its place — a host that injects a fixed clock and then runs a compiled
    /// program's <c>Main</c> (whose first statement begins the run unit) keeps its clock. Every OTHER member is
    /// fresh in a new run unit; <c>RunUnitStateDriftTests</c> holds both halves by reflection.</summary>
    public static IReadOnlyList<string> HostConfiguration { get; } = [nameof(Clock), nameof(DebugMode), nameof(MessagingSettings), nameof(Terminal)];

    /// <summary>The run unit's FACTORY OBJECTS, one per class, created at the first reference in THIS run unit
    /// (ISO §2023:9.3.14.2: "A factory object is created before it is first referenced by a run unit", and "deleted
    /// after it is last referenced by a run unit" — both lifetimes are the RUN UNIT's). A factory
    /// is therefore never a process-lifetime <c>static readonly</c> singleton on its generated class: its factory data —
    /// and every instance object, ALLOCATEd area and dynamic item reachable from it — would outlive the run unit and be
    /// visible to the next one a host begins in the same process, contrary to §2023:14.6.11 items 3, 4 and 6. Keyed by
    /// the generated factory type; a run unit executes on one logical thread, so the table needs no lock.</summary>
    private readonly Dictionary<Type, CobolObject> _factoryObjects = [];

    /// <summary>The factory object of the class whose generated factory type is <typeparamref name="T"/> in this
    /// run unit, created on first reference (the emitted <c>__Instance</c> property reads it). Creation runs the
    /// generated constructor — the factory's VALUE initialization and its file registrations (§2023:9.1.4) — once per
    /// run unit.
    /// <para>⛔ THE ONE RESOURCE AN INVOKE CHECKS (ISO §2023:14.9.23.4 GR7b): "If the method is not found or the resources
    /// necessary to execute the method are not available, the EC-OO-METHOD exception condition is set to exist". The
    /// implementor defines which resources are checked (Annex A.1 item 102; docs/CONFORMANCE.md DOC-A.1-102), and this is
    /// it: the class's type initialization, which the first reference to its factory object triggers, completes. A class
    /// whose type initializer throws is a class whose method cannot be executed, so it is EC-OO-METHOD here — never the
    /// raw <see cref="TypeInitializationException"/> the CLR would hand an unchecked program. The CLR
    /// remembers the failure, so every later reference to that class raises it again.</para></summary>
    [GeneratedCodeCallable]
    public T FactoryObject<T>() where T : CobolObject, new()
    {
        if (_factoryObjects.TryGetValue(typeof(T), out var existing)) return (T)existing;
        T created;
        // `new T()` through a type parameter is Activator.CreateInstance<T>(), which WRAPS whatever the constructor (or the
        // type initializer it triggers) throws in a System.Reflection.TargetInvocationException: unwrap it, so a condition the generated
        // constructor raises reaches the COBOL boundary as itself, and a failed initialization is the EC below.
        try { created = new T(); }
        catch (System.Reflection.TargetInvocationException wrapped) when (wrapped.InnerException is { } inner)
        {
            if (inner is TypeInitializationException initFailed) throw InitializationFailure(typeof(T), initFailed);
            System.Runtime.ExceptionServices.ExceptionDispatchInfo.Capture(inner).Throw();
            throw;   // unreachable: Throw() never returns
        }
        catch (TypeInitializationException initFailed) { throw InitializationFailure(typeof(T), initFailed); }
        _factoryObjects.Add(typeof(T), created);
        // The class's (and every superclass's) METHOD working-storage is static data: its first method activation
        // in this run unit is always preceded by this creation, because a method runs on a factory object or on an
        // instance its factory's New made — so the class adopts its static storage into this run unit HERE.
        created.__AdoptRunUnitStorage(this);
        return created;
    }

    /// <summary>The class could not be initialized (§2023:14.9.23.4 GR7b, the resource this implementation checks; DOC-A.1-102).
    /// EC-OO-METHOD is raised when checking for it is enabled in this run unit's current statement; otherwise the run unit
    /// terminates with no condition raised (<see cref="ExceptionEngine.Violation"/>). Returns the stop to throw.</summary>
    private CobolImplementorFatalException InitializationFailure(Type factory, TypeInitializationException failure) =>
        Exceptions.Violation(CheckedCondition.OoMethod,
            $"INVOKE: the class '{factory.Name}' could not be initialized, so its method cannot be executed "
            + $"({CodeLoadFaults.FaultText(failure.InnerException ?? failure)}; ISO §2023:14.9.23.4 GR7b)");

    /// <summary>The static-storage resets this run unit has ADOPTED, in adoption order. Static data
    /// — a RECURSIVE program's or a function's WORKING-STORAGE (§2023:13.5.4 GR1) and a class's METHOD WORKING-STORAGE (OO
    /// deep-dive D3) — is a C# static on its generated type, so it is the ONE kind of run-unit state that a new
    /// <see cref="RunUnit"/> object cannot make fresh by construction. The set is keyed by the reset delegate (two
    /// delegates of one static method are equal), so a class reached through several subclass factories adopts once.</summary>
    private readonly List<Action> _staticStorage = [];
    private readonly HashSet<Action> _adoptedStaticStorage = [];

    /// <summary>Adopt one unit's static storage into this run unit: its <paramref name="reset"/> runs NOW — ISO
    /// §2023:14.6.2.3.2 case 1, "The first time the function, method, or program in which it is described is activated in
    /// a run unit", holds even when the same loaded module served an earlier run unit in this process — and again at
    /// <see cref="Terminate"/>. Adopting the same reset twice is a no-op, and a reset that throws is not adopted.</summary>
    [GeneratedCodeCallable]
    public void AdoptStaticStorage(Action reset)
    {
        if (_adoptedStaticStorage.Contains(reset)) return;
        reset();   // first: a reset that throws is not adopted, so nothing of it is left to throw again at Terminate
        _adoptedStaticStorage.Add(reset);
        _staticStorage.Add(reset);
    }

    /// <summary>Normal and abnormal run-unit termination's runtime epilogue — ONE method for every boundary
    /// (<see cref="ProgramTable.RunMain"/>'s, <see cref="Run"/>'s and a host activation's, <see cref="EndForHost"/>),
    /// idempotent so a host that nests them runs it harmlessly twice. ISO §2023:14.6.11 GR2: "An implicit CLOSE statement without any phrases is executed for each file
    /// that is in the open mode" (also after an abnormal termination, §2023:14.6.12). Then every adopted static storage
    /// returns to its initial state, which RELEASES what it held — §2023:14.6.11 GR3 "Any storage obtained with an ALLOCATE
    /// statement and not yet released by a FREE statement is released", 4) "All instance objects are destroyed" and
    /// 6) "Any resources occupied by dynamic-capacity tables or dynamic-length elementary items are freed": a static
    /// POINTER, OBJECT REFERENCE or dynamic item is managed memory that stays reachable exactly as long as the
    /// static field refers to it, and everything else the run unit owned is released with this object.
    /// <para>The storage is released even when a close failed: item 2's closes run "even when an error occurs", and
    /// <see cref="IO.FileRegistry.CloseAll"/> rethrows a failure no I-O status describes only after every file is
    /// closed, so the rest of the epilogue must not hang on it either.</para>
    /// <para>First of all the run unit leaves its terminal's screen (docs/rearchitecture/DESIGN-screen-facility.md section 4.2),
    /// which takes the terminal out of screen mode unless another run unit still uses that screen, so a failed close is reported
    /// on the terminal as the run unit found it. The report of an abnormal termination is written before this method runs, and
    /// its writer leaves the screen first for the same reason (<see cref="ProgramTable"/>).</para></summary>
    public void Terminate()
    {
        try
        {
            Screen.Leave();
        }
        finally
        {
            EndFilesAndStorage();
        }
    }

    private void EndFilesAndStorage()
    {
        lock (_openRunUnits) _openRunUnits.Remove(this);
        IoStatusTrace.End(Exceptions);   // the I-O status trace's last event
        try
        {
            // §2023:14.6.12: "If commit and rollback is in effect, a rollback is executed. This rollback differs from user
            // specified rollbacks in that only files and not any of the data items" are restored — the file-only
            // ROLLBACK of an abnormal ending, before the implicit CLOSE, whose own first step commits a NORMAL ending's
            // transactions (§2023:9.1.18.5; DESIGN-runtime-library.md 2.2.1.10).
            if (EndedAbnormally) Files.Transactions.EndTransactions(abnormal: true);
            Files.CloseAll();
        }
        finally
        {
            // The implementor-defined mechanism of §2023:14.9.42.4 GR4 (docs/CONFORMANCE.md item 193): a run unit that lost records at its end terminates in
            // error, unless its terminating statement said how it ends (GR2, GR3, GR5).
            if (Files.LostRecordsAtTheEnd) _exitStatus ??= ErrorTerminationStatus;
            try
            {
                try
                {
                    MessageControl.Dispose();   // the message control system's store handle, endpoint and presence byte (DESIGN-communication-facility.md §6)
                }
                finally
                {
                    foreach (var reset in _staticStorage) reset();
                }
            }
            finally
            {
                // ISO §2023:14.6.11 GR7: each active message is answered EC-MCS-NORMAL-TERMINATION, and §2023:14.6.12 has an abnormal ending perform the same
                // operations after the rollback; the peer then closes its links and listeners and deletes its socket files (design 5.6). Last, and in its
                // own finally, so no failed close above can skip it.
                Messaging.End(EndedAbnormally);
            }
        }
    }

    /// <summary>⛔ Whether this run unit is ending ABNORMALLY (§2023:14.6.12): any exception but STOP RUN's unwind leaving its
    /// outermost boundary — a fatal exception condition, a CALL/CANCEL fatal, or a runtime failure no condition names.
    /// <see cref="Terminate"/> reads it to choose §2023:9.1.18.5's rollback over its commit.</summary>
    internal bool EndedAbnormally { get; private set; }

    /// <summary>The exception FILTER every run-unit boundary runs over the exception leaving it (it never catches: false):
    /// records an abnormal ending before the boundary's <c>finally</c> runs <see cref="Terminate"/>.</summary>
    internal bool NoteEnding(Exception ending)
    {
        if (ending is not StopRun) EndedAbnormally = true;
        return false;
    }

    /// <summary>The termination status of a run unit that ends in error with no status of its own: Annex A's ERROR ⇒ 1, the settled §18.16 implementor choice
    /// (docs/CONFORMANCE.md item 192). An abnormal termination's (§2023:14.6.12), and that of a normal one whose implicit CLOSE could not write.</summary>
    internal const int ErrorTerminationStatus = 1;

    /// <summary>The status a terminating statement or an abnormal ending gave; null while none did.</summary>
    private long? _exitStatus;

    /// <summary>The run unit's own termination status "passed to the operating system" by STOP RUN / a main-program
    /// GOBACK with a status phrase (ISO §2023:14.9.42.4 GR5 / §2023:14.9.18.4 GR10), or 1 once the run unit ended abnormally
    /// (§2023:14.6.12). On .NET the single observable of that hand-over is the process exit code, so the STATUS value and the
    /// ERROR/NORMAL indication collapse into this ONE canonical integer (the documented implementor mapping —
    /// <c>docs/CONFORMANCE.md</c> §4.2.16; Annex A "required documented behavior" items 192/193): the STATUS value when
    /// specified, else ERROR ⇒ 1 / NORMAL ⇒ 0; with no phrase 1 when the end of the run unit lost records, else 0 (item 193). <b>It is the RUN UNIT's state and nothing else's</b>: writing it touches no
    /// process-wide cell, because a run unit embedded in a .NET host (<see cref="Run"/>, <see cref="ProgramTable.RunMain"/>)
    /// must not end or restate the HOST's exit code (DOC-A.1-167 — STOP RUN and a fatal condition "end the RUN UNIT ONLY"). The boundary that IS the process entry — the generated <c>Main</c>'s
    /// <see cref="ProgramTable.RunModule"/> — delivers it to <c>Environment.ExitCode</c> once, when the run unit has ended,
    /// and a host reads it here. The status still crosses assembly boundaries, because STOP RUN terminates the WHOLE run
    /// unit from anywhere (§2023:14.9.42.4 GR6) and every module of the run unit writes this ONE shared field through
    /// <see cref="SetExitStatus"/>: a status set by a separately-compiled CALLed module reaches the entry boundary even
    /// though the run unit's MAIN program carries no status phrase of its own. Default 0 (a status-free run unit never
    /// writes this field, and the generated <c>Main</c> stays scaffolding-free — the zero-scaffolding invariant, DESIGN
    /// §18.16). The future RETURN-CODE special register writes this SAME field (singular-pattern — one exit-code source,
    /// never two).
    /// <para>The host exit code is a 32-bit integer, so the entry boundary CLAMPS the status to that range through the one
    /// saturating narrowing (<see cref="CobolNum.Position32"/>), never wraps it: a bare <c>(int)</c> turned
    /// <c>STOP RUN WITH ERROR STATUS 4294967296</c> into exit 0 — a NORMAL termination for an ERROR phrase.
    /// docs/CONFORMANCE.md item 192 documents the range (and a POSIX host's own low-8-bit
    /// report).</para></summary>
    public long ExitStatus
    {
        get => _exitStatus ?? 0;
        set => _exitStatus = value;
    }

    // ── Process exit ────────────────────────────────────────────────────────────────────────

    /// <summary>The run units that have opened a file and not yet ended. A run unit ends at its own boundary
    /// (<see cref="Run"/>, <see cref="ProgramTable.RunMain"/>, <see cref="EndForHost"/>); the AMBIENT run unit that a host's
    /// activation outside <see cref="Run"/> joins has none, so its end is the process's: <see cref="EndAtProcessExit"/> ends
    /// every run unit still listed. A run unit is listed while its files owe an ending (a file open, a transaction standing,
    /// <see cref="IO.FileRegistry"/>'s <c>Owing</c>) and leaves when a CLOSE, COMMIT, ROLLBACK or an OPEN that opened nothing settles it, so a host's
    /// per-request ambient run units that closed their files are not pinned in memory.</summary>
    private static readonly HashSet<RunUnit> _openRunUnits = [];

    static RunUnit() => AppDomain.CurrentDomain.ProcessExit += (_, _) => EndAtProcessExit();

    private void NoteOwing(bool owes)
    {
        lock (_openRunUnits) _ = owes || Screen.UsesTerminal ? _openRunUnits.Add(this) : _openRunUnits.Remove(this);
    }

    /// <summary>End every run unit the process leaves running, as a NORMAL termination (§2023:14.6.11 GR2): "These implicit
    /// close statements shall be executed for all open files in the run unit"; the first of them commits, §2023:9.1.18.5:
    /// "When a run unit terminates normally, all file changes are permanently committed"). A failure of one run unit's
    /// close is reported on standard error and does not stop the others, because a process exit has no caller to hand it to.</summary>
    internal static void EndAtProcessExit()
    {
        RunUnit[] pending;
        lock (_openRunUnits) pending = [.. _openRunUnits];
        foreach (var ru in pending)
        {
            try { ru.Terminate(); }
            catch (Exception failure)
            {
                RunUnitReport.Write($"WiseOwl COBOL: the run unit's implicit CLOSE at process exit failed: {failure.Message}");
            }
        }
    }

    /// <summary>The emitted-surface shim STOP RUN / GOBACK write (kept name-stable over <see cref="Current"/>,
    /// mirroring the <see cref="ExceptionState"/>/<see cref="ProgramRegistry"/> facades): set the ambient run unit's
    /// termination status (ISO §2023:14.9.42.4 GR5 / §2023:14.9.18.4 GR10). Every module of the run unit shares that one run
    /// unit, so the status crosses assembly boundaries.</summary>
    [GeneratedCodeCallable]
    public static void SetExitStatus(long status) => Current.ExitStatus = status;

    /// <summary>Establish a FRESH ambient run unit for the duration of <paramref name="body"/> — the host's
    /// lifecycle boundary (begin = a new run unit, <see cref="StartAfter"/>; end = the §2023:14.6.11 implicit CloseAll +
    /// ambient restore). Hosts embedding several run units use it; the emitted driver uses <see cref="Begin"/>.</summary>
    public static void Run(Action<RunUnit> body)
    {
        var prior = _current.Value;
        var ru = StartAfter(prior, serve: true);
        _current.Value = ru;
        try { body(ru); }
        catch (Exception ending) when (ru.NoteEnding(ending)) { throw; }   // never taken: the filter records the ending
        finally
        {
            ru.Terminate();
            // A run unit the body's activations ENDED was replaced by a new ambient one (EndForHost), which ends here too.
            if (_current.Value is { } replacement && !ReferenceEquals(replacement, ru)) replacement.Terminate();
            _current.Value = prior;
        }
    }

    /// <summary>End this run unit for the .NET host whose activation it was running when a STOP RUN or a run-unit fatal
    /// reached the outermost boundary (<see cref="ProgramTable.CallProgram"/> with no caller; owner decision R48,
    /// docs/CONFORMANCE.md DOC-A.1-167): the §2023:14.6.11 actions (<see cref="Terminate"/>), then, when this run unit is the
    /// ambient one, a NEW ambient run unit in its place, so the host's next activation begins a run unit that inherits
    /// nothing (a new run unit is a new object) while the host process continues. The termination status
    /// travels in the <see cref="RunUnitEndedException"/> the boundary throws, and the new run unit's own
    /// <see cref="ExitStatus"/> starts at 0; neither touches the host process's exit code.</summary>
    internal void EndForHost()
    {
        Terminate();
        if (ReferenceEquals(_current.Value, this)) _current.Value = StartAfter(this, serve: false);
    }

    /// <summary>Begin a NEW run unit and make it the ambient one — the emitted run-unit driver's first statement
    /// (<c>ProgramRegistry.Reset()</c>). Every member of the new run unit is fresh (program table, EXTERNAL store,
    /// MODULE-NAME stack, files, switches (§2023:12.3.7.4 GR4 — the implementor-defined scope is the run unit), locale
    /// (§2023:14.6.11 GR5), FUNCTION RANDOM sequence
    /// (§2023:15.75.3 AR4), report flow, exception status, factory objects (§2023:9.3.14.2) and the termination status),
    /// because it is a new object — only the <see cref="HostConfiguration"/> carries over. The run unit it
    /// replaces is not touched: its own termination (<see cref="ProgramTable.RunMain"/>'s finally, or
    /// <see cref="Run"/>'s) closed its files, and dropping the last reference to it releases everything it owned
    /// (§2023:14.6.11 items 3, 4 and 6 — ALLOCATEd storage, instance objects, dynamic items — are managed memory).</summary>
    public static RunUnit Begin()
    {
        var ru = StartAfter(_current.Value, serve: true);
        _current.Value = ru;
        return ru;
    }

    /// <summary>A new run unit that follows <paramref name="prior"/> (null = none): fresh state, the prior's
    /// <see cref="HostConfiguration"/>. Its termination status is its own (0): the previous run unit's STOP RUN status is
    /// not inherited, and no process-wide cell is touched.</summary>
    private static RunUnit StartAfter(RunUnit? prior, bool serve)
    {
        var ru = new RunUnit();
        if (prior is not null)
        {
            ru.Clock = prior.Clock;
            ru._debugMode = prior._debugMode;
            ru.MessagingSettings = prior.MessagingSettings;
            ru.Terminal = prior.Terminal;
        }
        // design 5.5: a run unit that serves a name is reachable from its beginning. The ambient replacement of EndForHost serves nothing: no program runs
        // in it until the host's next activation, so a published name would have no server behind it (the first lazy ambient run unit serves nothing either).
        if (serve) ru.Messaging.StartServing();
        return ru;
    }
}
