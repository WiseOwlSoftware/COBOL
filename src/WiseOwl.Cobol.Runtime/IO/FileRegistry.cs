// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.ExceptionServices;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Store;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// ⛔ THE RUN UNIT'S OPEN-FILE TABLE (DESIGN-runtime-library §2.2; DESIGN-architecture-review §8.3): ONE lookup keyed by COBOL file-name
/// over the polymorphic <see cref="FileConnector"/> — how a connector enters the table (<see cref="Enter"/>) and leaves it, what
/// is known of one by its name (<see cref="ForgetConnectorState"/>), the run unit's implicit CLOSE of every one that is open
/// (<see cref="CloseAll"/>), and the entry of every file statement, which finds the connector and executes the
/// statement on it. It decides no rule of a statement: an OPEN is an <see cref="OpenStatement"/>, a CLOSE a
/// <see cref="CloseStatement"/>, a DELETE FILE a <see cref="DeleteFileStatement"/> and a record statement a
/// <see cref="GovernedStatement"/>, each made by its entry here. Its parts are the registrations (<see cref="Registration"/>),
/// the sharing rules (<see cref="Sharing"/>), COMMIT and ROLLBACK (<see cref="Transactions"/>), the physical files
/// (<see cref="Physical"/>) and the keyed record stores (<see cref="Stores"/>). The static <see cref="CobolFile"/> facade
/// (the emitted surface) is a pure delegator onto this instance and its parts.
/// </summary>
internal sealed class FileRegistry
{
    private readonly Dictionary<string, FileConnector> _files = new(CobolNames.Comparer);
    /// <summary>The file connectors a CLOSE WITH LOCK has locked, from COBOL-2002 (<see cref="CloseWithLock"/>); at COBOL-85 the lock
    /// is the physical file's (<see cref="PhysicalFileTable.State.ClosedWithLock"/>).</summary>
    private readonly HashSet<string> _locked = new(CobolNames.Comparer);
    private int _instSeq;   // the per-object instance-file connector-key sequence (M2-OO-1i; reset for determinism)
    // The GC finalizer thread (~CobolObject) can request a per-object CLOSE at any moment, but the registry is a
    // single-thread structure — so the finalizer only ENQUEUES the key (thread-safe); the actual CloseAndDrop
    // runs on the mutator thread when it next drains (Reset / Open / CloseAll). §2023:9.1.4's NOTE licenses this
    // GC-deferred close.
    private readonly System.Collections.Concurrent.ConcurrentQueue<string> _pendingObjectClose = new();

    /// <summary>The run unit's file registrations (<see cref="FileRegistration"/>).</summary>
    internal FileRegistration Registration { get; }

    /// <summary>The sharing rules of the run unit's file connectors (<see cref="SharingPolicy"/>).</summary>
    internal SharingPolicy Sharing { get; }

    /// <summary>The physical-file sharing/record-lock registry (§2023:9.1.15/§2023:9.1.16).</summary>
    private readonly PhysicalFileTable _physical = new();

    /// <summary>⛔ THE RUN UNIT'S HOST MEDIUM (<see cref="IHostMedium"/>; DESIGN-runtime-library.md 2.2.2.12): every sequential
    /// connector of the run unit and every transaction journal writes through it. The production medium is
    /// <see cref="HostMedium.Production"/>; a witness gives the fault-injecting one.</summary>
    internal IHostMedium Medium { get; init; } = HostMedium.Production;

    /// <summary>⛔ THE RUN UNIT'S COMMIT AND ROLLBACK (<see cref="TransactionCoordinator"/>; DESIGN-architecture-review §8.3):
    /// the transactions, what a CLOSE under commit control kept, and the rollbacks owed. The registry keeps the open-file
    /// table, and the coordinator reads it through the registry's seam (<see cref="Connectors"/>).</summary>
    internal TransactionCoordinator Transactions { get; }

    /// <summary>The run unit's file connectors by name — the open-file table the <see cref="TransactionCoordinator"/> walks.</summary>
    internal IReadOnlyDictionary<string, FileConnector> Connectors => _files;

    /// <summary>The physical-file table (§2023:9.1.15/§2023:9.1.16), for the statements and the <see cref="TransactionCoordinator"/>.</summary>
    internal PhysicalFileTable Physical => _physical;

    /// <summary>The per-physical-file keyed stores, for the keyed connectors' registration and the <see cref="TransactionCoordinator"/>'s order
    /// of the open stores.</summary>
    internal StoreTable Stores => _stores;

    public FileRegistry()
    {
        Registration = new FileRegistration(this);
        Sharing = new SharingPolicy(this);
        Transactions = new TransactionCoordinator(this);
    }

    /// <summary>The per-physical-file KEYED record stores (§2023:14.9.10.4 GR5): one record store
    /// per resolved host path, attached by every relative/indexed connector over it, so mutations are visible
    /// across connectors and the close order cannot pick a surviving private view.</summary>
    private readonly StoreTable _stores = new();

    // ── Run-unit lifecycle ───────────────────────────────────────────────────────────────────────────────────

    /// <summary>Reset the registry (run-unit start): a connector an earlier run unit left open gets that run unit's
    /// implicit CLOSE (<see cref="CloseAll"/>, every organization alike: a keyed connector is never dropped
    /// still open, its records unpersisted and its §2023:9.1.15 file lock held against every later run unit),
    /// then everything is cleared, the instance-key sequence restarts and the sharing registries
    /// empty, whether or not a close failed.</summary>
    public void Reset()
    {
        try { CloseAll(); }
        finally
        {
            _files.Clear();
            Transactions.Clear();   // CloseAll gave back what was kept and ended every transaction it could; the rest are the dead-owner step's
            _locked.Clear();
            _instSeq = 0;
            while (_pendingObjectClose.TryDequeue(out _)) { }   // a new run unit starts with a clean queue
            Sharing.Clear();   // with _locked, the set ForgetConnectorState forgets, for every connector at once
            Registration.Clear();
            _physical.Clear();
            _stores.Clear();   // a new run unit re-reads every physical file
        }
    }

    /// <summary>Request the §2023:9.1.4 deletion-time CLOSE of a per-object connector FROM THE GC FINALIZER THREAD:
    /// only enqueue the key; the mutator thread performs the real close in <see cref="DrainPendingObjectCloses"/>.</summary>
    public void EnqueueInstanceClose(string key) => _pendingObjectClose.Enqueue(key);

    /// <summary>Perform any GC-requested per-object closes on the MUTATOR thread (called at the top of an OPEN, a safe
    /// point where no other registry mutation is in flight; <see cref="CloseAll"/> drains the queue itself, one
    /// close at a time under its §2023:14.6.11 GR2 guard).</summary>
    internal void DrainPendingObjectCloses()
    {
        while (_pendingObjectClose.TryDequeue(out var k)) CloseAndDrop(k);
    }

    /// <summary>Mint a UNIQUE per-object connector key for an instance file (M2-OO-1i, ISO §2023:9.3.1 — "Each object contains its own
    /// instance of data and file connectors"): <paramref name="baseKey"/> suffixed with a monotone <c>#N</c>. Deterministic within
    /// a run unit (the counter resets in <see cref="Reset"/>).</summary>
    public string MintInstanceKey(string baseKey) =>
        baseKey + "#" + System.Threading.Interlocked.Increment(ref _instSeq)
            .ToString(System.Globalization.CultureInfo.InvariantCulture);

