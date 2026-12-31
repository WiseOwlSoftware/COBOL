// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Runtime.ExceptionServices;
using WiseOwl.Cobol.Runtime.Control.Signals;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.Intrinsics;
using WiseOwl.Cobol.Runtime.Messaging;
using WiseOwl.Cobol.Runtime.Screens;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The single owner of all run-unit-lifetime state (ISO §2023:14.6.1 run unit).
/// One instance per run unit owns the program table, the EC engine, the EXTERNAL store, the MODULE-NAME stack,
/// the file registry, the clock, and the FUNCTION RANDOM sequence, among other state. The
/// ambient current run unit is an <see cref="AsyncLocal{T}"/>, so a host that thread-hops or runs run units
/// concurrently sees each its own. Its parts are reached through it and by no other route: generated code and the runtime
/// both write <c>RunUnit.Current.Exceptions</c>, <c>RunUnit.Current.Programs</c> and so on, and no static type repeats a part's members
/// (DESIGN-runtime-library.md section 2.1). <b>A new run unit is a new <see cref="RunUnit"/> object, on every
/// path</b>: the emitted driver's first statement is <see cref="Begin"/>, and a host's
/// <see cref="Run"/> constructs one too, so no member can be forgotten by a hand-written reset list and survive into
/// the next run unit a host begins in the same process. The §2023:14.6.11 implicit CloseAll and the
/// §2023:14.6.12 abnormal-termination surface are runtime-side: <see cref="ProgramTable.RunMain"/> and <see cref="Terminate"/>.
/// </summary>
[GeneratedCodeCallable]
public sealed class RunUnit
{
    private static readonly AsyncLocal<RunUnit?> _current = new();

    /// <summary>The ambient current run unit: lazily established if none, so a host may call into generated code or the value library with no
    /// preparation.</summary>
    [GeneratedCodeCallable]
    public static RunUnit Current => _current.Value ??= new RunUnit();

    /// <summary>The ambient current run unit, or null when none has been established (diagnostic/host use).</summary>
    internal static RunUnit? TryCurrent => _current.Value;