    /// <summary>Close and remove a per-object instance-file connector (M2-OO-1i, ISO §2023:9.1.4 — the implicit CLOSE
    /// executed when the owning object is deleted). Reuses <see cref="CloseIfOpen"/> for the spec-required close, then
    /// drops the connector from the registry.</summary>
    public void CloseAndDrop(string key)
    {
        CloseIfOpen(key);               // deregisters from the physical-file table (SharedClose) while _files still holds it
        Transactions.Retire(key, _files.GetValueOrDefault(key));   // what a CLOSE under commit control kept stays the COMMIT's and the ROLLBACK's
        _files.Remove(key);
        ForgetConnectorState(key);
    }

    /// <summary>⛔ WHAT THE REGISTRY KNOWS OF ONE FILE CONNECTOR BY ITS NAME, FORGOTTEN WITH IT: its CLOSE WITH LOCK
    /// (<see cref="_locked"/>), its declared posture and the posture commit control displaced
    /// (<see cref="SharingPolicy.Forget"/>). Every way a connector leaves the registry — dropped with its object
    /// (<see cref="CloseAndDrop"/>) or displaced by a registration (<see cref="CloseDisplaced"/>) — forgets all three here, and
    /// <see cref="Reset"/> clears the same set: a replacement is a NEW file connector in its initial state (§2023:8.6.4: <i>"The
    /// initial state of a file connector is that it is not in an open mode"</i>; a CANCELed program called again is in its initial
    /// state, §2023:14.9.5.4 GR3), so it inherits no lock and no posture its own SELECT did not write (the stale-table shape described below). A displaced connector's CLOSE WITH LOCK is forgotten too: otherwise the
    /// program CANCELed and called again would answer '38' to its first OPEN.</summary>
    private void ForgetConnectorState(string name)
    {
        _locked.Remove(name);
        Sharing.Forget(name);
    }

    // ── A connector in the table ────────────────────────────────────────────────────────────────────────────

    /// <summary>Enter <paramref name="connector"/> in the table as <paramref name="name"/>, one registration's (<see cref="FileRegistration"/>). The
    /// connector it displaces is closed first (<see cref="CloseDisplaced"/>).</summary>
    internal void Enter(string name, FileConnector connector)
    {
        CloseDisplaced(name);
        _files[name] = connector;
    }

    /// <summary>Close a still-open INTERNAL connector a registration is about to replace:
    /// NO normal path replaces an open connector — a unit-scoped (RECURSIVE) unit registers once per run
    /// unit behind its static guard, an INITIAL unit's files are implicitly closed at its termination, and
    /// CANCEL closes before its post-CANCEL re-registration — so an open one here was abandoned by an
    /// abnormally-ended activation. Closing flushes its buffered writes and frees the OS handle instead of
    /// leaking both. It is the CLOSE dispatch's own close (<see cref="CloseIfOpen"/>), so the
    /// displaced connector also leaves the physical-file table and gives back its file and record locks exactly
    /// as a CLOSE would; the status it records dies with the connector, because there is no statement to report to.
    /// <para>The displaced connector's declared posture and its CLOSE WITH LOCK go too (<see cref="ForgetConnectorState"/>): a replacement is a NEW file connector (possibly
    /// on another host path and with other clauses), so leaving the old one arbitrating (§2023:9.1.15) or its LOCK MODE
    /// in force would make the replacement inherit a posture no SELECT wrote — the same "the table outlived the
    /// connector" shape.</para></summary>
    private void CloseDisplaced(string cobolName)
    {
        CloseIfOpen(cobolName);
        Transactions.Retire(cobolName, _files.GetValueOrDefault(cobolName));   // what a CLOSE under commit control kept stays the COMMIT's and the ROLLBACK's
        ForgetConnectorState(cobolName);
    }

    /// <summary>The SELECT-spelled name of a registered connector (ISO §2023:15.28.4 RV1c/r2b); for a key
    /// that names no connector (an SD, or a not-yet-registered name) the key's own tail, so the display never
    /// shows an emit-side band.</summary>
    public string SelectNameOf(string cobolName) =>
        _files.TryGetValue(cobolName, out var c) ? c.SelectName : KeyTail(cobolName);

    /// <summary>The rule a fatal I-O status on <paramref name="name"/> that nothing covers cites (<see cref="FileConnector.UncoveredFatalStatusRule"/>).</summary>
    internal string UncoveredFatalStatusRule(string name) => Require(name).UncoveredFatalStatusRule;

    /// <summary>The part of a registry key after its emit-side bands — the fallback display name only.</summary>
    internal static string KeyTail(string key)
    {
        int sep = key.LastIndexOf(FileRegistryKey.Separator, StringComparison.Ordinal);
        string tail = sep >= 0 ? key[(sep + FileRegistryKey.Separator.Length)..] : key;
        int hash = tail.IndexOf('#');
        return hash > 0 ? tail[..hash] : tail;
    }

    // ── OPEN / CLOSE ─────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>OPEN in <paramref name="mode"/> (ISO §2023:14.9.27), with no sharing or retry phrase on the statement
    /// — <see cref="OpenStatement"/> arbitrates it against the physical-file registry exactly like the phrase-bearing
    /// <see cref="OpenShared"/>, one polymorphic dispatch for all three organizations.</summary>
    public void Open(string name, FileOpenMode mode, string assign, bool assignDynamic, Func<LinagePage>? page)
        => new OpenStatement(this, name, mode, sharingOverride: null, page).Execute(FileRetryKind.None, 0, OpenTapePhrase.None, assign, assignDynamic);

    /// <summary>OPEN … WITH NO REWIND (ISO §2023:14.9.27) — the same arbitrated <see cref="OpenStatement"/> with the
    /// phrase's flag set, so the '07' overlay is the ONE effect site whichever entry point the emitter picks.
    /// The OPEN twin of <see cref="CloseNoRewind"/>: the same phrase, the same medium model, the same '07'
    /// (§2023:9.1.13.2 GR6). The phrase is bound, never parsed and dropped: an OPEN … WITH NO REWIND
    /// reports '07' as its CLOSE spelling does.</summary>
    public void OpenTape(string name, FileOpenMode mode, OpenTapePhrase tape, string assign, bool assignDynamic,
        Func<LinagePage>? page)
        => new OpenStatement(this, name, mode, sharingOverride: null, page).Execute(FileRetryKind.None, 0, tape, assign, assignDynamic);

    /// <summary>OPEN with an explicit SHARING override and/or a RETRY phrase (§2023:14.9.27) — the emitter's entry
    /// point when the OPEN statement itself carries a sharing/retry phrase.</summary>
    public void OpenShared(string name, FileOpenMode mode, bool hasSharingOverride, FileSharing sharingOverride,
        FileRetryKind retryKind, long retryAmount, OpenTapePhrase tape, string assign, bool assignDynamic,
        Func<LinagePage>? page)
        => new OpenStatement(this, name, mode, hasSharingOverride ? sharingOverride : null, page)
            .Execute(retryKind, retryAmount, tape, assign, assignDynamic);

    /// <summary>A keyed verb reached a connector of the wrong organization — the binder screens
    /// organizations at bind time (§2023:14.9.10.3 SR2, §2023:13.4.6.3 SR3 …), so this is a compiler defect and LOUD.
    /// The old '30'-without-SetStatus fall-throughs left the FILE STATUS item reading its STALE value while
    /// the statement's own branch local held '30' — one statement, two channels, opposite answers.</summary>
    internal static InvalidOperationException MisroutedVerb(string verb, string name, FileConnector c) =>
        new($"{verb} reached a {c.GetType().Name} for '{name}' — the binder screens this (kb/Work PB140)");

    /// <summary>The registered connector for <paramref name="name"/> — an unknown name is a COMPILER defect
    /// (every SELECTed non-SD file registers at unit start, and the SD screens reject the rest at bind time),
    /// so it is LOUD, never a silently-invented status. The old fail-open miss arms reported the SUCCESSFUL
    /// '00' to the FILE STATUS item for a statement whose own local held '30' — one statement, two channels,
    /// opposite answers.</summary>
    internal FileConnector Require(string name) =>
        _files.TryGetValue(name, out var c) ? c
        : throw new InvalidOperationException(
            $"file connector '{name}' was never registered — a compiler defect, not a program error (kb/Work PB140)");

    /// <summary>CLOSE (ISO §2023:14.9.6) — Table 14's <c>CLOSE</c> row, symbol c. For a sharing-active connector this
    /// also deregisters it from the physical-file registry and releases its record locks (§2023:14.9.6.4 GR9 /
    /// §2023:9.1.16) - those of a file in an APPLY COMMIT clause excepted, which only a COMMIT or ROLLBACK releases.</summary>
    public void Close(string name) => new CloseStatement(this, name).Execute(CloseFormat.Normal);

    /// <summary>CLOSE … WITH LOCK (<see cref="CloseStatement.ExecuteWithLock"/>).</summary>
    public void CloseWithLock(string name) => new CloseStatement(this, name).ExecuteWithLock();

    /// <summary>The run-unit IMPLICIT close surface (§2023:14.6.11 GR2)'s "each file that is in the open mode" through
    /// <see cref="CloseAll"/>, and a displaced registration's), where no program's FILE STATUS item outlives the close: an
    /// open connector gets the plain CLOSE; a closed one is skipped — no '42' stamp, no shared-close
    /// bookkeeping — and so is a name the registry does not hold (<see cref="IsOpen"/>). A CLOSE that fails is reported
    /// (<see cref="LostRecords"/>) and noted (<see cref="LostRecordsAtTheEnd"/>), because nothing else says so. A CANCEL's and an INITIAL
    /// program's implicit CLOSE do not come here: a program's FILE STATUS item can outlive it, so the program emits the
    /// explicit CLOSE's own sequence behind <see cref="IsOpen"/>.</summary>
    public void CloseIfOpen(string name)
    {
        if (!IsOpen(name)) return;
        var connector = _files[name];
        Close(name);
        if (connector.Status[0] == '0') return;
        LostRecords.ReportClose(connector.SelectName ?? KeyTail(name), connector.HostPath, connector.Status);
        LostRecordsAtTheEnd = true;
    }

    /// <summary>The CLOSE of a USING or GIVING file that a terminated SORT left open (§2023:14.9.40.4 GR9 a, c; <see cref="CobolSort.TransferOpened"/>):
    /// <see cref="CloseIfOpen"/>, and the connector keeps the I-O status that terminated the statement, which a condition unwinding from the as-if statement has
    /// yet to store in the program's FILE STATUS data item.</summary>
    internal void CloseLeftOpen(string name)
    {
        if (!IsOpen(name)) return;
        var connector = _files[name];
        var (status, condition) = (connector.Status, connector.IoConditionName);
        CloseIfOpen(name);
        connector.KeepStatus(status, condition);
    }

    /// <summary>Whether <paramref name="name"/> is a registered connector in an open mode (§2023:9.1.4) — false, not a
    /// throw, for a name the registry does not hold: registration happens at activation, so an activation that raised
    /// before registering leaves a canceled unit's names unregistered, and "never registered" is a fortiori "not open"
    /// (Require here would turn CANCEL GR7's no-op into an InvalidOperationException). The guard of
    /// <see cref="CloseIfOpen"/> and of a program's emitted implicit CLOSE (<c>CobolFile.IsOpen</c>).</summary>
    public bool IsOpen(string name) => _files.TryGetValue(name, out var c) && c.Modes.IsOpen;

    /// <summary>CLOSE … REEL/UNIT — Table 14's <c>CLOSE UNIT</c> row (§2023:14.9.6.3 SR2 makes REEL and UNIT
    /// equivalent). On the Non-unit medium WiseOwl COBOL supports that cell is symbol e alone: the file REMAINS
    /// OPEN with status '07' and nothing else happens. <see cref="CloseStatement"/> executes the cell.</summary>
    public void CloseReelUnit(string name) => new CloseStatement(this, name).Execute(CloseFormat.Unit);

    /// <summary>CLOSE … REEL/UNIT FOR REMOVAL — Table 14's <c>CLOSE UNIT FOR REMOVAL</c> row, a DIFFERENT row
    /// from <see cref="CloseReelUnit"/> even though its Non-unit cell is the same symbol e (the (b)/(c) cells
    /// add symbol d, unit removal). Folding the two forms into one entry would leave the FOR REMOVAL phrase
    /// with no consumer at all.</summary>
    public void CloseReelUnitForRemoval(string name) => new CloseStatement(this, name).Execute(CloseFormat.UnitForRemoval);

    /// <summary>CLOSE … WITH NO REWIND — Table 14's <c>CLOSE WITH NO REWIND</c> row, whose Non-unit cell is
    /// c,g: the file IS closed exactly as if no phrase were present (symbol g) and a SUCCESSFUL close then
    /// reports '07'. <see cref="CloseStatement"/> executes the cell (the phrase has its own bound
    /// kind, never a plain CLOSE that would report '00').</summary>
    public void CloseNoRewind(string name) => new CloseStatement(this, name).Execute(CloseFormat.NoRewind);

    /// <summary>Whether an implicit CLOSE (<see cref="CloseIfOpen"/>) or the implicit commit of <see cref="CloseAll"/> failed: the run unit's end is then an error
    /// termination (<c>RunUnit.Terminate</c>).</summary>
    internal bool LostRecordsAtTheEnd { get; private set; }