    /// <summary>The one question a compile-time fold asks of a runtime body: does it complete from its arguments
    /// alone? <paramref name="body"/> runs with no ambient run unit established; if it reads <see cref="Current"/> at all (the clock,
    /// the random sequence, the locale, the last-exception register, the checking flags an argument error consults, the activation's
    /// edition) the lazily created run unit shows it, and a body that throws is not constant either. Either answers false and the
    /// caller keeps the run-time call, so a call that can raise an exception condition, or whose value is run-unit state, keeps exactly
    /// its run-time behaviour: the same body, not a second implementation, decides. The prior ambient run unit is restored.</summary>
    /// <param name="body">The evaluation to try; it may run a second time when the program runs.</param>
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
        External = new ExternalTable(Modules, Exceptions);
        Programs = new ProgramTable(this);
        Transactions = new TransactionControl(Files, Modules, SortFiles, Exceptions);
        // No setting is read here: an unreadable one stops the run, and no activation boundary encloses
        // a constructor, so the stop would escape as a raw CLR exception. CollationRuntime.Initialize runs at the
        // boundaries (ProgramTable.RunOnThisThread, CallFromHost); the other settings are read at their first use.
    }

    /// <summary>The run-unit program registry (name resolution, §2023:14.6.2.3 state model, CANCEL).</summary>
    [GeneratedCodeCallable]
    public ProgramTable Programs { get; }

    /// <summary>The run-unit-wide LAST EXCEPTION STATUS register + propagation slots (§2023:14.6.13.1.1).</summary>
    [GeneratedCodeCallable]
    public ExceptionEngine Exceptions { get; }

    /// <summary>The run-unit EXTERNAL data store (§2023:8.6.7 / §2023:13.18.22).</summary>
    [GeneratedCodeCallable]
    public ExternalTable External { get; }

    /// <summary>The FUNCTION MODULE-NAME call-name stack (§2023:15.65).</summary>
    [GeneratedCodeCallable]
    public ModuleStack Modules { get; } = new();

    /// <summary>The external-switch store (§2023:12.3.7.4 GR4 NOTE 1, switch scope is the run unit).</summary>
    [GeneratedCodeCallable]
    public SwitchStore Switches { get; } = new();

    /// <summary>The environment and command-line devices, whose positions are the run unit's.</summary>
    [GeneratedCodeCallable]
    public HostEnvironment HostEnvironment { get; } = new();

    /// <summary>What this run unit has rendered as slot-image tokens, so a file's pointer and message-tag leaves read back as the
    /// references they were written from (<see cref="PointerImage"/>, <see cref="MessageTagImage"/>).</summary>
    internal SlotImageTable SlotImages { get; } = new();

    /// <summary>The run-unit file-connector registry (§2023:9.1; owns the physical-file sharing table).</summary>
    internal FileRegistry Files { get; } = new() { SendsWhatATransactionAwaits = true };

    /// <summary>The run unit's commit and rollback (§2023:9.1.18): its active APPLY COMMIT clauses and the
    /// COMMIT and ROLLBACK statements over them and <see cref="Files"/>.</summary>
    internal TransactionControl Transactions { get; }

    /// <summary>The run unit's dialogue with the message control system (ISO/IEC 1989:2002 Annex A.2): the portions of messages
    /// it has begun to send or receive, which ISO/IEC 1989:2002 14.5.10 rule 2 eliminates when the run unit ends.</summary>
    internal Communication.MessageControlSession MessageControl { get; } = new();

    /// <summary>The run unit's peer of the 2023 asynchronous messaging facility (ISO §2023:14.9.38 SEND, §2023:14.9.31 RECEIVE): a cheap shell whose socket directory, transport and protocol exist from the run unit's first messaging statement, or from its beginning when
    /// <see cref="MessagingSettings.ServedName"/> is set. <see cref="Terminate"/> ends it. Independent of <see cref="MessageControl"/>,
    /// the communication facility's.</summary>
    internal MessagingPeer Messaging { get; }

    /// <summary>What the host decides about this run unit's 2023 messaging: the MCS directory, the name it serves, its notify socket, the time source of a CONTINUE AFTER
    /// deadline and the server definitions. Host configuration like <see cref="Clock"/> (<see cref="HostConfiguration"/>):
    /// two run units of one process can differ, and the one <see cref="Begin"/> starts inherits it.</summary>
    public MessagingSettings MessagingSettings { get; set; } = new();

    /// <summary>The run unit's sort-merge file stores (ISO §2023:14.9.40 / §2023:14.9.24): the in-memory SD
    /// buffers of the SORT/MERGE statements this run unit executes, which no other run unit can see or mutate.</summary>
    internal SortFileTable SortFiles { get; } = new();

    /// <summary>The run unit's one current FUNCTION RANDOM sequence (ISO §2023:15.75.3 AR4, the implementor seed belongs
    /// to "the first reference to this function in the run unit").</summary>
    public RandomSequence Random { get; } = new();

    /// <summary>The run unit's Report Writer control-flow state: the USE BEFORE REPORTING range
    /// (ISO §2023:14.9.49.4 GR10, <see cref="ReportFlowState"/> records why the range is the run unit's).</summary>
    public ReportFlowState ReportFlow { get; } = new();

    /// <summary>The run unit's clock (ISO §2023:14.9.1.4 GR7; injectable, a test may set a fixed clock). Host
    /// configuration, not run-unit state: a run unit <see cref="Begin"/> starts inherits it from the ambient run unit
    /// it replaces (<see cref="HostConfiguration"/>).</summary>
    public IClock Clock { get; set; } = SystemClock.Instance;

    /// <summary>The run unit's terminal: the device of its screens (ISO §2023:9.2.1).
    /// A run unit that a host embeds has none (a <see cref="NoTerminal"/> of its own) until the host assigns one; a
    /// process entry installs the console's. Host configuration like <see cref="Clock"/> (<see cref="HostConfiguration"/>): a run
    /// unit that another one starts has the same terminal object, and with it the same screen, because the screen and the screen
    /// mode belong to the terminal.</summary>
    public ITerminal Terminal { get; set; } = new NoTerminal();

    /// <summary>The run unit's use of its terminal's screen, which begins at its first screen statement and ends in
    /// <see cref="Terminate"/>.</summary>
    internal RunUnitScreen Screen { get; }

    /// <summary>The run unit uses its terminal's screen: it owes the terminal its leaving, at its own boundary or at the process's
    /// (<see cref="EndAtProcessExit"/>).</summary>
    internal void NoteTerminalUse() => NoteOwing(true);

    /// <summary>The run unit's LOCALE state (ISO §2023:8.2.1 / §2023:14.6.6): the two implementor
    /// defaults (determination L2) and the locale current per category, what a LOCALE-based collating sequence
    /// resolves at each use (<see cref="LocaleCollation"/>).</summary>
    [GeneratedCodeCallable]
    public LocaleState Locale { get; } = new();

    /// <summary>The X3.23-1985 OBJECT-TIME (run-time) debug switch (the '85 debug module, deleted 2002, absent 2023;
    /// Wise Owl COBOL models the facility only at <c>--std 85</c>). §1985:XV.1.3.4: "This switch
    /// cannot be addressed in the program; it is controlled outside the COBOL environment", and "Recompilation of the
    /// source program is not required to provide or take away this facility". The compile-time switch (SOURCE-COMPUTER …
    /// WITH DEBUGGING MODE) gates whether the debug scaffolding is emitted at all; this one gates whether the emitted
    /// triggers fire, and the emitted <c>__RunDebug</c> helper reads it at each trigger. Unless a host sets it, its value
    /// is the environment variable <see cref="DebugSwitchVariable"/>, read at its first use in the run unit: <c>OFF</c>
    /// takes the facility away from a program built WITH DEBUGGING MODE, and <c>ON</c>, empty or unset gives it (the
    /// CCVS posture), so a user of a built program turns it either way with no recompilation. A value
    /// that is neither stops the run (an input the runtime cannot resolve; the same rule as for the clock pin).
    /// Host configuration like <see cref="Clock"/> (<see cref="HostConfiguration"/>).</summary>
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

    /// <summary>The names of the members that are host configuration rather than run-unit state: set by the host
    /// (or a test) that embeds the runtime, not by any COBOL statement, and carried from the ambient run unit into
    /// the one <see cref="Begin"/> starts in its place, a host that injects a fixed clock and then runs a compiled
    /// program's <c>Main</c> (whose first statement begins the run unit) keeps its clock. Every other member is
    /// fresh in a new run unit; <c>RunUnitStateDriftTests</c> holds both halves by reflection.</summary>
    public static IReadOnlyList<string> HostConfiguration { get; } = [nameof(Clock), nameof(DebugMode), nameof(MessagingSettings), nameof(Terminal)];

    /// <summary>The run unit's factory objects, one per class, created at the first reference in this run unit
    /// (ISO §2023:9.3.14.2: "A factory object is created before it is first referenced by a run unit", and "deleted
    /// after it is last referenced by a run unit", both lifetimes are the run unit's). A factory
    /// is therefore never a process-lifetime <c>static readonly</c> singleton on its generated class: its factory data
    /// (and every instance object, ALLOCATEd area and dynamic item reachable from it) would outlive the run unit and be
    /// visible to the next one a host begins in the same process, contrary to §2023:14.6.11 items 3, 4 and 6. Keyed by
    /// the generated factory type; a run unit executes on one logical thread, so the table needs no lock.</summary>
    private readonly Dictionary<Type, CobolObject> _factoryObjects = [];

    /// <summary>The factory object of the class whose generated factory type is <typeparamref name="T"/> in this
    /// run unit, created on first reference (the emitted <c>__Instance</c> property reads it). Creation runs the
    /// generated constructor, the factory's VALUE initialization and its file registrations (§2023:9.1.4), once per
    /// run unit.
    /// <para>The one resource an INVOKE checks (ISO §2023:14.9.23.4 GR7b): "If the method is not found or the resources
    /// necessary to execute the method are not available, the EC-OO-METHOD exception condition is set to exist". The
    /// implementor defines which resources are checked (Annex A.1 item 102; docs/conformance DOC-A.1-102), and this is
    /// it: the class's type initialization, which the first reference to its factory object triggers, completes. A class
    /// whose type initializer throws is a class whose method cannot be executed, so it is EC-OO-METHOD here, never the
    /// raw <see cref="TypeInitializationException"/> the CLR would hand an unchecked program. The CLR
    /// remembers the failure, so every later reference to that class raises it again.</para></summary>
    [GeneratedCodeCallable]
    public T FactoryObject<T>() where T : CobolObject, new()
    {
        if (_factoryObjects.TryGetValue(typeof(T), out var existing)) return (T)existing;
        T created;
        // `new T()` through a type parameter is Activator.CreateInstance<T>(), which wraps whatever the constructor (or the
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
        return created;
    }

    /// <summary>The class could not be initialized (§2023:14.9.23.4 GR7b, the resource this implementation checks; DOC-A.1-102).
    /// EC-OO-METHOD is raised when checking for it is enabled in this run unit's current statement; otherwise the run unit
    /// terminates with no condition raised (<see cref="ExceptionEngine.Violation"/>). Returns the stop to throw.</summary>
    private CobolImplementorFatalException InitializationFailure(Type factory, TypeInitializationException failure) =>
        Exceptions.Violation(CheckedCondition.OoMethod,
            $"INVOKE: the class '{CobolObject.ClassNameOf(factory)}' could not be initialized, so its method cannot be executed "
            + $"({CodeLoadFaults.FaultText(failure.InnerException ?? failure)}; ISO §2023:14.9.23.4 GR7b)");

    /// <summary>Normal and abnormal run-unit termination's runtime epilogue: one method for every boundary
    /// (<see cref="ProgramTable.RunMain"/>'s, <see cref="Run"/>'s and a host activation's, <see cref="EndForHost"/>),
    /// idempotent so a host that nests them runs it harmlessly twice. ISO §2023:14.6.11 GR2: "An implicit CLOSE statement without any phrases is executed for each file
    /// that is in the open mode" (also after an abnormal termination, §2023:14.6.12). The storage of the run unit is released with this object: §2023:14.6.11 GR3 "Any storage
    /// obtained with an ALLOCATE statement and not yet released by a FREE statement is released", 4) "All instance objects are destroyed" and
    /// 6) "Any resources occupied by dynamic-capacity tables or dynamic-length elementary items are freed": a
    /// POINTER, OBJECT REFERENCE or dynamic item is managed memory, and every COBOL item belongs to an object of this run unit
    /// (a program's instance or static storage through <see cref="Programs"/>, a factory, the external store); no generated class has a static field that holds one.
    /// <para>The closes of item 2 run "even when an error occurs", and
    /// <see cref="IO.FileRegistry.CloseAll"/> rethrows a failure no I-O status describes only after every file is
    /// closed, so the rest of the epilogue must not hang on it. No step hangs on another (<see cref="End"/>), and the first failure is thrown when all have run.
    /// A boundary that has an ending in hand does not call this: the first ending is the run unit's, so what the end could not do is reported beside it
    /// (<see cref="EndAfter"/>).</para>
    /// <para>First of all the run unit leaves its terminal's screen,
    /// which takes the terminal out of screen mode unless another run unit still uses that screen, so a failed close is reported
    /// on the terminal as the run unit found it. The report of an abnormal termination is written before this method runs, and
    /// its writer leaves the screen first for the same reason (<see cref="ProgramTable"/>).</para></summary>
    public void Terminate()
    {
        if (End() is { } failure) ExceptionDispatchInfo.Throw(failure);
    }

    /// <summary>End this run unit when its ending is known or no caller is left to hear of a failure: what the end cannot do is reported, never thrown, so the
    /// ending stays what it was.</summary>
    /// <param name="reported">What a report has said of the ending already, which is not said again; null when nothing has.</param>
    internal void EndAfter(string? reported = null)
    {
        if (End() is { } failure) ReportFailedEnd(failure, reported);
    }

    /// <summary>The steps of <see cref="Terminate"/>, each run whatever the one before it did, with this run unit the ambient one. The first failure is returned; a later
    /// one is reported.</summary>
    private Exception? End()
    {
        Exception? first = null;
        var ambient = _current.Value;
        _current.Value = this;
        Step(Screen.Leave);
        lock (_openRunUnits) _openRunUnits.Remove(this);
        if (Modules.HasActivated && !_endTraced)   // a run unit in which nothing ran has nothing to trace, and a run unit ends once
        {
            _endTraced = true;
            IoStatusTrace.End(Exceptions);   // the I-O status trace's last event
        }
        // §2023:14.6.12: "If commit and rollback is in effect, a rollback is executed. This rollback differs from user
        // specified rollbacks in that only files and not any of the data items" are restored, the file-only
        // ROLLBACK of an abnormal ending, before the implicit CLOSE, whose own first step commits a NORMAL ending's
        // transactions (§2023:9.1.18.5).
        if (EndedAbnormally) Step(() => Files.Transactions.EndTransactions(abnormal: true));
        Step(Files.CloseAll);
        // The implementor-defined mechanism of §2023:14.9.42.4 GR4 (docs/conformance item 193): a run unit that lost records at its end terminates in
        // error, unless its terminating statement said how it ends (GR2, GR3, GR5).
        if (Files.LostRecordsAtTheEnd) _exitStatus ??= ErrorTerminationStatus;
        Step(MessageControl.Dispose);   // the message control system's store handle, endpoint and presence byte
        // ISO §2023:14.6.11 GR7: each active message is answered EC-MCS-NORMAL-TERMINATION, and §2023:14.6.12 has an abnormal ending perform the same
        // operations after the rollback; the peer then closes its links and listeners and deletes its socket files.
        Step(() => Messaging.End(EndedAbnormally));
        _current.Value = ambient;
        return first;

        void Step(Action step)
        {
            try { step(); }
            catch (Exception failure)
            {
                if (first is null) first = failure;
                else ReportFailedEnd(failure);
            }
        }
    }

    private bool _endTraced;

    /// <summary>Report what the end of this run unit could not do (<paramref name="failure"/>), which comes after the ending its caller is told or has no caller to go to.
    /// The run unit terminates in error unless its terminating statement said how it ends, as one that lost records does. A failure that says what
    /// <paramref name="reported"/> said is not said again. One no condition and no setting explains is a defect of the runtime, and its report has the whole exception.</summary>
    internal void ReportFailedEnd(Exception failure, string? reported = null)
    {
        IEnumerable<Exception> failures = failure is AggregateException several ? several.Flatten().InnerExceptions : [failure];
        foreach (string text in failures.Select(f => ProgramTable.EndsRunUnitAbnormally(f) ? ProgramTable.EndingText(f) : f.ToString()).Distinct(StringComparer.Ordinal))
            if (text != reported) RunUnitReport.Write("Wise Owl COBOL: the end of the run unit failed: " + text);
        _exitStatus ??= ErrorTerminationStatus;
    }

    /// <summary>Whether this run unit is ending abnormally (§2023:14.6.12): any exception but STOP RUN's unwind leaving its
    /// outermost boundary, a fatal exception condition, a CALL/CANCEL fatal, or a runtime failure no condition names.
    /// <see cref="Terminate"/> reads it to choose §2023:9.1.18.5's rollback over its commit.</summary>
    internal bool EndedAbnormally { get; private set; }

    /// <summary>Whether an event of the I-O status trace could not be written in this run unit (<see cref="IO.IoStatusTrace"/>): the failure ends the run unit,
    /// and what its end does writes no more events.</summary>
    internal bool TraceLost { get; set; }

    /// <summary>The exception filter every run-unit boundary runs over the exception leaving it (it never catches: false):
    /// records an abnormal ending before the boundary's <c>finally</c> runs <see cref="Terminate"/>.</summary>
    internal bool NoteEnding(Exception ending)
    {
        if (ending is not StopRun) EndedAbnormally = true;
        return false;
    }

    /// <summary>The termination status of a run unit that ends in error with no status of its own: Annex A's ERROR ⇒ 1, the implementor choice
    /// (docs/conformance item 192). An abnormal termination's (§2023:14.6.12), and that of a normal one whose implicit CLOSE could not write.</summary>
    internal const int ErrorTerminationStatus = 1;

    /// <summary>The status a terminating statement or an abnormal ending gave; null while none did.</summary>
    private long? _exitStatus;

    /// <summary>The run unit's own termination status "passed to the operating system" by STOP RUN / a main-program
    /// GOBACK with a status phrase (ISO §2023:14.9.42.4 GR5 / §2023:14.9.18.4 GR10), or 1 once the run unit ended abnormally
    /// (§2023:14.6.12). On .NET the single observable of that hand-over is the process exit code, so the STATUS value and the
    /// ERROR/NORMAL indication collapse into this one canonical integer (the documented implementor mapping,
    /// <c>docs/conformance</c> §4.2.16; Annex A "required documented behavior" items 192/193): the STATUS value when
    /// specified, else ERROR ⇒ 1 / NORMAL ⇒ 0; with no phrase 1 when the end of the run unit lost records, else 0 (item 193). <b>It is the run unit's state and nothing else's</b>: writing it touches no
    /// process-wide cell, because a run unit embedded in a .NET host (<see cref="Run"/>, <see cref="ProgramTable.RunMain"/>)
    /// must not end or restate the host's exit code (DOC-A.1-167, STOP RUN and a fatal condition "end the RUN UNIT ONLY"). The boundary that is the process entry (the generated <c>Main</c>'s
    /// <see cref="ProgramTable.RunModule"/>) delivers it to <c>Environment.ExitCode</c> once, when the run unit has ended,
    /// and a host reads it here. The status still crosses assembly boundaries, because STOP RUN terminates the whole run
    /// unit from anywhere (§2023:14.9.42.4 GR6) and every module of the run unit writes this one shared field: a status set by a separately-compiled CALLed module reaches the entry boundary even
    /// though the run unit's main program carries no status phrase of its own. Default 0 (a status-free run unit never
    /// writes this field, and the generated <c>Main</c> stays free of scaffolding).
    /// <para>The host exit code is a 32-bit integer, so the entry boundary clamps the status to that range through the one
    /// saturating narrowing (<see cref="CobolNum.Position32"/>), never wraps it: a bare <c>(int)</c> would turn
    /// <c>STOP RUN WITH ERROR STATUS 4294967296</c> into exit 0, a normal termination for an ERROR phrase.
    /// docs/conformance item 192 documents the range (and a POSIX host's own low-8-bit
    /// report).</para></summary>
    [GeneratedCodeCallable]
    public long ExitStatus
    {
        get => _exitStatus ?? 0;
        set => _exitStatus = value;
    }

    /// <summary>The special register RETURN-CODE (a nonstandard extension, docs/conformance §3.2): <see cref="ExitStatus"/> read and written as a signed
    /// 32-bit integer, the size of the exit code it becomes. The register and the exit status are one value, so STOP RUN and a main program's GOBACK
    /// with no status of their own return what the register holds. A register of zero is a run unit that has given no status: an end that lost records
    /// still ends in error (<see cref="Terminate"/>). A CALL starts the program it activates with zero (<see cref="ProgramTable"/>).</summary>
    [GeneratedCodeCallable]
    public long ReturnCode
    {
        get => CobolNum.Position32(ExitStatus);
        set => _exitStatus = value == 0 ? null : CobolNum.Position32(value);
    }

    /// <summary>Whether the CALL just ended asked for a result, and the program it called has none but its RETURN-CODE, which the register holds
    /// (<see cref="ProgramTable"/>). A site whose item can hold a number makes the MOVE and then calls <see cref="TakeReturnCode"/>.</summary>
    [GeneratedCodeCallable]
    public bool ResultIsReturnCode { get; private set; }

    /// <summary>The register the activator had before the CALL.</summary>
    private long _activatorReturnCode;

    /// <summary>The receiving item of the CALL has taken the RETURN-CODE of the program called, so the register is the activator's again.</summary>
    [GeneratedCodeCallable]
    public void TakeReturnCode() => ReturnCode = _activatorReturnCode;

    /// <summary>An activation has ended; <paramref name="asResult"/> says whether it asked for a result and has the RETURN-CODE of the program called for one, and <paramref name="activator"/> is the
    /// activator's own.</summary>
    internal void OfferReturnCode(bool asResult, long activator) => (ResultIsReturnCode, _activatorReturnCode) = (asResult, activator);

    /// <summary>The special register SORT-RETURN (a nonstandard extension, docs/conformance §3.2): zero after a SORT or MERGE statement that did all its work and
    /// <see cref="CobolSort.Unsuccessful"/> after one that did not (<see cref="CobolSort"/>). An input or output procedure that puts that value there ends the statement at its next
    /// RELEASE or RETURN.</summary>
    [GeneratedCodeCallable]
    public long SortReturn
    {
        get;
        set => field = CobolNum.Position32(value);
    }

    // ── Process exit ────────────────────────────────────────────────────────────────────────

    /// <summary>The run units that have opened a file and not yet ended. A run unit ends at its own boundary
    /// (<see cref="Run"/>, <see cref="ProgramTable.RunMain"/>, <see cref="EndForHost"/>); the ambient run unit that a host's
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

    /// <summary>End every run unit the process leaves running, as a normal termination (§2023:14.6.11 GR2): "These implicit
    /// close statements shall be executed for all open files in the run unit"; the first of them commits, §2023:9.1.18.5:
    /// "When a run unit terminates normally, all file changes are permanently committed". A failure of one run unit's
    /// close is reported on standard error and does not stop the others, because a process exit has no caller to hand it to.</summary>
    internal static void EndAtProcessExit()
    {
        RunUnit[] pending;
        lock (_openRunUnits) pending = [.. _openRunUnits];
        foreach (var ru in pending) ru.EndAfter();
    }

    /// <summary>Establish a fresh ambient run unit for the duration of <paramref name="body"/>: the host's
    /// lifecycle boundary (begin = a new run unit, <see cref="StartAfter"/>; end = the §2023:14.6.11 implicit CloseAll +
    /// ambient restore). Hosts embedding several run units use it; the emitted driver uses <see cref="Begin"/>.</summary>
    /// <param name="body">What runs in the run unit; it receives the new run unit.</param>
    public static void Run(Action<RunUnit> body)
    {
        var prior = _current.Value;
        var ru = StartAfter(prior, serve: true);
        _current.Value = ru;
        bool ended = false;
        try { body(ru); }
        catch (Exception ending) when (Note(ending)) { throw; }   // never taken: the filter records the ending
        finally
        {
            // A run unit the body's activations ended was replaced by a new ambient one (EndForHost), which ends here too.
            var replacement = _current.Value is { } ambient && !ReferenceEquals(ambient, ru) ? ambient : null;
            Exception? failure = null;
            foreach (var one in (RunUnit?[])[ru, replacement])
                if (ended || failure is not null) one?.EndAfter();   // the first ending is the one the caller is told
                else failure = one?.End();
            _current.Value = prior;
            if (failure is not null) ExceptionDispatchInfo.Throw(failure);
        }

        bool Note(Exception ending)
        {
            ended = true;
            return ru.NoteEnding(ending);
        }
    }

    /// <summary>End this run unit for the .NET host whose activation it was running when a STOP RUN or a run-unit fatal
    /// reached the outermost boundary (<see cref="ProgramTable.CallProgram"/> with no caller;
    /// docs/conformance DOC-A.1-167): the §2023:14.6.11 actions (<see cref="EndAfter"/>), then, when this run unit is the
    /// ambient one, a new ambient run unit in its place, so the host's next activation begins a run unit that inherits
    /// nothing (a new run unit is a new object) while the host process continues. The termination status
    /// travels in the <see cref="RunUnitEndedException"/> the boundary throws, and the new run unit's own
    /// <see cref="ExitStatus"/> starts at 0; neither touches the host process's exit code.</summary>
    internal void EndForHost()
    {
        EndAfter();
        if (ReferenceEquals(_current.Value, this)) _current.Value = StartAfter(this, serve: false);
    }

    /// <summary>Begin a new run unit and make it the ambient one: the emitted run-unit driver's first statement. Every member of the new run unit is fresh (program table, EXTERNAL store,
    /// MODULE-NAME stack, files, switches (§2023:12.3.7.4 GR4, the implementor-defined scope is the run unit), locale
    /// (§2023:14.6.11 GR5), FUNCTION RANDOM sequence
    /// (§2023:15.75.3 AR4), report flow, exception status, factory objects (§2023:9.3.14.2) and the termination status),
    /// because it is a new object, only the <see cref="HostConfiguration"/> carries over. The run unit it
    /// replaces is not touched: its own termination (<see cref="ProgramTable.RunMain"/>'s finally, or
    /// <see cref="Run"/>'s) closed its files, and dropping the last reference to it releases everything it owned
    /// (§2023:14.6.11 items 3, 4 and 6, ALLOCATEd storage, instance objects, dynamic items, are managed memory).</summary>
    [GeneratedCodeCallable]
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
        // A run unit that serves a name is reachable from its beginning. The ambient replacement of EndForHost serves nothing: no program runs
        // in it until the host's next activation, so a published name would have no server behind it (the first lazy ambient run unit serves nothing either).
        if (serve) ru.Messaging.StartServing();
        return ru;
    }
}