    /// <summary>⛔ RUN-UNIT TERMINATION'S IMPLICIT CLOSE, ISO §2023:14.6.11 GR2: <i>"An implicit CLOSE statement without any
    /// phrases is executed for each file that is in the open mode. These implicit close statements shall be executed
    /// for all open files in the run unit, even when an error occurs during the execution of one or more of the CLOSE
    /// statements."</i> (§2023:14.6.12 runs it after an abnormal termination too.) Print streams flush and keyed stores
    /// persist (NIST RL208A).
    /// <para>Each file is closed by <see cref="CloseIfOpen"/>, the CLOSE dispatch's own entry, so the implicit CLOSE
    /// IS the plain CLOSE: Table 14's row, the physical-file deregistration and the §2023:9.1.15 / §2023:9.1.16 lock release
    /// cannot drift from the explicit statement's, and a file that is not open is not touched (this
    /// loop does not call each connector's own <c>Close</c>, which would stamp '42' on every closed sequential file). No
    /// exception procedure runs: the emitted CLOSE statement selects USE declaratives, this does not.</para>
    /// <para>"Even when an error occurs": a close whose failure is an I-O status ('30') is an ordinary completed
    /// CLOSE, and no program is left to look at the status, so <see cref="CloseIfOpen"/> reports it. A failure no status describes is a runtime defect, and it must neither stop the closes after it nor
    /// vanish: every file is closed first, then the failure is rethrown (several as one
    /// <see cref="AggregateException"/>). Idempotent: a second call finds nothing open.</para></summary>
    public void CloseAll()
    {
        // §2023:9.1.18.5's first sentence: a run unit that reaches its implicit CLOSE without an abnormal ending commits (the
        // abnormal ending ran its file-only ROLLBACK first, RunUnit.Terminate, so nothing is left to commit then — and a
        // transaction whose ROLLBACK the medium refused there is owed a rollback, which this COMMIT refuses and retries:
        // KeyedStore.Commit). A failure no status describes (a refused release of what a CLOSE under
        // commit control kept, ReleaseCommitLocks) is collected like every close's below: it must not skip a single implicit
        // CLOSE.
        List<Exception>? failures = null;
        try
        {
            if (Transactions.EndTransactions(abnormal: false) is { } refused)
            {
                LostRecords.ReportCommit(refused);
                LostRecordsAtTheEnd = true;
            }
        }
        catch (Exception failure) { (failures ??= []).Add(failure); }
        // §2023:9.1.4's deletion-time closes the GC requested and the mutator has not yet performed: each object's file is
        // closed and dropped as at its deletion. One that fails stays registered, out of its open mode.
        while (_pendingObjectClose.TryDequeue(out var key))
        {
            try { CloseAndDrop(key); }
            catch (Exception failure) { (failures ??= []).Add(failure); }
        }
        foreach (string name in _files.Keys.ToArray())   // a snapshot: a held-line drain runs report-writer code mid-walk
        {
            try { CloseIfOpen(name); }
            catch (Exception failure) { (failures ??= []).Add(failure); }
        }
        // §2023:9.1.18.5, after the commit or the rollback: "In both cases all file and record locks are then released" — the
        // file locks a CLOSE under commit control kept, the implicit CLOSEs' just above included. A
        // transaction whose rollback the medium refused is left as a death leaves it, for the dead-owner step.
        Transactions.ReleaseAllKept(ref failures, atRunUnitEnd: true);
        if (failures is [var only]) ExceptionDispatchInfo.Throw(only);
        if (failures is not null)
            throw new AggregateException("the run unit's implicit CLOSE failed for more than one file "
                + $"({Exceptions.ExceptionState.EditionRule("§1985:VI.6.24.4 GR2", "ISO §2023:14.6.11 GR2")})", failures);
    }

    /// <summary>⛔ SEND THE WHOLE RECORDS THAT WAIT IN THE INPUT-OUTPUT AREAS OF THE RUN UNIT'S SEQUENTIAL WRITERS to the operating
    /// environment (<see cref="RecordWriter"/>; docs/conformance/7/DOC-A.1-164.md): at the points where the run unit waits for something
    /// outside itself — an ACCEPT from the console, a CONTINUE AFTER, a RECEIVE with nothing to receive — and before another file
    /// connector opens a file. A write the host refuses here is no failure of the statement in execution: the records stay in the
    /// areas, and the WRITE or the CLOSE that next sends them reports it.</summary>
    internal void ReleaseWaitingRecords()
    {
        foreach (var connector in _files.Values)
            if (connector is SequentialConnector sequential) sequential.SendWaitingRecords();
    }

    // ── Sequential-surface verbs (keyed connectors are reached via the keyed entries below) ─────────────────

    /// <summary>Plain <c>WRITE record</c> (ISO §2023:14.9.51); <paramref name="length"/> is the varying-record length
    /// (§2023:13.18.43.4 GR13a), -1 = the record's own size.</summary>
    public void Write(string name, string image, int length, Func<LinagePage>? page) =>
        ConnectorOf<SequentialConnector>(name, "WRITE").Write(image, length, page);

    /// <summary><c>WRITE record {BEFORE|AFTER} ADVANCING {n LINES | PAGE}</c>; <paramref name="lines"/> = -1 is PAGE.</summary>
    public void WriteAdvancing(string name, string image, int lines, bool before, Func<LinagePage>? page) =>
        ConnectorOf<SequentialConnector>(name, "WRITE ADVANCING").WriteAdvancing(image, lines, before, page);

    /// <summary>Take the print device of the connector of <paramref name="name"/> for <paramref name="holder"/>
    /// (<see cref="FileConnector.ClaimPrintDevice"/>).</summary>
    internal void ClaimPrintDevice(string name, IPrintLineHolder holder) =>
        ConnectorOf<SequentialConnector>(name, "REPORT").ClaimPrintDevice(holder);

    /// <summary>Whether the line the print device of <paramref name="name"/> stands on is <paramref name="holder"/>'s.</summary>
    internal bool OpenLineIsOf(string name, IPrintLineHolder holder) =>
        ReferenceEquals(ConnectorOf<SequentialConnector>(name, "REPORT").OpenLineHolder, holder);

    /// <summary>The line just written to the connector of <paramref name="name"/> is <paramref name="holder"/>'s.</summary>
    internal void SetOpenLineHolder(string name, IPrintLineHolder holder) =>
        ConnectorOf<SequentialConnector>(name, "REPORT").OpenLineHolder = holder;

    /// <summary>Write a print line of a report and the blank lines above it to the connector of <paramref name="name"/>
    /// (<see cref="SequentialConnector.WriteReportLine"/>).</summary>
    internal void WriteReportLine(string name, string line, int blankLines, string blankLine) =>
        ConnectorOf<SequentialConnector>(name, "REPORT").WriteReportLine(line, blankLines, blankLine);

    /// <summary>The paged store the keyed connector of <paramref name="name"/> is attached to, or null
    /// (<see cref="KeyedConnector.PagedStore"/>; the seam of DESIGN-runtime-library.md 2.2.1.11's witnesses).</summary>
    internal PagedFile? PagedStoreOf(string name) =>
        _files.TryGetValue(name, out var c) && c is KeyedConnector k ? k.PagedStore : null;

    /// <summary>The keyed connector <paramref name="name"/>'s count of retakes that lost the store's adoption holding record locks
    /// (<see cref="KeyedConnector.RetakesThatLostTheAdoptionHoldingLocks"/>; the witness seam).</summary>
    internal int RetakesThatLostTheAdoptionOf(string name) =>
        _files.TryGetValue(name, out var c) && c is KeyedConnector k ? k.RetakesThatLostTheAdoptionHoldingLocks : 0;

    /// <summary>The connector of the one organization <paramref name="verb"/> belongs to: an unregistered name and a connector of
    /// another organization are both compiler defects (the binder screens the organizations and routes keyed files to the keyed
    /// entries), so both are LOUD — a <c>TryGetValue</c> guard would write nothing and report nothing.</summary>
    private T ConnectorOf<T>(string name, string verb) where T : FileConnector =>
        Require(name) as T ?? throw MisroutedVerb(verb, name, Require(name));

    /// <summary>The file's LINAGE-COUNTER register (ISO §2023:8.4.3.14 / §2023:13.18.34.4 GR7).</summary>
    public long LinageCounter(string name) =>
        _files.TryGetValue(name, out var c) && c is SequentialConnector f ? f.Linage.LinageCounter : 0;

    /// <summary>The end-of-page condition of the file's most recent WRITE (ISO §2023:14.9.51.4 GR26a/b).</summary>
    public bool EndOfPage(string name) =>
        _files.TryGetValue(name, out var c) && c is SequentialConnector f && f.Linage.EndOfPage;

    // ── Organization-neutral accessors (ONE polymorphic read — the registry win) ────────────────────────────

    /// <summary>The file's current FILE STATUS two-character code (ISO §2023:9.1.13). An unknown name is LOUD — a
    /// fail-open '00' would tell the program a statement SUCCEEDED whose own branch local held '30'
    /// (the reachable case is an unregistered SD file, rejected at bind time). It is the status the PROGRAM is
    /// told, <see cref="FileConnector.ProgramStatus"/> (at COBOL-85, the 1985 value of the condition).</summary>
    public string Status(string name) => Require(name).ProgramStatus;

    /// <summary>How often the file's I-O status has been set (<see cref="FileConnector.StatusUpdates"/>).</summary>
    internal int StatusUpdates(string name) => Require(name).StatusUpdates;

    /// <summary>The I-O status of a statement an exception condition left (<see cref="FileConnector.EndAtCondition"/>).</summary>
    internal bool EndAtCondition(string name, int before, bool positions) => Require(name).EndAtCondition(before, positions);

    /// <summary>A USE procedure that applies to <paramref name="name"/>'s I-O status is selected and invoked inside the returned
    /// scope: the I-O status trace's pairing of the declarative's <c>enter</c> with the file (<see cref="CobolFile.UseSelected"/>).</summary>
    internal UseSelection TraceUseSelected(string name) => IoStatusTrace.Select(Require(name));

    /// <summary>⛔ THE ONE PLACE THE EC-I-O CONDITION OF THE LAST I-O OPERATION IS DECIDED (ISO §2023:9.1.13.1)
    /// — the level-3 exception-name set to exist by the operation just executed on
    /// <paramref name="name"/>, or null when it set none. Two sources, ONE answer:
    /// <list type="number">
    /// <item>a name the operation's own rule NAMED (<see cref="FileConnector.IoConditionName"/>) — today
    ///   §2023:13.18.34.4 GR6b 2's EC-I-O-LINAGE and §2023:14.9.51.4 GR27a's EC-I-O-EOP / EC-I-O-EOP-OVERFLOW, the
    ///   EC-I-O conditions with no I-O status of their own;</item>
    /// <item>otherwise §2023:9.1.13.1's status→EC correspondence over the connector's I-O status.</item>
    /// </list>
    /// A generated hook asks HERE and never calls <c>ExceptionCatalog.IoEcOfStatus</c> itself: the correspondence
    /// is a DEFAULT, and a second caller applying only the default is how the named condition would be lost on
    /// one of the two paths.</summary>
    public string? IoConditionName(string name)
    {
        var c = Require(name);
        return c.IoConditionName ?? Exceptions.ExceptionCatalog.IoEcOfStatus(c.ProgramStatus);
    }

    /// <summary>FUNCTION EXCEPTION-FILE(file-connector-name) (ISO §2023:15.28.4 RV2): two alphanumeric spaces when the
    /// named connector was never opened, attempted to be opened, or otherwise attempted to be accessed (r2a — or is
    /// unknown); else its two-character I-O status followed by the file-name "exactly as specified in the SELECT
    /// clause" (r2b — the connector's <see cref="FileConnector.SelectName"/>, carried from the compiler at
    /// registration, not recovered from the registry KEY by a "::" strip, which
    /// would upper-case an EXTERNAL name and leave an OBJECT file's per-instance "#N" suffix in place).</summary>
    public string ExceptionFile(string name)
    {
        if (!_files.TryGetValue(name, out var c) || !c.EverAccessed) return "  ";
        return c.ProgramStatus + c.SelectName;
    }

    /// <summary>The length of the most recently read record (ISO §2023:13.18.43.4 GR15).</summary>
    public int LastReadLength(string name) => _files.TryGetValue(name, out var c) ? c.Area.LastReadLength : 0;

    /// <summary>The number of bytes in the record that the most recent successful READ read, before any truncation
    /// (<see cref="RecordArea.RecordReadLength"/>); 0 for an unknown name.</summary>
    internal int RecordReadLength(string name) => _files.TryGetValue(name, out var c) ? c.Area.RecordReadLength : 0;

    /// <summary>The record the most recent successful READ made available, at its own length
    /// (<see cref="RecordArea.CurrentRecord"/>); "" for an unknown name.</summary>
    public string CurrentRecord(string name) => _files.TryGetValue(name, out var c) ? c.Area.CurrentRecord : "";

    /// <summary>The EXTENT TABLE the current record was sent with (<see cref="RecordArea.CurrentRecordExtents"/>;
    /// determination D-FRA (v)); null for an unknown name or a record that carries none.</summary>
    public RecordExtents? CurrentRecordExtents(string name) =>
        _files.TryGetValue(name, out var c) ? c.Area.CurrentRecordExtents : null;

    /// <summary>The open-mode view for USE-declarative mode scoping (ISO §2023:14.9.49.4 GR6b–e); −1 unknown/closed.</summary>
    public int OpenModeOf(string name) => _files.TryGetValue(name, out var c) ? c.Modes.OpenModeView : -1;

    /// <summary>The mode a USE open-mode switch selects on (<see cref="OpenModeMachine.UseModeView"/>), −1 unknown.</summary>
    public int UseModeOf(string name, int declaredModes) => _files.TryGetValue(name, out var c) ? c.Modes.UseModeView(declaredModes) : -1;

    /// <summary>An OPEN statement begins on <paramref name="name"/> in <paramref name="mode"/>: the file is "in the process of being
    /// opened" in it (§1985:VII.4.6.4 GR5 b)–e); §2023:14.9.49.4 GR6 b)–e)) for the statement's whole execution, whatever its
    /// outcome — an OPEN refused for '41' (§2023:14.9.27.4 GR2) or '38' (CLOSE WITH LOCK) included. Ended by <see cref="EndModeScope"/>.</summary>
    public void BeginOpen(string name, FileOpenMode mode) => Require(name).Modes.BeginOpen(mode);

    /// <summary>A CLOSE statement begins on <paramref name="name"/>: the mode the file is open in stays the file's mode for the
    /// statement's whole execution, its own USE procedure included, whatever its outcome — a CLOSE that answers '30' included
    /// (§2023:14.9.49.4 GR6 b)–e)). Ended by <see cref="EndModeScope"/>.</summary>
    public void BeginClose(string name) => Require(name).Modes.BeginClose();

    /// <summary>The OPEN or CLOSE statement on <paramref name="name"/> ends, its USE procedure run: the file has no statement mode.</summary>
    public void EndModeScope(string name)
    {
        if (_files.TryGetValue(name, out var c)) c.Modes.EndModeScope();
    }

    /// <summary>The open mode of a connector that IS OPEN (ISO §2023:9.1.4), null when it is not open, when an
    /// OPEN is merely being attempted in a mode (<see cref="BeginOpen"/>), or when no connector of that name is registered
    /// (<see cref="OpenModeMachine.OpenModeIfOpen"/>). The §2023:14.9.21.4 GR3 report-file-mode test reads this.</summary>
    public FileOpenMode? OpenModeIfOpen(string name) =>
        _files.TryGetValue(name, out var c) ? c.Modes.OpenModeIfOpen : null;

    // ── Keyed verbs (ISO §2023:14.9.51 / §2023:14.9.35 / §2023:14.9.30 / §2023:14.9.41 / §2023:14.9.10) ───────────────────────────────

    /// <summary>Stage the RELATIVE KEY item's value for the next keyed verb.</summary>
    public void SetRelativeKey(string name, long rrn) =>
        // A RELATIVE KEY is staged only for a relative connector the binder resolved; a miss is a compiler defect
        // and a dropped key would make the next keyed verb act on the PREVIOUS record number.
        ConnectorOf<RelativeConnector>(name, "RELATIVE KEY staging").SetPendingKey(rrn);

    /// <summary>The RRN last made available/released — the §2023:14.9.30.4 GR25 / §2023:14.9.51.4 GR29a MOVE-back source.</summary>
    public long RelativeSlot(string name) =>
        _files.TryGetValue(name, out var c) && c is RelativeConnector r ? r.LastSlot : 0;

    /// <summary>A READ whose record the record description entry shows to be too long is unsuccessful with '34'
    /// (<see cref="GovernedStatement.ReadExceedsRecordMaximum"/>). Returns the status.</summary>
    public string ReadExceedsRecordMaximum(string name) => GovernedStatement.ReadExceedsRecordMaximum(this, name);

    /// <summary>START on a relative file (§2023:14.9.41.4 GR8–GR12) — a numeric RRN comparison.</summary>
    public string StartRelative(string name, string op, long rrn)
    {
        var c = ConnectorOf<RelativeConnector>(name, "START (relative)");
        using var statement = c.BeginStatement();   // START selects from the file as it is now
        return c.Start(op, rrn);
    }

    /// <summary>START on an indexed file (§2023:14.9.41.4 GR13–GR17) — a leftmost-length partial-key comparison whose
    /// search key is sliced out of <paramref name="keyedRecordImage"/>, the RECORD AREA (GR17 a),
    /// exactly as the random READ's and DELETE's key values are.</summary>
    public string StartIndexed(string name, int keyIndex, string op, string keyedRecordImage, StartKeyLength length,
        RecordExtents? areaExtents = null)
    {
        var c = ConnectorOf<IndexedConnector>(name, "START (indexed)");
        using var statement = c.BeginStatement();   // START selects from the file as it is now
        return c.Start(keyIndex, op, keyedRecordImage, length, areaExtents);
    }

    /// <summary>START FIRST/LAST (COBOL-2002+), on EVERY organization — the standard writes the rule three
    /// times, once per organization heading: §2023:14.9.41.4 GR11/GR12 (RELATIVE FILES), GR18/GR19 (INDEXED FILES)
    /// and GR20/GR21 (SEQUENTIAL FILES). The sequential arm is not an extension: §2023:14.9.41.3 SR2 makes FIRST or
    /// LAST the REQUIRED phrase on a sequential-organization file, so this is the only shape a conforming START
    /// on one can have, and leaving the arm out made the statement the standard requires the one this switch
    /// threw on.</summary>
    public string StartFirstLast(string name, bool last)
    {
        var c = Require(name);
        using var statement = c.BeginStatement();   // START selects from the file as it is now
        return c.StartFirstLast(last);
    }

    /// <summary>DELETE FILE (§2023:14.9.10 Format 2, COBOL-2023): an OPEN connector → '41' (GR13); the physical file
    /// currently open by ANOTHER file connector → the file sharing conflict, '62' (GR15 / §2023:9.1.13.9 GR2),
    /// re-attempted under a RETRY phrase (GR15 → §2023:14.7.9: another connector of this run unit cannot close
    /// mid-loop, so every retry form exhausts to '62' against it — §2023:9.1.13.9 defines no deadlock value for a
    /// file-sharing conflict, see <see cref="RetryDiscipline"/> — while another run unit's handle can be released,
    /// and RETRY FOREVER waits for it); an ABSENT physical file is
    /// a SUCCESSFUL completion, status '05' (GR14); insufficient authority → '37' (GR16) — ONE polymorphic body
    /// over <see cref="FileConnector"/> for all three organizations.</summary>
    public string DeleteFile(string name, bool overridden = false) =>
        DeleteFile(name, FileRetryKind.None, 0, overridden);

    /// <summary>DELETE FILE with a RETRY phrase (§2023:14.9.10.4 GR15 / §2023:14.7.9) and the GR18 OVERRIDE flag.</summary>
    public string DeleteFile(string name, FileRetryKind retryKind, long retryAmount, bool overridden = false) =>
        new DeleteFileStatement(this, name, retryKind, retryAmount).Execute(overridden);

    /// <summary>The OPENs of the run unit that were successful, in order (<see cref="FileConnector.OpenNumber"/>).</summary>
    private long _opens;

    /// <summary>The place in that order of an OPEN that has just been successful.</summary>
    internal long NextOpenNumber() => ++_opens;

    /// <summary>Whether a CLOSE WITH LOCK has locked the connector (<see cref="CloseWithLock"/>). COBOL 2023 has commit control and no WITH LOCK
    /// phrase, so under commit control only an element of the run unit compiled for an earlier edition closes a file so: one that
    /// describes the same external file.</summary>
    internal bool IsClosedWithLock(string name) => _locked.Contains(name);

    /// <summary>Set the CLOSE WITH LOCK state of <paramref name="name"/>: a CLOSE WITH LOCK sets it (<see cref="CloseStatement.ExecuteWithLock"/>), and the
    /// ROLLBACK that undoes the CLOSE puts it back to what it was at the last COMMIT (§2023:14.9.36.4 GR3).</summary>
    internal void SetClosedWithLock(string name, bool closedWithLock)
    {
        if (closedWithLock) _locked.Add(name);
        else _locked.Remove(name);
    }

    /// <summary>The id of the run unit's open transaction on <paramref name="name"/>'s physical file, 0 while none (the
    /// witnesses' seam, 2.2.1.12's transaction cases).</summary>
    internal ulong TransactionOf(string name) => Require(name) is KeyedConnector k ? k.OpenTransaction : 0;

    /// <summary>The seam of the record-lock witnesses: how many record locks this run unit's table holds for
    /// connector <paramref name="name"/> on the physical file it is associated with, published to the host or not.</summary>
    internal int RecordLocksHeldBy(string name) =>
        Require(name).Physical is { } st ? st.Locks.HeldCount(name) : 0;

    /// <summary>The witnesses' seam of a death that lands while ANOTHER run unit's statement runs (2.2.1.17's round-4
    /// table): this run unit's liveness byte on <paramref name="name"/>'s physical file is released as the operating
    /// environment releases a dead process's, and nothing else of the run unit is touched.</summary>
    internal void ReleaseLivenessForWitness(string name)
    {
        if (Require(name) is KeyedConnector k) k.ReleaseLivenessForWitness();
    }

    /// <summary>Name the operand entry the next READ, WRITE or REWRITE of the file translates its record by: a file with a FORMAT clause and no record description
    /// entry formats each record by the data description entry of the READ's INTO operand or the WRITE's or REWRITE's FROM operand (ISO/IEC 1989:2002 §2002:13.16.22.3
    /// GR2 c1, c2), which the program's statement tells the connector just before it executes; and a file with a CODE-SET clause alone converts the record of a WRITE or
    /// REWRITE by the FROM operand's (§2023:13.18.13.4 GR4). <paramref name="entry"/> is the key of the entry's plan
    /// (<see cref="RecordFormat.ByStatementOperand"/>); the statement clears it when it ends (<see cref="GovernedScope"/>).</summary>
    public void NameOperandEntry(string name, string entry)
    {
        if (_files.TryGetValue(name, out var c)) c.NamedOperandEntry = entry;
    }

    /// <summary>Tell the connector the value of the data item outside the named operand entry that an OCCURS DEPENDING ON table of the entry depends on (ISO/IEC 1989:2002
    /// §2002:13.16.36.3 GR7, GR9: the number of occurrences a WRITE or REWRITE puts on the medium). The statement that names the entry reads the item in the program it
    /// executes in, so a GLOBAL file's operand in a contained program reads the item of that program, which the program that registered the plan cannot reach.</summary>
    public void NameOperandOutsideCount(string name, int count)
    {
        if (_files.TryGetValue(name, out var c)) c.NamedOperandOutsideCount = count;
    }

    /// <summary>Whether the record description entry the file's SELECT WHEN clauses select for <paramref name="internalImage"/> is described as national
    /// (<see cref="RecordFormat.SelectedIsNational"/>): the space a short record of a SORT or MERGE transfer is filled with.</summary>
    public bool SelectedRecordIsNational(string name, string internalImage) =>
        _files.TryGetValue(name, out var c) && c is SequentialConnector sequential && sequential.SelectedRecordIsNational(internalImage);

    /// <summary>Told when this registry starts (<c>true</c>, before an OPEN is dispatched) or stops (<c>false</c>) owing its run
    /// unit an ending: the owning run unit uses it to answer for what it owes at process exit and to be collectable when it
    /// owes nothing (<see cref="RunUnit.EndAtProcessExit"/>).</summary>
    internal Action<bool>? Owing { get; set; }

    private bool _owing;

    /// <summary>The registry owes an ending (§2023:14.6.11 GR2): a file in the open mode, or a transaction standing that
    /// §2023:9.1.18.5 commits at a normal termination.</summary>
    private bool OwesAnEnding() =>
        _files.Values.Any(c => c.Modes.IsOpen) || Transactions.Stand;

    internal void NoteOwing()
    {
        if (_owing) return;
        _owing = true;
        Owing?.Invoke(true);
    }

    /// <summary>After a CLOSE, a COMMIT, a ROLLBACK or an OPEN that opened nothing (<see cref="OpenStatement"/>): a registry with nothing
    /// left to end gives its run unit back to the garbage collector, so a host's per-request ambient run units that opened
    /// and closed their files are not pinned until exit.</summary>
    internal void SettleOwing()
    {
        if (!_owing || OwesAnEnding()) return;
        _owing = false;
        Owing?.Invoke(false);
    }

    /// <summary>⛔ TEST SEAM: run, with the connector's name, before each attempt of a governed statement's
    /// record-lock grant (<c>GovernedStatement.GrantReadLockBeforeRetrieval</c>; and before the post-retrieval grant of GR22's skip-scan)
    /// — the instants another run unit's statement can take or give back the record on a connector with no store statement.
    /// A case uses it to run that statement at the exact point, as <c>FaultHostMedium.BeforeOperation</c> does for the
    /// medium. Null in every program: the cost is one null test per attempt.</summary>
    internal Action<string>? ReadLockWindow { get; set; }

    /// <summary>⛔ THE ONE GOVERNED FORMAT-1 (sequential-access) READ — sequential, relative AND indexed
    /// organization (§2023:9.1.16; the READ lock rules §2023:14.9.30.4 GR7–GR12 are ALL-FORMATS rules, and GR22 is a
    /// Format-1 rule because ADVANCING appears only in the Format-1 general format and §2023:14.9.30.3 SR6 bars it
    /// under ACCESS MODE RANDOM). Returns the I-O status; a record was made available iff it begins '0'.
    /// <para>⛔ GOVERNANCE DECIDES BEFORE THE POSITION MOVES, ON EVERY ORGANIZATION. Each
    /// connector NAMES the record its next read would make available —
    /// <see cref="FileConnector.PeekSequentialRecordId"/>, its own §2023:14.9.30.4 GR21 selection run without
    /// committing — so the GR9 conflict check and the §2023:12.4.5.9.4 GR7 ceiling both run BEFORE the physical
    /// step. That is what GR10 a) ("The file position indicator is unchanged"), GR10 d) ("The key of reference
    /// for indexed files is unchanged") and GR13 a) ("… and, IF the record operation conflict condition did not
    /// occur, the file position indicator is set") require. The keyed walk does not fall through to a post-read
    /// check on the ground that it "learns which record that is by reading it": the selection is a
    /// lookup and the read is the COMMIT, so a post-read '51' would leave the position advanced, silently skipping
    /// the record it failed on.</para>
    /// <para><b>ADVANCING ON LOCK (GR22) needs no peek</b>, which is why the skip-scan is written ONCE here
    /// rather than per-arm: the rule's own model IS post-read — "as if the locked record were read and then the
    /// same READ statement were executed", repeated "until either an unlocked record is read or the end of the
    /// file is encountered if NEXT is specified or implied, or the beginning of file is encountered if PREVIOUS
    /// is specified" — and "A record operation conflict condition does not exist", so GR10 a) never applies to
    /// it. While the loop lived on the sequential arm alone a relative or indexed READ ADVANCING ON LOCK
    /// answered '51', precisely the status GR22 says cannot arise.</para>
    /// </summary>
    public string ReadShared(string name, bool previous, FileRecordLock phrase, bool advancingOnLock,
        bool ignoringLock, FileRetryKind retryKind, long retryAmount, out string image)
    {
        using var statement = GovernedStatement.Begin(this, name, retryKind, retryAmount);
        return statement.Read(ReadRetrieval.Sequential(previous), phrase, advancingOnLock, ignoringLock, out image);
    }

    /// <summary>⛔ THE ONE GOVERNED FORMAT-2 (random-access) READ — relative and indexed organization
    /// (§2023:9.1.16; §2023:14.9.30.4 GR7–GR12 are ALL-FORMATS rules). Returns the I-O status.
    /// <para>It owns the physical retrieval for the same reason its Format-1 sibling does: the
    /// record identified for access is knowable before the read — GR29's relative record number, GR32's key of
    /// reference — so the GR9 conflict check and the §2023:12.4.5.9.4 GR7 ceiling run first and §2023:14.9.30.4 GR10 a)/d) hold. It
    /// replaced a POST-read <c>ReadLockGovern</c> patch applied to a status the connector had already committed a
    /// position for; on an indexed '51' that also left <c>_refKey</c> assigned, against GR10 d).</para>
    /// <para>ADVANCING ON LOCK is not in the Format-2 general format at all (§2023:14.9.30.2) and §2023:14.9.30.3 SR6 bars
    /// it under ACCESS MODE RANDOM, so this entry carries no advancing-on-lock argument.</para></summary>
    public string ReadKeyedShared(string name, int keyIndex, string keyedRecordImage, FileRecordLock phrase,
        bool ignoringLock, FileRetryKind retryKind, long retryAmount, out string image, RecordExtents? areaExtents = null)
    {
        using var statement = GovernedStatement.Begin(this, name, retryKind, retryAmount);
        return statement.Read(ReadRetrieval.ByKey(keyIndex, keyedRecordImage, areaExtents), phrase, advancingOnLock: false,
            ignoringLock, out image);
    }

    /// <summary>Governed WRITE for a sharing-active connector, any organization (§2023:14.9.51.4 GR10/GR11 + §2023:14.7.9).
    /// No '51' record-operation conflict is defined for WRITE — §2023:9.1.13.8's 51 covers "an attempt to ACCESS a
    /// record", the WRITE general rules define no 51 leg, and GR33/GR42 state the invalid-key checks ignore record
    /// locks; GR16's RETRY governs implementor "resources … locked by another run unit", which cannot arise
    /// in-process, so no WRITE RETRY ever waits on one. The one conflict a WRITE WITH LOCK CAN meet is the
    /// §2023:12.4.5.9.4 GR7 lock ceiling ('53'/'54', §2023:9.1.13.8 items 3/4), a record operation conflict condition that
    /// §2023:14.7.9.3 GR4 engages on, so the statement's RETRY phrase rides to <c>GovernedStatement.LockCeilingRefusal</c> and the
    /// ceiling is judged by <see cref="RetryDiscipline.RetryLoop"/> like every other conflict. Returns the I-O
    /// status.</summary>
    public string WriteShared(string name, string image, int length, FileRecordLock phrase,
        FileRetryKind retryKind, long retryAmount, Func<LinagePage>? page, WriteAdvance advance = default,
        RecordExtents? extents = null, bool nationalRecord = false, int namedEntry = RecordFormat.BySelectWhen, bool implicitRecord = false)
    {
        using var statement = GovernedStatement.Begin(this, name, retryKind, retryAmount);
        return statement.Write(image, length, phrase, page, advance, extents, nationalRecord, namedEntry, implicitRecord);
    }

    /// <summary>Governed REWRITE for a sharing-active connector, any organization (§2023:14.9.35.4 GR11/GR12 + §2023:14.7.9):
    /// the pre-operation conflict check against the record identified for rewriting (locked by another connector
    /// → RETRY re-checks, else 51 with the record NOT rewritten, the record area unaffected and the FPI unchanged
    /// — GR11a-c/GR14), then the GR12 lock actions. Returns the I-O status.</summary>
    public string RewriteShared(string name, string image, int length, FileRecordLock phrase,
        FileRetryKind retryKind, long retryAmount, RecordExtents? extents = null, bool nationalRecord = false, int namedEntry = RecordFormat.BySelectWhen,
        bool implicitRecord = false)
    {
        using var statement = GovernedStatement.Begin(this, name, retryKind, retryAmount);
        return statement.Rewrite(image, length, phrase, extents, nationalRecord, namedEntry, implicitRecord);
    }

    /// <summary>Governed DELETE RECORD for a sharing-active connector (§2023:14.9.10.4 GR6/GR7 + §2023:14.7.9): the
    /// pre-operation conflict check against the record identified for deletion (locked by another connector →
    /// RETRY re-checks, else 51 with the record NOT removed — GR6a-c), then the GR7 releases: a self-lock on
    /// another record at the beginning (GR7a2, single), the deleted record's lock at completion (GR7a1/GR7b).
    /// Returns the I-O status. Unlike its WRITE/REWRITE siblings this body consults no
    /// <c>GovernedStatement.LocksEffective</c> — DELIBERATE, not an omission: the
    /// siblings gate their lock ACQUISITIONS on it, and DELETE acquires none; GR7's releases are conditioned
    /// on "record locks are in effect", but a connector for which locks are not effective HOLDS none, so the
    /// unconditional releases are correct by vacuity. The conflict CHECK is never disabled (§2023:9.1.16 — a locked
    /// record is inaccessible to another connector regardless of that connector's own lock mode).</summary>
    public string DeleteShared(string name, string keyedRecordImage, FileRetryKind retryKind, long retryAmount,
        RecordExtents? areaExtents = null)
    {
        using var statement = GovernedStatement.Begin(this, name, retryKind, retryAmount);
        return statement.Delete(keyedRecordImage, areaExtents);
    }

    /// <summary>UNLOCK file [RECORD[S]] (<see cref="GovernedStatement.Unlock"/>); the RECORD phrase changes nothing (§2023:14.9.47.4 GR1).</summary>
    public void Unlock(string name, bool records)
    {
        _ = records;
        GovernedStatement.Unlock(this, name);
    }

    // ── The record-lock primitives (also the CobolFileLockTests surface) ─────────────────────────────────────

    /// <summary>Acquire a lock on <paramref name="recId"/> for connector <paramref name="name"/> (§2023:12.4.5.9.4 GR7
    /// ceilings enforced). Returns 00 on grant.</summary>
    public string LockRecord(string name, string recId) =>
        PhysicalOf(name).Locks.Acquire(name, recId, _files.GetValueOrDefault(name));

    /// <summary>True when <paramref name="recId"/> is locked by a connector OTHER than <paramref name="name"/>.</summary>
    public bool IsLockedByOther(string name, string recId) =>
        PhysicalOf(name).Locks.HolderOf(name, recId, _files.GetValueOrDefault(name)) != RecordLockHolder.None;

    /// <summary>Release every record lock held by <paramref name="name"/> on its physical file (UNLOCK, CLOSE).</summary>
    public void ReleaseAllForConnector(string name) => PhysicalOf(name).Locks.ReleaseAll(name);

    /// <summary>Release a single record lock a connector holds (the LOCK MODE single-lock discipline, §2023:12.4.5.9.4 GR6).</summary>
    public void ReleaseSingle(string name, string recId) => PhysicalOf(name).Locks.Release(name, recId);

    // ── Internals ────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The connector's LIVE §2023:12.4.5.3 GR3 association — the resolved host path it is associated with
    /// right now (an unknown name answers with the key itself, which the physical-file table treats as its own
    /// bucket). Public because the association is a queryable property of the connector, not registry-private
    /// state: it changes at every OPEN/SORT/MERGE, so nothing may cache it.</summary>
    public string HostPathOf(string name) => _files.TryGetValue(name, out var c) ? c.HostPath : name;

    /// <summary>⛔ THE PHYSICAL-FILE STATE A CONNECTOR'S RECORD STATEMENTS AND LOCKS ARE OVER: the one its last OPEN
    /// arbitrated (<see cref="FileConnector.AssociatePhysical"/>), which stays the connector's while the file at its path is
    /// replaced outside the run unit — a path lookup would hand it the new file's state, and the old file's record locks (what a
    /// CLOSE under commit control keeps among them) would be invisible to it. A connector never opened through this registry has
    /// no association, and the state is the one its path names now (<see cref="PhysicalFileTable.For"/>).</summary>
    internal PhysicalFileTable.State PhysicalOf(FileConnector c) =>
        c.Physical ?? _physical.For(c.HostPath, HostFile.IdentityAt(c.HostPath));

    /// <summary><see cref="PhysicalOf(FileConnector)"/> of the connector registered as <paramref name="name"/>; for a name that
    /// is none, the key stands for its own bucket (<see cref="HostPathOf"/>).</summary>
    private PhysicalFileTable.State PhysicalOf(string name) =>
        _files.TryGetValue(name, out var c) ? PhysicalOf(c) : _physical.For(name, null);
}
