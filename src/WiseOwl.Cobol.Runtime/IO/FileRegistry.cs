// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.ExceptionServices;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Store;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The run-unit file-connector registry (DESIGN-runtime-library §2.2): ONE lookup keyed by COBOL file-name over
/// the polymorphic <see cref="FileConnector"/> — no sequential-first probe, no <c>Keyed*</c> fallthrough (the
/// former second dispatch mechanism, deleted per the singular-pattern rule). Owns the GC deferred-close queue
/// (per-object connectors, §2023:9.3.1), the per-object instance-key mint (M2-OO-1i), the CLOSE-WITH-LOCK set, the
/// per-connector declared sharing postures, and the <see cref="PhysicalFileTable"/> (§2023:9.1.15/§2023:9.1.16). The
/// static <see cref="CobolFile"/> facade (the emitted surface) is a pure delegator onto this instance.
/// Verbs whose statement forms are organization-specific keep their organization checks here: a sequential-only
/// verb (WRITE ADVANCING, LINAGE, plain READ) no-ops on a keyed connector exactly as the split registries did —
/// the emitter routes keyed files through the keyed verb entries.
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

    /// <summary>The per-connector declared sharing/lock metadata, from the SELECT's SHARING and LOCK MODE clauses
    /// (an absent entry reads as <see cref="ConnectorShare.ImplementorDefault"/>). Presence is NOT record-locking
    /// participation: that is <see cref="ConnectorShare.RecordLocksSetUnder"/>, which asks for a LOCK MODE clause.</summary>
    private readonly Dictionary<string, ConnectorShare> _connectorShares = new(CobolNames.Comparer);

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

    /// <summary>The physical-file table (§2023:9.1.15/§2023:9.1.16), for the <see cref="TransactionCoordinator"/>.</summary>
    internal PhysicalFileTable Physical => _physical;

    /// <summary>The per-physical-file keyed stores, for the <see cref="TransactionCoordinator"/>'s order of the open stores.</summary>
    internal StoreTable Stores => _stores;

    public FileRegistry() => Transactions = new TransactionCoordinator(this);

    /// <summary>The per-physical-file KEYED record stores (§2023:14.9.10.4 GR5): one record store
    /// per resolved host path, attached by every relative/indexed connector over it, so mutations are visible
    /// across connectors and the close order cannot pick a surviving private view.</summary>
    private readonly StoreTable _stores = new();

    // ── Run-unit lifecycle ───────────────────────────────────────────────────────────────────────────────────

    /// <summary>⛔ THE DOCUMENTED RUNTIME OPT-OUT FROM THE INDEXED KEY CHECK — GnuCOBOL's <c>COB_KEYCHECK=OFF</c>
    /// under this repository's own naming, and part of the Annex A.1 item 129 determination rather than an
    /// escape from it (docs/CONFORMANCE.md row <c>DOC-A.1-129</c>; owner decision, kb/Work PB802).
    /// With it off, the key table leaves §2023:14.9.27.4 GR10's validated set for the run and the organization,
    /// record type and record sizes stay in it.
    /// <para>⛔ <c>WISEOWL_COBOL_</c>, NEVER <c>COBOL_</c>: <see cref="SwitchStore.Prefix"/> is <c>COBOL_</c>, so a
    /// <c>COBOL_KEYCHECK</c> would fall inside the §2023:12.3.7 external-switch FAMILY that
    /// <see cref="RuntimeConfig"/> registers as a pattern. It belongs with <see cref="SystemClock.PinVariable"/>
    /// in the <c>WISEOWL_COBOL_</c> family, and <see cref="RuntimeConfig"/> lists it like every other variable the
    /// runtime reads (<c>RuntimeConfigTests</c> refuses an unregistered one).</para></summary>
    public const string KeyCheckVariable = "WISEOWL_COBOL_KEYCHECK";

    /// <summary>Whether this run unit validates an INDEXED file's key table on OPEN — see
    /// <see cref="KeyCheckVariable"/>. Read ONCE per run unit, at its first use (the first keyed file's registration),
    /// and forgotten by <see cref="Reset"/>, which IS the run-unit boundary the runtime has (the emitted driver calls
    /// <c>CobolFile.Init</c>), so an OPEN never re-reads the environment and a run unit's answer cannot change under it
    /// mid-run. Lazy, not read at construction or in <see cref="Reset"/>: an unreadable value stops the run
    /// (<see cref="EnvironmentSetting.Switch"/>), and only a statement runs inside the activation boundary
    /// that reports the stop; the driver's <c>Init</c> runs before it.</summary>
    public bool KeyCheck => _keyCheck ??= ReadKeyCheck();

    /// <summary><see cref="KeyCheck"/>'s answer for this run unit; null until its first use.</summary>
    private bool? _keyCheck;

    /// <summary>On/off in <see cref="EnvironmentSetting.Switch"/>'s vocabulary; on when unset, because the check is the
    /// default and only an explicit request removes it; any other value stops the run.</summary>
    internal static bool ReadKeyCheck(string? value) => EnvironmentSetting.Switch(KeyCheckVariable, value, whenUnset: true);

    private static bool ReadKeyCheck() => ReadKeyCheck(Environment.GetEnvironmentVariable(KeyCheckVariable));

    /// <summary>Reset the registry (run-unit start): a connector an earlier run unit left open gets that run unit's
    /// implicit CLOSE (<see cref="CloseAll"/>, every organization alike: a keyed connector is never dropped
    /// still open, its records unpersisted and its §2023:9.1.15 file lock held against every later run unit),
    /// then everything is cleared, the instance-key sequence restarts and the sharing registries
    /// empty, whether or not a close failed.</summary>
    public void Reset()
    {
        _keyCheck = null;   // a NEW run unit re-reads the environment at its first use (see KeyCheck)
        try { CloseAll(); }
        finally
        {
            _files.Clear();
            Transactions.Clear();   // CloseAll gave back what was kept and ended every transaction it could; the rest are the dead-owner step's
            _locked.Clear();
            _instSeq = 0;
            while (_pendingObjectClose.TryDequeue(out _)) { }   // a new run unit starts with a clean queue
            _connectorShares.Clear();
            _shareBeforeCommitControl.Clear();   // the set ForgetConnectorState forgets, for every connector at once
            _alternateKeysDescribed = null;
            _physical.Clear();
            _stores.Clear();   // a new run unit re-reads every physical file
        }
    }

    /// <summary>Request the §2023:9.1.4 deletion-time CLOSE of a per-object connector FROM THE GC FINALIZER THREAD:
    /// only enqueue the key; the mutator thread performs the real close in <see cref="DrainPendingObjectCloses"/>.</summary>
    public void EnqueueInstanceClose(string key) => _pendingObjectClose.Enqueue(key);

    /// <summary>Perform any GC-requested per-object closes on the MUTATOR thread (called at the top of Open, a safe
    /// point where no other registry mutation is in flight; <see cref="CloseAll"/> drains the queue itself, one
    /// close at a time under its §2023:14.6.11 GR2 guard).</summary>
    private void DrainPendingObjectCloses()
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
    /// (<see cref="_locked"/>), its declared posture (<see cref="_connectorShares"/>) and the posture commit control displaced
    /// (<see cref="_shareBeforeCommitControl"/>). Every way a connector leaves the registry — dropped with its object
    /// (<see cref="CloseAndDrop"/>) or displaced by a registration (<see cref="CloseDisplaced"/>) — forgets all three here, and
    /// <see cref="Reset"/> clears the same set: a replacement is a NEW file connector in its initial state (§2023:8.6.4: <i>"The
    /// initial state of a file connector is that it is not in an open mode"</i>; a CANCELed program called again is in its initial
    /// state, §2023:14.9.5.4 GR3), so it inherits no lock and no posture its own SELECT did not write (the stale-table shape described below). A displaced connector's CLOSE WITH LOCK is forgotten too: otherwise the
    /// program CANCELed and called again would answer '38' to its first OPEN.</summary>
    private void ForgetConnectorState(string name)
    {
        _locked.Remove(name);
        _connectorShares.Remove(name);
        _shareBeforeCommitControl.Remove(name);
    }

    // ── Registration ─────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Register a SELECTed sequential file (one per SELECT). Re-registering an INTERNAL connector
    /// replaces it — a registration only runs from a §2023:14.6.2.3.2 INITIAL-state activation (an INITIAL/fresh
    /// instance, or a unit-scoped RECURSIVE unit after run-unit start/CANCEL reset its static guard),
    /// where "not ... in any open mode" (action 3) is exactly a fresh connector; anything the
    /// replacement displaces is closed first (<see cref="CloseDisplaced"/>). An EXTERNAL connector (the
    /// <see cref="FileRegistryKey.ExternalFileBand"/> key band) is ONE per run unit shared by every describing program (ISO §2023:13.18.22.4
    /// GR4a) — a later describer keeps the existing live connector (IC227A).</summary>
    public void Register(string cobolName, string assignTarget, int recordWidth, bool lineSequential,
        bool optional, int varyMin, int varyMax, string? selectName = null, int edition = 2023, int recordMax = 0, bool printFile = false)
    {
        if (FileRegistryKey.IsExternal(cobolName) && _files.TryGetValue(cobolName, out var existing))
        {
            // the run-unit EXTERNAL connector already exists (§2023:13.18.22.4 GR4a); it is a print file when ANY describing program writes ADVANCING to it
            if (printFile && existing is SequentialConnector shared) shared.AdvancingDeclared = true;
            return;
        }
        CloseDisplaced(cobolName);
        _files[cobolName] = new SequentialConnector(CobolFile.ResolveHostPath(assignTarget), recordWidth,
            lineSequential, varyMin, varyMax)
        { IsOptional = optional, SelectName = selectName ?? KeyTail(cobolName), Edition = edition, Area = { RecordMax = recordMax }, Transactions = Transactions.Sequential, AdvancingDeclared = printFile };
    }

    /// <summary>Register a SELECTed REPORT FILE (§2023:9.1.22; a file description entry with REPORT IS and, legally, no
    /// record description — §2023:13.4.5.3 SR8). It is a <see cref="SequentialConnector"/> whose
    /// <paramref name="lineWidth"/> is the widest hosted RD's line width, NOT a record length, so the connector is
    /// told it has no record description (<c>recordDescribed: false</c>) and no rule that compares the file's bytes
    /// with a record length applies to it. The one registration a record-less FD makes, beside
    /// <see cref="Register"/>'s one for every FD that has records.</summary>
    public void RegisterReport(string cobolName, string assignTarget, int lineWidth, bool optional,
        string? selectName = null, int edition = 2023)
    {
        if (FileRegistryKey.IsExternal(cobolName) && _files.ContainsKey(cobolName))
            return;   // the run-unit EXTERNAL connector already exists (§2023:13.18.22.4 GR4a)
        CloseDisplaced(cobolName);
        // lineSequential: false is deliberate for EVERY report file, whatever ORGANIZATION it names (docs/CONFORMANCE.md
        // DOC-A.1-159): the report writer's line end is the host newline either way, so the
        // connector never takes the line sequential arm and a print line holding a character above U+00FF is refused
        // with '91' (§2023:9.1.13.11), never the '71' of §2023:14.9.51.4 GR23, which is a line sequential file's WRITE rule.
        // The value is not observable: GENERATE sets no FILE STATUS item and runs no USE procedure (§2023:9.1.13.1).
        _files[cobolName] = new SequentialConnector(CobolFile.ResolveHostPath(assignTarget), lineWidth,
            lineSequential: false, recordDescribed: false)
        { IsOptional = optional, SelectName = selectName ?? KeyTail(cobolName), Edition = edition, Transactions = Transactions.Sequential };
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
    private static string KeyTail(string key)
    {
        int sep = key.LastIndexOf(FileRegistryKey.Separator, StringComparison.Ordinal);
        string tail = sep >= 0 ? key[(sep + FileRegistryKey.Separator.Length)..] : key;
        int hash = tail.IndexOf('#');
        return hash > 0 ? tail[..hash] : tail;
    }

    /// <summary>Register a SELECTed RELATIVE file (§2023:12.4.5.13; <paramref name="relativeKeyDigits"/> drives the
    /// '14'/'24' RRN-digit statuses, 0 = no RELATIVE KEY clause).</summary>
    public void RegisterRelative(string cobolName, string assignTarget, int recordWidth, bool optional,
        int accessMode, int relativeKeyDigits, int varyMin, int varyMax, string? selectName = null,
        int edition = 2023)
    {
        if (FileRegistryKey.IsExternal(cobolName) && _files.ContainsKey(cobolName))
            return;   // §2023:13.18.22.4 GR4a
        CloseDisplaced(cobolName);
        _files[cobolName] = new RelativeConnector(CobolFile.ResolveHostPath(assignTarget), recordWidth,
            (KeyedAccess)accessMode, relativeKeyDigits, varyMin, varyMax)
        {
            IsOptional = optional, SelectName = selectName ?? KeyTail(cobolName), SharedStores = _stores,
            KeyCheck = KeyCheck, Edition = edition, KeptSink = kept => Transactions.Keep(cobolName, kept), Transactions = Transactions.Sequential,
        };
    }

    /// <summary>Register a SELECTed INDEXED file with its PRIME key's byte windows (§2023:12.4.5.12; one per data-name-2 of
    /// the SOURCE phrase, GR2 — <see cref="KeySegment"/>) and its optional §2023:12.4.5.7 collating sequence (null = native
    /// ordinal; <paramref name="primeNational"/> when it is a national one).</summary>
    public void RegisterIndexed(string cobolName, string assignTarget, int recordWidth, bool optional,
        int accessMode, KeySegment[] primeKey, int varyMin, int varyMax, CobolCollation? primeCollation = null,
        bool primeNational = false, string? selectName = null, int edition = 2023)
    {
        if (FileRegistryKey.IsExternal(cobolName) && _files.ContainsKey(cobolName))
        {
            // §2023:13.18.22.4 GR4a: the connector exists; this describer's alternate keys are the same keys
            // (§2023:12.4.5.3 GR1, refused when they differ), so its AddAlternateKey calls must not append them again.
            _alternateKeysDescribed = cobolName;
            return;
        }
        _alternateKeysDescribed = null;
        CloseDisplaced(cobolName);
        _files[cobolName] = new IndexedConnector(CobolFile.ResolveHostPath(assignTarget), recordWidth,
            (KeyedAccess)accessMode, primeKey, varyMin, varyMax, primeCollation, primeNational)
        {
            IsOptional = optional, SelectName = selectName ?? KeyTail(cobolName), SharedStores = _stores,
            KeyCheck = KeyCheck, Edition = edition, KeptSink = kept => Transactions.Keep(cobolName, kept), Transactions = Transactions.Sequential,
        };
    }

    /// <summary>The external indexed connector whose later describing program's ALTERNATE RECORD KEY registrations (the calls
    /// that follow its <see cref="RegisterIndexed"/>) are already on the shared connector, or null (§2023:12.4.5.3 GR1).</summary>
    private string? _alternateKeysDescribed;

    /// <summary>Register one ALTERNATE RECORD KEY (§2023:12.4.5.6) by its byte windows, in declaration order, with its
    /// optional §2023:12.4.5.7 collating sequence (null = native ordinal; <paramref name="national"/> when it is a national one)
    /// and §2023:12.4.5.6.4 GR6 SUPPRESS WHEN value.</summary>
    public void AddAlternateKey(string name, KeySegment[] key, bool duplicates, CobolCollation? collation = null,
        bool national = false, string? suppress = null)
    {
        if (name == _alternateKeysDescribed) return;
        if (_files.TryGetValue(name, out var c) && c is IndexedConnector ix)
            ix.AddAlternateKey(key, duplicates, collation, national, suppress);
    }

    // ── OPEN / CLOSE ─────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>OPEN in <paramref name="mode"/> (ISO §2023:14.9.27), with no sharing or retry phrase on the statement
    /// — <see cref="OpenCore"/> arbitrates it against the physical-file registry exactly like the phrase-bearing
    /// <see cref="OpenShared"/>, one polymorphic dispatch for all three organizations.</summary>
    public void Open(string name, FileOpenMode mode, string assign, bool assignDynamic, Func<LinagePage>? page)
        => OpenCore(name, mode, null, FileRetryKind.None, 0, OpenTapePhrase.None, assign, assignDynamic, page);

    /// <summary>OPEN … WITH NO REWIND (ISO §2023:14.9.27) — the same arbitrated <see cref="OpenCore"/> with the
    /// phrase's flag set, so the '07' overlay is the ONE effect site whichever entry point the emitter picks.
    /// The OPEN twin of <see cref="CloseNoRewind"/>: the same phrase, the same medium model, the same '07'
    /// (§2023:9.1.13.2 GR6). The phrase is bound, never parsed and dropped: an OPEN … WITH NO REWIND
    /// reports '07' as its CLOSE spelling does.</summary>
    public void OpenTape(string name, FileOpenMode mode, OpenTapePhrase tape, string assign, bool assignDynamic,
        Func<LinagePage>? page)
        => OpenCore(name, mode, null, FileRetryKind.None, 0, tape, assign, assignDynamic, page);

    /// <summary>⛔ THE ONE SITE for the OPEN statement's NO REWIND phrase — §2023:14.9.27.4 GR11 and GR12, keyed on
    /// the SAME medium model the CLOSE arm's Table 14 is keyed on (<see cref="PhysicalFileCategory"/>), so the
    /// two statements cannot hold different positions on one phrase. Both open entry points call it, because
    /// SHARING/RETRY and NO REWIND are independent phrases of one general format and a statement may write both.
    ///
    /// <para>GR11: <i>"The NO REWIND phrase will be ignored if it does not apply to the storage medium on which
    /// the file resides. If the NO REWIND phrase is ignored, the OPEN statement is successful and the I-O status
    /// associated with file-name-1 is set to '07'."</i> §2023:9.1.13.2 GR6 fixes what "does not apply to the
    /// storage medium" means — '07' is <i>"An OPEN or CLOSE statement … successfully executed but … an OPEN
    /// statement with the NO REWIND phrase references a physical file on a non-reel/unit medium"</i> — so the
    /// medium the phrase does not apply to is exactly category (a) <see cref="PhysicalFileCategory.NonUnit"/>,
    /// the only category any supported connector reports for a sequential file.</para>
    ///
    /// <para>GR12 governs the OTHER medium: <i>"If the storage medium for the file permits rewinding …"</i>,
    /// i.e. the unit-structured categories (b)/(c). No supported medium is in either — the same closure
    /// <c>CloseCell</c>'s <c>UnitStructuredOnly</c> guard rests on — so reaching GR12 b) here would mean a
    /// new medium had been added without implementing its suppress-the-repositioning arm, and that is LOUD
    /// rather than a silent plain open. Category (d) is unreachable from the other side: §2023:14.9.27.3 SR5 rejects
    /// the phrase on a non-sequential file at bind time (COBOL1802).</para>
    ///
    /// <para>The '07' rides a SUCCESSFUL open only. §2023:14.9.27.4 GR25a makes an unsuccessful OPEN place "a
    /// value … to indicate the condition that caused the OPEN statement to be unsuccessful", which GR11's
    /// warning must not displace — hence the '0' first-digit test, the same guard the CLOSE arm's symbol g
    /// carries. Within the successful values it DOES displace: §2023:9.1.13.2 item 4 a)'s '05' (an OPTIONAL INPUT
    /// file that is not present) is a description in the status-value clause, while GR11 is an explicit
    /// assignment in the statement's own general rules, and §2023:14.9.27.4 assigns '05' only in GR17, whose EXTEND/
    /// I-O modes SR6 excludes from carrying the phrase at all. The determination is recorded in
    /// docs/CONFORMANCE.md §3.</para></summary>
    private void NoRewindPhraseEffect(string name)
    {
        var c = Require(name);
        if (c.Category is not PhysicalFileCategory.NonUnit)
            throw new InvalidOperationException(
                $"OPEN WITH NO REWIND reached a {c.Category} connector '{name}' — §2023:14.9.27.4 GR11 answers only "
                + "for a non-reel/unit medium (§2023:9.1.13.2 item 6) and §2023:14.9.27.4 GR12b's suppress-the-repositioning arm is "
                + "unimplemented because no supported medium permits rewinding (docs/CONFORMANCE.md §7, A.1 "
                + "item 24); a new medium must implement it here (kb/Work PB317)");
        if (c.Status[0] == '0') c.SetStatus(FileStatusCode.PhraseOnNonReelMedium);
    }

    /// <summary>⛔ THE ONE SITE for the OPEN statement's COBOL-85 REVERSED phrase — <i>the file is positioned at
    /// its END, and every subsequent READ makes the PRECEDING record available, the at end condition arising at
    /// the file's first record</i>. The phrase was deleted by ISO 2002 (VERSION_CHANGE_REFERENCE row 7.12,
    /// gate <c>open-reversed-removed-2002</c>/COBOL0902), so this runs only under <c>--std 85</c>; the
    /// repository holds no 1985 text, so the semantics are the VCR row's plus the surveyed implementations
    /// (GnuCOBOL implements REVERSED for sequential files), per the standing latitude decision.
    ///
    /// <para>⛔ IT IS A POSITIONING, NOT A SECOND READ PATH. §2023:14.9.30.4 GR21c already defines retrieval in the
    /// decreasing direction — <i>"the first existing record in the physical file whose relative key number is
    /// … less than the file position indicator if PREVIOUS is specified"</i> — and
    /// <see cref="SequentialConnector"/> implements it for
    /// <c>READ … PREVIOUS</c>. REVERSED therefore sets the connector's retrieval DIRECTION and its file position
    /// indicator and adds no retrieval code at all: a second backward walk would be the same rule written twice,
    /// and the two would drift on the very edge cases (RECORD VARYING framing, the at-end boundary) the existing
    /// one has goldens for.</para>
    ///
    /// <para>The connector is a <see cref="SequentialConnector"/> by construction — the binder admits REVERSED
    /// for RECORD sequential organization only (COBOL2210), because the backward walk §2023:14.9.30.3 SR7 denies
    /// to LINE SEQUENTIAL is exactly the walk this phrase establishes — so anything else here is a COMPILER
    /// defect and LOUD, the same posture <see cref="NoRewindPhraseEffect"/> takes for an unexpected medium.
    /// §2023:14.9.27.4 GR25a owns an unsuccessful open's status and its "the file is not affected", so an
    /// unsuccessful OPEN is left alone rather than repositioned.</para></summary>
    private void ReversedPhraseEffect(string name)
    {
        var c = Require(name);
        if (c.Status[0] != '0') return;   // §2023:14.9.27.4 GR25a — the file is not affected
        if (c is not SequentialConnector f)
            throw MisroutedVerb("OPEN REVERSED", name, c);
        f.PositionReversed();   // self-guarding: §1985:VII.4.3.4 GR10 — a medium that cannot be positioned ignores the phrase
    }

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
    public void Close(string name)
    {
        CloseByFormat(name, CloseFormat.Normal);
    }

    /// <summary>⛔ THE ONE CLOSE DISPATCH — §2023:14.9.6.4 GR3: <i>"The results of executing each type of CLOSE for
    /// each category of physical file are summarized in Table 14, Relationship of categories of physical files
    /// and the format of the CLOSE statement."</i> The cell is looked up in <see cref="Table14"/> from the
    /// written form and the connector's own <see cref="FileConnector.Category"/> (§2023:14.9.6.4 GR2), and its
    /// symbols are then EXECUTED. No written form carries a hand-copied transcription of its own
    /// Non-unit cell: the (b)/(c) columns are represented and the category placement lives
    /// in <see cref="FileConnector.Category"/>.
    ///
    /// <para>§2023:14.9.6.4 GR1 is hoisted here, ahead of every symbol: <i>"The file connector referenced by
    /// file-name-1 shall be open. If the file connector is not open, the CLOSE statement is unsuccessful and
    /// the I-O status indicator for the file connector is set to '42'."</i> One rule, one place — and it is
    /// what keeps <see cref="SharedClose"/>'s lock release off the unsuccessful path, where the connector holds
    /// nothing to release and GR9's "execution of the CLOSE statement" has performed none of its actions.</para></summary>
    private void CloseByFormat(string name, CloseFormat format)
    {
        try { CloseCell(name, format); }
        finally { SettleOwing(); }   // the settlement rides the state transition, not its callers
    }

    private void CloseCell(string name, CloseFormat format)
    {
        var c = Require(name);
        var cell = Table14.Cell(format, c.Category);
        // Table 14's 'N/A' cells are the non-sequential × phrase combinations §2023:14.9.6.3 SR1 forbids at BIND
        // time ("The NO REWIND, REEL, and UNIT phrases may be used only with files that are of sequential
        // organization"), so reaching one is a COMPILER defect, never a program error — the old guard's
        // pattern-match miss silently skipped the status assignment and left the FILE STATUS item stale.
        //
        if (cell.HasFlag(CloseSymbol.NotApplicable))
            throw new InvalidOperationException(
                $"CLOSE {format} reached a {c.Category} connector '{name}' — Table 14 marks that cell N/A and "
                + "§2023:14.9.6.3 SR1 rejects it at bind time (kb/Work PB140/PB235)");
        // Symbols a, b, d and f manipulate a unit, a volume pointer or a reel position. No supported medium is
        // in category (b) or (c) (PhysicalFileCategory), so no reachable cell carries one; performing the rest
        // of such a cell and silently dropping these would be a partial CLOSE reported as a whole one.
        if ((cell & Table14.UnitStructuredOnly) != 0)
            throw new InvalidOperationException(
                $"CLOSE {format} on a {c.Category} file needs Table 14 symbols {cell & Table14.UnitStructuredOnly}, "
                + "which require a reel/unit-structured medium — WiseOwl COBOL supports none (docs/CONFORMANCE.md "
                + "§7, A.1 item 24); a new medium must implement them here (kb/Work PB235)");
        bool absent = c.OptionalNotPresent;   // read BEFORE the close (the FPI state survives it)
        // e) Close unit, non-unit-media branch: "Execution of this statement is considered successful. The file
        // remains in the open mode, the file position indicator is unchanged, the I-O status indicator for the
        // file connector is set to '07', and no other action takes place." (§2023:14.9.6.4 GR3 symbol e). "No other
        // action" is also why this arm does NOT call SharedClose: the connector is still OPEN, so releasing the
        // file lock GR9 gave it — or its record locks — would leave an open connector arbitrating against
        // nothing (§2023:14.9.6.4 GR9's release is the "Close file" symbol c's, which this cell does not contain).
        // §2023:14.9.6.4 GR6: for an ABSENT optional input file "no end-of-file or unit processing is performed",
        // so the '07' that describes unit processing is not owed and the close is the plain-successful '00'.
        if (cell.HasFlag(CloseSymbol.CloseUnit))
        {
            c.SetStatus(c.Modes.Transition(FileOperation.Close)
                        ?? (absent ? FileStatusCode.Success
                        : FileStatusCode.PhraseOnNonReelMedium));
            return;
        }
        // §2023:14.9.6.4 GR1 — the not-open guard, ahead of any closing action.
        if (c.Modes.Transition(FileOperation.Close) is { } notOpen) { c.SetStatus(notOpen); return; }
        // c) Close file: "Closing operations specified by the implementor are executed." WiseOwl COBOL's are
        // documented at docs/CONFORMANCE.md §7, A.1 item 24 (which makes them a required documented
        // item) — flush/persist/dispose in CloseCore, plus the §2023:14.9.6.4 GR9 lock release here.
        SharedClose(name, c);   // every connector: every successful OPEN registered it
        c.Close();
        // g) Optional phrases ignored: "The CLOSE statement is executed as if none of the optional phrases were
        // present. The I-O status indicator for the file connector is set to '07'." — §2023:9.1.13.2 GR6's
        // phrase-on-a-non-reel-medium warning, which rides a SUCCESSFUL close only (an unsuccessful '30' keeps
        // its own status) and is not owed for the GR6 absent-optional case.
        if (cell.HasFlag(CloseSymbol.PhrasesIgnored) && !absent && c.Status[0] == '0')
            c.SetStatus(FileStatusCode.PhraseOnNonReelMedium);
    }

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

    /// <summary>CLOSE … WITH LOCK — close, then prevent reopen (a subsequent OPEN is status 38). Only a
    /// SUCCESSFUL close locks: §2023:14.9.6.4 GR1 makes a not-open CLOSE ('42') unsuccessful, and an unsuccessful
    /// CLOSE performs none of its closing actions — an unconditional add would poison every later OPEN of a
    /// file whose CLOSE WITH LOCK failed.
    /// <para>⛔ WHAT IS LOCKED IS A FUNCTION OF THE EDITION (<see cref="DialectBehavior.CloseWithLockLocksFileConnector"/>).
    /// From COBOL-2002 it is the FILE CONNECTOR: §2014:14.9.26.3 GR24 <i>"If the file connector referenced by
    /// file-name-1 is locked by a previously-executed CLOSE statement with the LOCK phrase, the execution of the OPEN statement
    /// is unsuccessful"</i>, so another SELECT of the same physical file still opens it. At COBOL-85 it is the PHYSICAL FILE:
    /// §1985:IX.1.3.4 gives 38 when <i>"an OPEN statement is attempted on a file previously closed with lock"</i>, and §1985:II.2
    /// makes that term <i>"mean the physical file regardless of the file-name used in the COBOL program"</i>, so every OPEN of
    /// the file through any file-name answers 38 for the rest of the run unit. That lock is kept on the physical file's own
    /// state, the one the OPEN arbitrates against (<see cref="ClosedWithLock"/>), never on a path or a name.</para></summary>
    public void CloseWithLock(string name)
    {
        var c = Require(name);
        Close(name);
        if (c.Status[0] != '0') return;
        if (DialectBehaviors.IsActive(DialectBehavior.CloseWithLockLocksFileConnector, c.Edition)) _locked.Add(name);
        else
            // A successful CLOSE closed an open connector, and every OPEN associates its connector with the physical file
            // before it opens it (SharedOpenAttempt), so a closed connector with no physical file is a runtime defect.
            (c.Physical ?? throw new InvalidOperationException($"CLOSE WITH LOCK of '{name}': the connector has no physical file"))
                .ClosedWithLock = true;
    }

    /// <summary>Whether a CLOSE WITH LOCK prevents this OPEN of the connector <paramref name="name"/> (<paramref name="c"/>) on
    /// the physical file <paramref name="file"/> (<see cref="CloseWithLock"/>): from COBOL-2002 the connector is locked
    /// (§2014:14.9.26.3 GR24), at COBOL-85 the physical file (§1985:IX.1.3.4, §1985:II.2).</summary>
    private bool ClosedWithLock(string name, FileConnector c, PhysicalFileTable.State file) =>
        DialectBehaviors.IsActive(DialectBehavior.CloseWithLockLocksFileConnector, c.Edition)
            ? _locked.Contains(name)
            : file.ClosedWithLock;

    /// <summary>CLOSE … REEL/UNIT — Table 14's <c>CLOSE UNIT</c> row (§2023:14.9.6.3 SR2 makes REEL and UNIT
    /// equivalent). On the Non-unit medium WiseOwl COBOL supports that cell is symbol e alone: the file REMAINS
    /// OPEN with status '07' and nothing else happens. <see cref="CloseByFormat"/> executes the cell.</summary>
    public void CloseReelUnit(string name) => CloseByFormat(name, CloseFormat.Unit);

    /// <summary>CLOSE … REEL/UNIT FOR REMOVAL — Table 14's <c>CLOSE UNIT FOR REMOVAL</c> row, a DIFFERENT row
    /// from <see cref="CloseReelUnit"/> even though its Non-unit cell is the same symbol e (the (b)/(c) cells
    /// add symbol d, unit removal). Folding the two forms into one entry would leave the FOR REMOVAL phrase
    /// with no consumer at all.</summary>
    public void CloseReelUnitForRemoval(string name) => CloseByFormat(name, CloseFormat.UnitForRemoval);

    /// <summary>CLOSE … WITH NO REWIND — Table 14's <c>CLOSE WITH NO REWIND</c> row, whose Non-unit cell is
    /// c,g: the file IS closed exactly as if no phrase were present (symbol g) and a SUCCESSFUL close then
    /// reports '07'. <see cref="CloseByFormat"/> executes the cell (the phrase has its own bound
    /// kind, never a plain CLOSE that would report '00').</summary>
    public void CloseNoRewind(string name) => CloseByFormat(name, CloseFormat.NoRewind);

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
        SequentialOf(name, "WRITE").Write(image, length, page);

    /// <summary><c>WRITE record {BEFORE|AFTER} ADVANCING {n LINES | PAGE}</c>; <paramref name="lines"/> = -1 is PAGE.</summary>
    public void WriteAdvancing(string name, string image, int lines, bool before, Func<LinagePage>? page) =>
        SequentialOf(name, "WRITE ADVANCING").WriteAdvancing(image, lines, before, page);

    /// <summary>Make <paramref name="drain"/> the holder of the connector's one held-back print line (see
    /// <see cref="FileConnector.HeldLineDrain"/>). A DIFFERENT holder is drained first: its line
    /// was produced earlier, so it reaches the medium before anything the new holder writes.</summary>
    internal void HoldLine(string name, Action drain)
    {
        var connector = SequentialOf(name, "REPORT");
        if (connector.HeldLineDrain is { } previous && !ReferenceEquals(previous, drain))
        {
            connector.HeldLineDrain = null;
            previous();
        }
        connector.HeldLineDrain = drain;
    }

    /// <summary>Does the print device of the connector of <paramref name="name"/> stand on a line that has been
    /// presented and not travelled past (<see cref="SequentialConnector.DeviceOnOpenLine"/>)?</summary>
    internal bool DeviceOnOpenLine(string name) => SequentialOf(name, "REPORT").DeviceOnOpenLine;

    /// <summary>The paged store the keyed connector of <paramref name="name"/> is attached to, or null
    /// (<see cref="KeyedConnector.PagedStore"/>; the seam of DESIGN-runtime-library.md 2.2.1.11's witnesses).</summary>
    internal PagedFile? PagedStoreOf(string name) =>
        _files.TryGetValue(name, out var c) && c is KeyedConnector k ? k.PagedStore : null;

    /// <summary>The keyed connector <paramref name="name"/>'s count of retakes that lost the store's adoption holding record locks
    /// (<see cref="KeyedConnector.RetakesThatLostTheAdoptionHoldingLocks"/>; the witness seam).</summary>
    internal int RetakesThatLostTheAdoptionOf(string name) =>
        _files.TryGetValue(name, out var c) && c is KeyedConnector k ? k.RetakesThatLostTheAdoptionHoldingLocks : 0;

    /// <summary>The sequential connector a sequential-surface entry acts on: an unregistered name and a keyed
    /// connector are both compiler defects (the binder routes keyed files to the keyed entries), so both are
    /// LOUD — the old <c>TryGetValue</c> guard wrote nothing and reported nothing.</summary>
    private SequentialConnector SequentialOf(string name, string verb) =>
        Require(name) as SequentialConnector ?? throw MisroutedVerb(verb, name, Require(name));

    /// <summary>
    /// ISO §2023:12.4.5.3 GR3, reached from §2023:14.9.27.4 GR26 — THE ONE PLACE a statement establishes the connector's
    /// association with a physical file, with EXACTLY ONE caller — <see cref="OpenCore"/>, the single OPEN dispatch
    /// that <see cref="Open"/>, <see cref="OpenTape"/>, <see cref="OpenShared"/> and the emitted SORT/MERGE
    /// implicit opens (§2023:14.9.40.4 GR12a/GR15a, §2023:14.9.24.4 GR7a) all funnel through. <see cref="DeleteFile"/> does NOT
    /// associate: §2023:12.4.5.3 GR3's list of associating statements is closed (OPEN, SORT, MERGE), so it reads the
    /// standing association and takes §2023:14.9.10.4 GR14's '05' when there is none. Returns false when the association
    /// could not be made: the connector then carries the
    /// §2023:9.1.13.6 GR2 '31' status and the statement does NOT proceed — GR3's closing sentence, "the OPEN, SORT, or
    /// MERGE statement is unsuccessful".
    /// <para>An unregistered name falls through to the caller's own <see cref="Require"/>, which reports the compiler
    /// defect loudly; this method never invents a status for one.</para>
    /// <para>⛔ The specification is the STATEMENT'S argument, rendered by the emitter from the file control entry of
    /// the runtime element executing this OPEN — never connector state. GR3 a) and b) both name that element, and one
    /// file connector can be described by several of them (§2023:13.18.22.4 GR4 a: an EXTERNAL file connector is ONE object
    /// per run unit); a connector-held source answered with whichever element installed it last.</para>
    /// </summary>
    private bool Associate(string name, string assign, bool assignDynamic)
    {
        if (!_files.TryGetValue(name, out var c)) return true;
        if (c.Associate(assign, assignDynamic) is { } failed)
        {
            c.SetStatus(failed);   // '31' — the status assignment is also the §2023:15.28.4 RV2a access record
            return false;
        }
        // ⛔ WHAT THE CLOSE KEPT BELONGS TO THE PHYSICAL FILE IT WAS KEPT ON (§2023:9.1.15, §2023:14.9.7.4 GR4): the
        // association has just moved to ANOTHER one, so the OPEN about to run is an ordinary OPEN of that file - it adopts neither
        // the old file's handle nor its store - while the old file's transaction, record locks and file lock stay the COMMIT's and
        // the ROLLBACK's, as a replaced connector's do (TransactionCoordinator.Retire).
        if (c is KeyedConnector { KeptIsOfAnotherPath: true }) Transactions.Retire(name, c);
        return true;
    }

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
    public void SetRelativeKey(string name, long rrn)
    {
        // A RELATIVE KEY is staged only for a relative connector the binder resolved; a miss is a compiler defect
        // and a dropped key would make the next keyed verb act on the PREVIOUS record number.
        if (Require(name) is RelativeConnector r) r.SetPendingKey(rrn);
        else throw MisroutedVerb("RELATIVE KEY staging", name, Require(name));
    }

    /// <summary>The RRN last made available/released — the §2023:14.9.30.4 GR25 / §2023:14.9.51.4 GR29a MOVE-back source.</summary>
    public long RelativeSlot(string name) =>
        _files.TryGetValue(name, out var c) && c is RelativeConnector r ? r.LastSlot : 0;

    /// <summary>⛔ A READ whose record has just landed in the record area and whose OCCURS DEPENDING ON item then
    /// makes it too long is unsuccessful with '34' (§2023:9.1.13.6 item 4 b): <i>"A READ statement is unsuccessfully
    /// executed because the records are variable in length because of an OCCURS DEPENDING ON clause in the record
    /// in the associated record description entry and the associated DEPENDING ON item contains a value that makes
    /// the number of bytes in the record exceed the value specified or implied by the file description
    /// entry"</i>. The connector cannot see the record's layout — the generated READ evaluates the
    /// predicate where the record description is known and reports the outcome here, so the ONE I-O status
    /// assignment path assigns it (and, the connector being open, starts the permanent error of §2023:9.1.13.1).
    /// It is an unsuccessful READ, so §2023:14.9.30.4 GR18's "no valid record position" applies.
    /// Returns the status.</summary>
    public string ReadExceedsRecordMaximum(string name)
    {
        var c = Require(name);
        // The governed READ already ran its record-lock actions (GR11 b)/c)/d) — they speak of the SUCCESSFUL execution)
        // before the verdict was known; an unsuccessful READ acquires none (the pre-flight denials above say the same),
        // so the record's lock goes back to what this READ FOUND — released when the READ took it, KEPT when an earlier
        // READ WITH LOCK took it under multiple record locking (§2023:14.9.30.4 GR11b)/GR9: another connector's READ of it
        // must still answer '51'), and re-taken when GR11 b)'s NO LOCK release had given it up.
        if (c.RecordLockHeldBeforeRead is { } held && c.LastReadRecordId is { Length: > 0 } lockedId)
        {
            var st = PhysicalOf(c);
            if (held) st.Locks.Acquire(name, lockedId, c);
            else st.Locks.Release(name, lockedId);
        }
        c.ApplyUnsuccessfulReadPosition();
        c.SetStatus(FileStatusCode.PermanentBoundary);
        return FileStatusCode.PermanentBoundary;
    }

    /// <summary>START on a relative file (§2023:14.9.41.4 GR8–GR12) — a numeric RRN comparison.</summary>
    public string StartRelative(string name, string op, long rrn)
    {
        var c = Require(name);
        using var statement = c.BeginStatement();   // START selects from the file as it is now
        return c is RelativeConnector r ? r.Start(op, rrn) : throw MisroutedVerb("START (relative)", name, c);
    }

    /// <summary>START on an indexed file (§2023:14.9.41.4 GR13–GR17) — a leftmost-length partial-key comparison whose
    /// search key is sliced out of <paramref name="keyedRecordImage"/>, the RECORD AREA (GR17 a),
    /// exactly as the random READ's and DELETE's key values are.</summary>
    public string StartIndexed(string name, int keyIndex, string op, string keyedRecordImage, StartKeyLength length,
        RecordExtents? areaExtents = null)
    {
        var c = Require(name);
        using var statement = c.BeginStatement();   // START selects from the file as it is now
        return c is IndexedConnector ix ? ix.Start(keyIndex, op, keyedRecordImage, length, areaExtents)
            : throw MisroutedVerb("START (indexed)", name, c);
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
    /// file-sharing conflict, see <see cref="ExhaustionStatus"/> — while another run unit's handle can be released,
    /// and RETRY FOREVER waits for it); an ABSENT physical file is
    /// a SUCCESSFUL completion, status '05' (GR14); insufficient authority → '37' (GR16) — ONE polymorphic body
    /// over <see cref="FileConnector"/> for all three organizations.</summary>
    public string DeleteFile(string name, bool overridden = false) =>
        DeleteFile(name, FileRetryKind.None, 0, overridden);

    /// <summary>DELETE FILE with a RETRY phrase (§2023:14.9.10.4 GR15 / §2023:14.7.9) and the GR18 OVERRIDE flag.</summary>
    public string DeleteFile(string name, FileRetryKind retryKind, long retryAmount, bool overridden = false)
    {
        var c = Require(name);
        // (a DELETE FILE accesses the connector — FUNCTION EXCEPTION-FILE r2a, §2023:15.28.4 — recorded by the status
        // assignment below, the ONE access-recording path)
        // §2023:14.9.10.4 GR14 — "If the file associated with file-name-1 is not present, the execution of the DELETE FILE
        // statement is successful and the I-O status value in the file connector referenced by file-name-1 is set to
        // '05'." A bare `ASSIGN USING data-name-1` connector has NO associated file until one runs: §2023:12.4.5.3 GR3
        // establishes the association at an OPEN, SORT or MERGE and at no other statement, so before the first of
        // those there is no physical file for this statement to find, and GR14 is its own answer. ⛔ The alternative
        // — re-resolving data-name-1 here — would be an implementor EXTENSION to GR3's closed list of associating
        // statements, on the one verb where guessing wrong DESTROYS DATA, and would delete
        // the registration-default `<file-name>.txt` the program never named. GR13's '41' is not skipped by
        // ordering: an unassociated connector cannot be open, because Open associates before it opens.
        if (c.HostPath.Length == 0) { c.SetStatus(FileStatusCode.OptionalFileNotFound); return FileStatusCode.OptionalFileNotFound; }
        string status;
        // '41' GR13 — but a permanent error in effect on the open connector (§2023:9.1.13.1) answers first.
        if (c.Modes.Transition(FileOperation.DeleteFile) is { } alreadyOpen) status = c.PermanentErrorInEffect ?? alreadyOpen;
        else if (ValidateFixedFileAttributes(c, overridden) is { } conflict)
            status = conflict;                                             // '39' GR18 — see the method
        else if (c.CommitControlled)
            status = DeleteCovered(name, c, retryKind, retryAmount);   // under commit control: the capture (2.2.2.9, 2.2.2.14)
        // §2023:9.1.13.9 GR2 asks about EVERY other file connector: this run unit's are the registry's to see, and
        // another run unit's only the host's (asked before the delete, because a Unix unlink
        // succeeds over an open file). Inside the retry loop, because another run unit CAN close mid-loop — and
        // each attempt says which holder refused it, since only one outside the run unit can.
        // ⛔ ASKED ONLY AFTER GR13: the host probe cannot tell THIS connector's own handle from a foreign one, so
        // for an open connector it would report an outside holder that never lets go, and RETRY FOREVER would
        // wait for ever on a statement GR13 has already answered '41'.
        // ⛔ THE ENTRY STEP RUNS AT EVERY DELETE FILE (DESIGN-runtime-library.md 2.2.2.8): a dead run
        // unit's transaction on the file is settled first — a creation of its removed, a capture of its restored — so the file
        // this statement deletes is the one the last COMMIT left, and no later settle brings back a file this statement deleted;
        // a live one holds the file against a DELETE FILE ('62', §2023:9.1.13.9 GR2)), this run unit's own (through a connector no APPLY
        // COMMIT names) a holder no RETRY wait releases.
        else if (RetryLoop(() =>
                     OpenByAnotherConnector(name, c) ? RetryAttempt.InRunUnit(FileStatusCode.DeleteFileSharing)
                     : JournalHoldsAgainstDelete(c) is { } journaled ? journaled
                     : HostFile.IsHeldByAnother(c.HostPath) ? DeleteFileHeld(name, c)
                     : RetryAttempt.InRunUnit(FileStatusCode.Success), retryKind, retryAmount) is var sharing
                 && sharing != FileStatusCode.Success)
            status = sharing;   // '62' GR15/§2023:9.1.13.9 GR2 — the file is not deleted
        // GR14's '05' is only for a file that is ABSENT, and GR16's '37' is for one that is there but refused —
        // so the presence question has THREE answers, and it is asked through the ONE shared probe
        // (HostFile.Probe): File.Exists swallows every access error and answers false, classifying a
        // PRESENT-but-unobservable file as gone. This statement's twin — the OPEN presence decision in all
        // three connectors — asks the same shared probe;
        // the DELETE FILE arm does too, so the rule is written down only once.
        else
            switch (HostFile.Probe(c.HostPath))
            {
                case FilePresence.Absent:
                    status = FileStatusCode.OptionalFileNotFound;   // '05' GR14 — a SUCCESSFUL completion
                    break;
                case FilePresence.Unauthorized:
                    status = FileStatusCode.PermissionDenied;       // '37' GR16
                    break;
                default:
                    // Present at the probe. The catches remain: the file can still vanish or be locked down
                    // between the probe and the delete, and File.Delete has its own refusal (a read-only file,
                    // a write-protected medium) that no presence probe can see.
                    try
                    {
                        File.Delete(c.HostPath);
                        status = FileStatusCode.Success;
                    }
                    catch (FileNotFoundException) { status = FileStatusCode.OptionalFileNotFound; }      // '05' GR14
                    catch (DirectoryNotFoundException) { status = FileStatusCode.OptionalFileNotFound; } // '05' GR14
                    catch (UnauthorizedAccessException) { status = FileStatusCode.PermissionDenied; }    // '37' GR16
                    catch (IOException ex) { status = HostFaultStatus.DeleteFileStatus(ex); }         // '37' GR17 / '30'
                    break;
            }
        // ⛔ NOTHING ELSE IS DELETED, and the absence is the design (kb/Work PB802). A physical file's §2023:9.1.6
        // fixed file attributes live IN THE FILE — RecordFraming's store header for a keyed file, nothing at all
        // for a sequential one — so destroying the file destroys them, and there is no second artifact that
        // could outlive it and be compared (§2023:14.9.27.4 GR10) against a DIFFERENT file later created at the same
        // path. Under the catalog sidecar this line had to delete a second file across the whole SUCCESS FAMILY
        // (GR14's '05' included, since a stale catalog beside an already-absent file is the same defect by
        // another route); with no sidecar the question does not arise.
        c.SetStatus(status);
        return status;
    }

    /// <summary>The entry step of a DELETE FILE through a connector no APPLY COMMIT names (2.2.2.8): dead transactions on the file
    /// settled, then a live one's holding answered — '37' (GR16) where the lock directory cannot be listed, '62' (GR15) for any live
    /// transaction, which no RETRY wait releases when it is this run unit's own; null when none lives.</summary>
    private RetryAttempt? JournalHoldsAgainstDelete(FileConnector c)
    {
        SequentialJournal.Holdings holdings;
        // A settle the medium refuses leaves the dead transaction for the next entry: the statement's permanent error ('30').
        try { holdings = SequentialJournal.Enter(Medium, c.HostPath, null, null); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return RetryAttempt.InRunUnit(FileStatusCode.PermanentError); }
        if (holdings.Unlistable) return RetryAttempt.InRunUnit(FileStatusCode.PermissionDenied);
        if (!holdings.Any) return null;
        int? own = Transactions.Sequential.Of(c.HostPath)?.Id;
        return holdings.Live.All(h => h.Id == own)
            ? RetryAttempt.InRunUnit(FileStatusCode.DeleteFileSharing)
            : RetryAttempt.OutsideRunUnit(FileStatusCode.DeleteFileSharing);
    }

    /// <summary>⛔ DELETE FILE OF A FILE UNDER COMMIT CONTROL, OF EITHER ORGANIZATION (DESIGN-runtime-library.md 2.2.2.9, 2.2.2.14).
    /// The NOTE under §2023:14.9.10.4 GR15: <i>"Such files can still be deleted, however if they are, then in the event of a rollback
    /// they will be restored to the state they were in at the last commit or, if none, the start of the run unit"</i> — and
    /// GR15's conflict is a file <i>"locked by another file connector"</i>, which the connector's own kept handle is not. Under
    /// the entry mutex: the entry step, then GR15's sharing conflict ('62', §2023:9.1.13.9 GR2, re-attempted under a RETRY phrase) —
    /// another live transaction on the file (it holds the file: a DELETE FILE needs no other transaction at all, 2.2.2.8),
    /// another connector of this run unit, or another handle than the connector's own kept one; then GR14's '05' for an
    /// absent file; then the transaction begun if none stands and the file CAPTURED in its base phase (R4), the kept file lock
    /// suspended, the file removed and its directory synced. The mutex is held from the successful test to the removal and given
    /// back between RETRY attempts, so the transaction it waits for can roll back meanwhile. The kept handle is given back for
    /// the probe of each attempt (<see cref="FileConnector.GiveBackForRemoval"/>) and TAKEN BACK by every attempt and every step
    /// that does not remove the file, with the file lock : an unsuccessful DELETE FILE leaves the file and the
    /// run unit's transaction on it as the CLOSE left them.
    /// <para>A RELATIVE or INDEXED file is captured the same way (2.2.2.14): its keyed transaction lives in the file's own pages,
    /// so the before file holds it as it stood, and a ROLLBACK restores the file and rolls it back there
    /// (<see cref="TransactionCoordinator.Rollback"/>); the kept handle goes first, the transaction's liveness byte with it, and the transaction ends
    /// with the removal (<see cref="FileConnector.GiveBackForRemoval"/> over <c>KeyedConnector.KeptGiveBack</c>).</para></summary>
    private string DeleteCovered(string name, FileConnector covered, FileRetryKind retryKind, long retryAmount)
    {
        string path = Path.GetFullPath(covered.HostPath);
        RegionLocks? mutex = null;
        KeptHandleGiveBack? givenBack = null;
        try
        {
            string sharing = RetryLoop(() =>
            {
                mutex = Transactions.Sequential.HoldEntryMutex(path);
                var holdings = SequentialJournal.Enter(Medium, path, Transactions.Sequential.Of(path)?.Id, mutex);
                RetryAttempt attempt;
                if (holdings.Unlistable) attempt = RetryAttempt.InRunUnit(FileStatusCode.PermissionDenied);   // '37' GR16: no authority to read the lock directory
                else if (holdings.RefusesOpen(exclusive: true) is not null) attempt = RetryAttempt.OutsideRunUnit(FileStatusCode.DeleteFileSharing);
                else if (OpenByAnotherConnector(name, covered)) attempt = RetryAttempt.InRunUnit(FileStatusCode.DeleteFileSharing);
                else
                {
                    // The kept handle goes first: its own share mode refuses the host's probe, and a Windows handle not opened for
                    // deletion blocks the removal. Every attempt that does not remove the file takes it back.
                    givenBack = covered.GiveBackForRemoval();
                    attempt = covered.HeldByAnotherAtDelete() ? DeleteFileHeld(name, covered) : RetryAttempt.InRunUnit(FileStatusCode.Success);
                }
                if (attempt.Status != FileStatusCode.Success)
                {
                    try { givenBack?.Dispose(); }   // under the mutex, so the RETRY wait finds the kept state whole
                    finally
                    {
                        givenBack = null;
                        mutex.Dispose();
                        mutex = null;
                    }
                }
                return attempt;
            }, retryKind, retryAmount);
            if (sharing != FileStatusCode.Success) return sharing;   // '62' GR15 — the file is not deleted
            switch (HostFile.Probe(path))
            {
                case FilePresence.Absent: return FileStatusCode.OptionalFileNotFound;   // '05' GR14 — nothing to capture
                case FilePresence.Unauthorized: return FileStatusCode.PermissionDenied;   // '37' GR16
            }
            var journal = Transactions.Sequential.Of(path)
                ?? Transactions.Sequential.Begin(path, SequentialJournal.StartState.Present, ofKeyedFile: covered is KeyedConnector);
            givenBack?.SuspendFileLock();   // a column published through a handle on the file blocks the removal; the journal's holding is the lock now
            if (!journal.Replaced)
                using (var copy = Medium.OpenAuxiliary(path, FileMode.Open, FileAccess.Read))
                    journal.Capture(SequentialJournal.CaptureVerb.DeleteFile, copy);
            Medium.DeleteFile(path);
            givenBack?.Removed();
            Medium.SyncDirectory(Path.GetDirectoryName(path)!);
            return FileStatusCode.Success;
        }
        catch (UnauthorizedAccessException) { return FileStatusCode.PermissionDenied; }   // '37' GR16
        catch (IOException ex) { return HostFaultStatus.DeleteFileStatus(ex); }          // '37' GR17 / '30'
        finally
        {
            // An unsuccessful DELETE FILE leaves the file and the run unit's transaction on it as the CLOSE left them:
            // what was given back is taken back, under the entry mutex.
            try { givenBack?.Dispose(); }
            finally { mutex?.Dispose(); }
        }
    }

    /// <summary>§2023:14.9.10.4 GR18 — the fixed-file-attribute match a DELETE FILE performs when the OVERRIDE phrase
    /// is NOT specified. Returns the attribute-conflict status ('39') or null when there is no conflict.
    /// <para>⛔ THIS IS THE ONE PLACE THE §2023:14.9.10.4 GR19 VALIDATED SET IS DEFINED, and today that set is EMPTY,
    /// uniformly and by design — the owner determination recorded as the Annex A.1 item 50 row in
    /// docs/CONFORMANCE.md §7 (kb/Work PB192). GR19 obliges the implementor to DEFINE which fixed-file attributes
    /// are validated; it nowhere requires the set to be non-empty, so an empty definition discharges it. With
    /// nothing validated there is nothing to mismatch, so '39' is unreachable from DELETE FILE BY DEFINITION
    /// rather than by omission, and this method returns null on both arms.</para>
    /// <para>The <paramref name="overridden"/> arm is therefore not dead code and must not be "simplified" away:
    /// GR18's second sentence ("If the OVERRIDE phrase is specified, the file attributes are not checked") is a
    /// guarantee the program is entitled to, and carrying it here is what makes a future NON-EMPTY set — the
    /// OPEN statement's own set is non-empty and reads the physical file's format (kb/Work PB802) — a
    /// change to ONE method instead of a silent behaviour change for every program that wrote OVERRIDE to opt
    /// out. A non-empty set plugs in below the guard, and nowhere else.</para></summary>
    private static string? ValidateFixedFileAttributes(FileConnector c, bool overridden)
    {
        if (overridden) return null;   // GR18 — "the file attributes are not checked"
        _ = c;                         // the GR19 validated set is empty (A.1 item 50): nothing to compare
        return null;
    }

    /// <summary>True when a file connector OTHER than <paramref name="name"/> currently has open the physical file that
    /// <paramref name="target"/>'s path names now (§2023:9.1.13.9 GR2 — the DELETE FILE sharing conflict is defined over "another
    /// file connector" plainly, so a non-sharing-registered open connector counts too). ⛔ THE PHYSICAL FILE, NOT THE PATH:
    /// a connector open on a file since removed or renamed away outside the run unit is open on ANOTHER
    /// file than the one the path names, and refuses nobody's DELETE FILE of it. Every successful OPEN is in its file's state
    /// (<see cref="PhysicalFileTable.State.Open"/>) until its CLOSE, so the file's state answers.</summary>
    private bool OpenByAnotherConnector(string name, FileConnector target)
    {
        var file = _physical.For(target.HostPath, HostFile.IdentityAt(target.HostPath));
        foreach (var other in file.Open.Keys)
            if (!CobolNames.Same(other, name)) return true;
        return false;
    }

    // ── COBOL-2002 file sharing / record locking (ISO §2023:9.1.15/§2023:9.1.16/§2023:14.9.27/§2023:14.9.47/§2023:14.7.9) ─────────────
    // Design D1: the 51/52/61 statuses are defined over "another file connector" (§2023:9.1.13.9) — two SELECTs bound
    // to one resolved host path are two distinct connectors over one physical file within one run unit, so the
    // machinery is REAL. A conflict held by a connector of THIS run unit cannot clear while the statement runs, so
    // an exhausted retry lands on the conflict's OWN §2023:9.1.13 status, never a manufactured one; a conflict held
    // OUTSIDE the run unit (the host's refusal) can clear, and RetryLoop waits for it.
    // See D8 in docs/FILES_DESIGN.md, RetryAttempt and ExhaustionStatus.

    /// <summary>⛔ THE ONE PLACE WiseOwl COBOL'S IMPLEMENTOR-DEFAULT SHARING MODE IS NAMED (ISO §2023:9.1.15:
    /// <i>"If no specification is made in either location, the implementor defines the sharing mode in which the
    /// file is opened; the implementor-defined sharing mode may be one of the modes specified in this Working
    /// Draft International Standard or may be a mode completely specified by the implementor."</i>; §2023:14.9.27.4
    /// GR23 sends the OPEN with neither a SHARING phrase nor a SHARING clause to the same implementor choice).
    /// <para>The determination (Annex A.1 items 77 and 131, <c>docs/CONFORMANCE.md</c> DOC-A.1-77 / DOC-A.1-131):
    /// the default is <b>a function of the open mode</b> and is always one of §2023:9.1.15's own three
    /// modes — <c>OPEN INPUT</c> establishes SHARING WITH READ ONLY and <c>OPEN OUTPUT</c>, <c>I-O</c> and
    /// <c>EXTEND</c> establish SHARING WITH NO OTHER. It is GnuCOBOL's posture (a file opened for input takes a
    /// shared lock, every other mode an exclusive one; CLAUDE.md rule 1 takes it because ISO leaves the choice to
    /// the implementor). Because it is a real mode, every arbitration is the plain <see cref="Table19"/> lookup:
    /// there is no undetermined side and no quantifier.</para>
    /// <para>⛔ DO NOT hard-code a mode at a call site instead. Hard-coding a mode at a call site splits one determination into three arms: a LOCK-MODE-only SELECT
    /// registered as ALL OTHER by the emitter, a RETRY-phrase-only OPEN registered as ALL OTHER here,
    /// and a clause-less file not registered at all — two of the three arms would
    /// silently answer it. The default is applied at ONE read, <see cref="SharedOpenAttempt"/>,
    /// where the OPEN statement's mode is known.</para>
    /// <para>⛔ THE DEFAULT IS A FUNCTION OF THE EDITION TOO
    /// (docs/CONFORMANCE.md DOC-A.1-77): the file sharing facility is a COBOL-2002 module
    /// (<see cref="DialectBehavior.FileSharingFacility"/>), so for a program compiled for <paramref name="edition"/>
    /// <c>85</c> the mode is the one that restricts no OTHER RUN UNIT: <see cref="FileSharing.AllOther"/>, whose file lock
    /// (<see cref="FileLockPosture.OfSharingMode"/>, <see cref="FileShare.ReadWrite"/>) refuses no host handle. It stands for
    /// that and nothing more: within the run unit 1985 keys its status 41 to the physical file (§1985:VII.1.3.5, §1985:II.2), so
    /// <see cref="SharedOpenAttempt"/> refuses a second connector's OPEN of an open physical file with '41' before any mode is
    /// asked, and Table 19 is not asked at that edition (<see cref="FileConnector.SharingFacilityInEffect"/>).</para></summary>
    public static FileSharing ImplementorDefaultSharing(FileOpenMode mode, int edition) =>
        !DialectBehaviors.IsActive(DialectBehavior.FileSharingFacility, edition) ? FileSharing.AllOther
        : mode == FileOpenMode.Input ? FileSharing.ReadOnly : FileSharing.NoOther;

    /// <summary>⛔ THE ONE READER of the opt-in posture map, and therefore the ONE place a connector that never
    /// opted in is given the §2023:12.4.5.9.4 GR1b.2 default rather than a different code path. Every governed
    /// record verb starts here. It is not a <c>TryGetValue</c> whose MISS returns the ungoverned body, which would
    /// let a connector with no LOCK MODE clause read, rewrite and DELETE a record another
    /// connector held locked, answering '00' where §2023:9.1.16 makes the record inaccessible — the same
    /// opt-in-overlay shape OPEN avoids, one layer down.</summary>
    internal ConnectorShare ShareOf(string name) =>
        _connectorShares.TryGetValue(name, out var meta) ? meta : ConnectorShare.ImplementorDefault;

    /// <summary>Register a SELECTed file's declared SHARING / LOCK MODE (emitted right after registration, only
    /// for a file that carries either clause). <paramref name="sharing"/> is null for a file with a LOCK MODE
    /// clause and no SHARING clause: the file control entry then specifies no sharing and the OPEN's mode
    /// gives the connector its <see cref="ImplementorDefaultSharing"/>. This is the RECORD-LOCKING
    /// posture only; every connector, registered here or not, is arbitrated against Table 19 by
    /// <see cref="SharedOpenAttempt"/>.</summary>
    public void RegisterSharing(string name, FileSharing? sharing, FileLockMode lockMode, bool multiple) =>
        // ⛔ THE POSTURE IS RECORDED HERE AND DERIVED AT THE OPEN, never written to the connector here as well.
        // A registration that ran before its connector existed would otherwise leave this map and the connector
        // disagreeing silently, so `SharedOpenAttempt` reads everything it needs off this map immediately before
        // `c.Open(mode)`, which is the ONLY caller of it (the write-ordinal seeding rides the
        // same read, so a second answer would only drift).
        // ⛔ AND WHAT IT RECORDS IS NOT THE HOST HANDLE'S SHARE MODE. The boolean this method
        // would set — "did this SELECT write a SHARING or LOCK MODE clause?" — would be spent on §2023:9.1.15's OTHER
        // audience as well, the file lock against other RUN UNITS, and answer it backwards. That share mode is
        // DERIVED, by `FileLockPosture` from the arbitrated sharing mode and the connectors Table 19 has
        // already admitted, and handed down as `FileConnector.HostShare`; this map's record-locking posture is
        // one of its inputs and never its author.
        _connectorShares[name] = new ConnectorShare(sharing, lockMode, multiple);

    // ── APPLY COMMIT, COMMIT and ROLLBACK (DESIGN-runtime-library.md 2.2.1.10) ─────────────────────

    /// <summary>⛔ PUT A KEYED FILE CONNECTOR UNDER COMMIT CONTROL — the activation of a runtime element whose APPLY COMMIT
    /// clause names it (§2023:12.4.6.3.4). §2023:9.1.16: <i>"For files subject to commit and
    /// rollback the LOCK clause and the UNLOCK statement shall not be specified and instead an implicit LOCK MODE IS
    /// AUTOMATIC WITH LOCK ON MULTIPLE RECORDS is applied automatically."</i> — so the connector's record-locking posture
    /// is that one, keeping the file control entry's SHARING (a READ then locks its record in the region, §2023:12.4.5.9.4 GR4);
    /// and its WRITE, REWRITE and DELETE keep the record's before-image and HOLD the record (and every unique key value the
    /// change frees) in the run unit's transaction on the physical file (<see cref="KeyedConnector.CommitControlled"/>).
    /// Its OPEN sets nothing in the file: commit control is a transaction in the TRANSACTIONS tree, not a property of the
    /// file. A SEQUENTIAL connector's changes are its run unit's transaction journal (2.2.2), and its posture
    /// with no SHARING clause is <c>SHARING WITH NO OTHER</c> for every open mode, INPUT included (2.2.2.4: the implementor's,
    /// §2023:9.1.15 — the one handle serves every mode of the transaction, and only the stricter default serves OUTPUT).</summary>
    public void RegisterCommitControl(string name)
    {
        var c = Require(name);
        _shareBeforeCommitControl.TryAdd(name, _connectorShares.TryGetValue(name, out var declared) ? declared : null);
        var share = ShareOf(name) with { LockMode = FileLockMode.Automatic, Multiple = true };
        if (c is not (KeyedConnector or SequentialConnector)) throw MisroutedVerb("APPLY COMMIT", name, c);
        // The state a ROLLBACK before the next COMMIT restores is the connector's at the activation; a connector another active
        // clause names (an EXTERNAL file, §2023:12.4.6.3.4 GR2) keeps the one it has.
        if (!c.CommitControlled) c.NoteCommitted(IsClosedWithLock(name));
        c.CommitControlled = true;
        if (c is SequentialConnector) share = share with { Sharing = share.Sharing ?? FileSharing.NoOther };
        _connectorShares[name] = share;
    }

    /// <summary>The file control entry's own record-locking posture of each connector put under commit control
    /// (<see cref="RegisterCommitControl"/>), which <see cref="ReleaseCommitControl"/> puts back; null when the entry
    /// declared none (<see cref="ConnectorShare.ImplementorDefault"/>).</summary>
    private readonly Dictionary<string, ConnectorShare?> _shareBeforeCommitControl = new(CobolNames.Comparer);

    /// <summary>⛔ TAKE A FILE CONNECTOR OUT OF COMMIT CONTROL — the inverse of <see cref="RegisterCommitControl"/>, run when
    /// the last APPLY COMMIT clause naming it is DEACTIVATED (<see cref="TransactionControl"/>): §2023:14.9.7.4
    /// GR3, <i>"The COMMIT statement also deactivates any APPLY COMMIT clauses in exited initial programs and canceled
    /// runtime elements"</i>, and §2023:14.9.36.4 GR6 for the ROLLBACK. From then on the file is not "specified in" an
    /// active clause, so its changes are not the next ROLLBACK's (§2023:14.9.36.4 GR3: <i>"All files and data-items
    /// referenced in active APPLY COMMIT clauses are restored"</i>), §2023:14.6.13.1.3 GR8 does not apply to it, and
    /// §2023:9.1.16's implicit AUTOMATIC posture gives way to the file control entry's own. The COMMIT or ROLLBACK that
    /// deactivates the clause has already ended the file's transaction and given back what its CLOSE kept; a transaction
    /// whose rollback the medium refused stays owed, found by its open transaction id and not by this flag
    /// (<see cref="TransactionCoordinator"/>).</summary>
    internal void ReleaseCommitControl(string name)
    {
        if (_files.TryGetValue(name, out var c))
        {
            c.CommitControlled = false;
            c.ForgetCommitted();
        }
        if (!_shareBeforeCommitControl.Remove(name, out var declared)) return;
        if (declared is { } share) _connectorShares[name] = share;
        else _connectorShares.Remove(name);
    }

    /// <summary>The runtime element instance that described <paramref name="name"/> has ended (<see cref="TransactionControl.Retire"/>). Its
    /// internal file connector ended with it (§2023:14.9.5.4 GR3, GR9), so there is no open state for a ROLLBACK to restore. An external
    /// one is the run unit's (§2023:13.18.22.4 GR4a) and keeps its own.</summary>
    internal void EndWithItsElement(string name)
    {
        if (!FileRegistryKey.IsExternal(name) && _files.TryGetValue(name, out var c)) c.ForgetCommitted();
    }

    /// <summary>The OPENs of the run unit that were successful, in order (<see cref="FileConnector.OpenNumber"/>).</summary>
    private long _opens;

    /// <summary>Whether a CLOSE WITH LOCK has locked the connector (<see cref="CloseWithLock"/>). COBOL 2023 has commit control and no WITH LOCK
    /// phrase, so under commit control only an element of the run unit compiled for an earlier edition closes a file so: one that
    /// describes the same external file.</summary>
    internal bool IsClosedWithLock(string name) => _locked.Contains(name);

    /// <summary>Put the CLOSE WITH LOCK state of <paramref name="name"/> back to what it was at the last COMMIT: the ROLLBACK undoes the CLOSE
    /// that set it (§2023:14.9.36.4 GR3).</summary>
    internal void RestoreCloseLock(string name, bool closedWithLock)
    {
        if (closedWithLock) _locked.Add(name);
        else _locked.Remove(name);
    }

    /// <summary>⛔ MAKE THE OPEN THAT STOOD AT THE LAST COMMIT AGAIN, for a ROLLBACK (§2023:14.9.36.4 GR3; DESIGN-runtime-library.md 2.2.2.7): the
    /// physical file, the sharing mode and the open mode it had, through the one OPEN arbitration
    /// (<see cref="SharedOpenAttempt"/>), so its file lock is established and refused as any OPEN's is. No statement phrase is
    /// evaluated again. A file open OUTPUT is opened as EXTEND opens it, for an OUTPUT opening would replace the committed records;
    /// a file open in either mode is in one column of Table 19. A file that was there and is gone (removed outside the run unit) is '35',
    /// and an OPTIONAL one is not created. The status is the connector's; the file is open when it is successful.</summary>
    internal void OpenAsCommitted(string name, FileConnector c, CommittedOpen open)
    {
        c.AssociateAsCommitted(open);
        if (c is KeyedConnector { KeptIsOfAnotherPath: true }) Transactions.Retire(name, c);
        if (!open.NotPresent && HostFile.Probe(open.HostPath) is FilePresence.Absent)
        {
            c.SetStatus(FileStatusCode.FileNotFound);
            return;
        }
        NoteOwing();
        _ = SharedOpenAttempt(name, open.Mode is FileOpenMode.Output ? FileOpenMode.Extend : open.Mode, open.Sharing, page: null);
        if (!c.Modes.IsOpen) return;
        c.ResumeAsCommitted(open);
        if (c.Physical is { } st) st.Open[name] = (open.Sharing, open.Mode);
    }

    /// <summary>Whether <paramref name="name"/>'s connector is under commit control — "a file subject to an active APPLY
    /// COMMIT clause" (§2023:14.6.13.1.3 GR8, <see cref="TransactionControl.RollbackOnFatal"/>).</summary>
    internal bool IsCommitControlled(string name) =>
        _files.TryGetValue(name, out var c) && c.CommitControlled;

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

    /// <summary>Declare a SELECTed file's record area NATIONAL (§2023:14.9.30.4 GR15; emitted right after
    /// registration, only for a file whose record area is of category national). It changes the
    /// short-record pad from the alphanumeric space to the national one.</summary>
    public void RegisterNationalArea(string name)
    {
        if (_files.TryGetValue(name, out var c)) c.Area.National = true;
    }

    /// <summary>Declare that the file's RECORD clause has a DEPENDING phrase (§2023:14.9.51.4 GR21/GR22; emitted right after
    /// registration, only for such a file): its line sequential records are written at data-name-1's
    /// length, so the connector never trims their trailing spaces.</summary>
    public void RegisterRecordLengthFromDepending(string name)
    {
        if (_files.TryGetValue(name, out var c)) c.Area.LengthFromDepending = true;
    }

    /// <summary>Declare the file's RESERVE clause (ISO §2023:12.4.5.14.3 GR1: <i>"If the RESERVE clause is specified, the
    /// number of input-output areas allocated is equal to the value of integer-1"</i>; emitted right after
    /// registration, only for a file control entry that writes the clause). The compiler has
    /// already refused an integer-1 above <see cref="IoAreaSizing.MaxInputOutputAreas"/> (COBOL2897), so a value out
    /// of range here is a broken caller, not a program's error.</summary>
    public void RegisterReserve(string name, int areas)
    {
        ArgumentOutOfRangeException.ThrowIfLessThan(areas, 1);
        ArgumentOutOfRangeException.ThrowIfGreaterThan(areas, IoAreaSizing.MaxInputOutputAreas);
        if (_files.TryGetValue(name, out var c)) c.InputOutputAreas = areas;
    }

    /// <summary>Declare the file's X3.23-1985 RERUN clause of the integer-1 RECORDS form (§1985:VII.2.12.4 GR2 d: the rerun
    /// information is written on the device of implementor-name-1 "whenever integer-1 records of file-name-2 have been
    /// processed"), emitted right after registration for exactly the files such a clause names. The compiler
    /// registers no clause whose integer-1 is zero, so a value below 1 here is a broken caller.</summary>
    public void RegisterRerunRecords(string name, long every, string device, string file)
    {
        ArgumentOutOfRangeException.ThrowIfLessThan(every, 1);
        if (_files.TryGetValue(name, out var c)) c.RerunRecords = new RerunRecordsPoint(every, device, file);
    }

    /// <summary>Declare the file's §2023:13.18.13 CODE-SET conversion (§2023:13.18.13.4 GR2: the coded character set used
    /// to represent data on the storage medium, established at OPEN and constant thereafter).
    /// <paramref name="toNative"/> is §2023:12.3.7.4 GR7 i's correspondence — the native character each medium code
    /// unit represents — which the COMPILER computed from the named alphabet's coded character set.</summary>
    public void RegisterCodeSet(string name, char[] toNative)
    {
        if (_files.TryGetValue(name, out var c)) c.CodeSet = new CodeSetConversion(toNative);
    }

    /// <summary>Declare the national alphabet of the file's §2023:13.18.13 CODE-SET clause where it is not the native UTF-16
    /// (<see cref="NationalCodeSetConversion"/>).</summary>
    public void RegisterNationalCodeSet(string name, NationalMediumCode code)
    {
        if (_files.TryGetValue(name, out var c)) c.NationalCodeSet = new NationalCodeSetConversion(code);
    }

    /// <summary>Declare the file's record format (§2023:13.18.24 FORMAT clause; §2023:13.18.51 SELECT WHEN clause): the
    /// translation of each record between the record area and the medium, item by item over the selected record description
    /// entry. A file with a record format carries its CODE-SET alphabet in it (<see cref="RecordFormat"/>), never in
    /// <see cref="FileConnector.CodeSet"/>, which converts a record whole. Only a sequential connector has records to translate:
    /// FORMAT belongs to the sequential file description entry (§2023:13.4.5.2 Format 1) and a record that SELECT WHEN selects
    /// for the CODE-SET clause is a sequential file's too.
    /// <para>A file with no record description entry (<see cref="RecordFormat.ByStatementOperand"/>) ADDS the plans of the registering program's operands to the
    /// ones the connector holds: an EXTERNAL connector is shared by every program that describes the file (§2023:13.18.22.4 GR4a), and a statement of one of them
    /// still names the entry of its own operand when another program registered last.</para>
    /// <para>The operand entries of a file with a CODE-SET clause and neither a FORMAT clause nor a record description entry
    /// (<see cref="RecordFormat.OnlyConverts"/>) are held beside <see cref="FileConnector.CodeSet"/>, which still converts the record of every READ and of
    /// every WRITE or REWRITE that names no entry.</para></summary>
    public void RegisterRecordFormat(string name, RecordFormat format)
    {
        if (!_files.TryGetValue(name, out var c)) return;
        var sequential = c as SequentialConnector ?? throw new InvalidOperationException($"file '{name}' is not sequential: a FORMAT or SELECT WHEN record translation is the sequential file description entry's (ISO §2023:13.4.5.2)");
        if (format.ByStatement && (format.OnlyConverts ? sequential.OperandItems : sequential.Format) is { ByStatement: true } held) held.AdoptOperandPlans(format);
        else if (format.OnlyConverts) sequential.OperandItems = format;
        else sequential.Format = format;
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

    /// <summary>Declare the SELECT WHEN selector of the file's record format (§2023:13.18.51.4 GR3): the compiled evaluation of the
    /// clauses' conditions over an internal image, in the order the record description entries are written.</summary>
    public void RegisterRecordSelector(string name, Func<string, int> selector)
    {
        if (_files.TryGetValue(name, out var c) && c is SequentialConnector { Format: { } format }) format.Select = selector;
    }

    /// <summary>OPEN with an explicit SHARING override and/or a RETRY phrase (§2023:14.9.27) — the emitter's entry
    /// point when the OPEN statement itself carries a sharing/retry phrase.</summary>
    public void OpenShared(string name, FileOpenMode mode, bool hasSharingOverride, FileSharing sharingOverride,
        FileRetryKind retryKind, long retryAmount, OpenTapePhrase tape, string assign, bool assignDynamic,
        Func<LinagePage>? page)
        => OpenCore(name, mode, hasSharingOverride ? sharingOverride : null, retryKind, retryAmount, tape,
            assign, assignDynamic, page);

    /// <summary>⛔ §2023:14.9.27.4 GR2 IS DECIDED FIRST, AND ALONE: <i>"The file connector referenced by
    /// file-name-1 shall not be open. If it is open, the execution of the OPEN statement is unsuccessful and the I-O
    /// status associated with file-name-1 is set to '41'"</i>, and GR25: <i>"If the execution of the OPEN statement is
    /// unsuccessful, the file is not affected"</i>. An OPEN of an open connector therefore reaches nothing the OPEN
    /// would otherwise establish — no Table 19 arbitration (which would answer '61' over GR2's '41' when a sibling
    /// connector's mode refused the new request; GR2 precedes the sharing rules, docs/CONFORMANCE.md DOC-A.1-104),
    /// no record-locking posture from an OPEN phrase, no REVERSED or LINAGE request, no physical-file association and
    /// no sharing mode: none of those is written onto the STILL-OPEN connector before
    /// <see cref="FileConnector.Open"/> refuses it, or the unsuccessful OPEN would change how the open file shares, locks
    /// and releases its records. The answer itself is the connector's own already-open arm (its §2023:9.1.13.1 permanent
    /// error replay first, else '41').</summary>
    private bool RefusedAsAlreadyOpen(string name, FileOpenMode mode)
    {
        var c = Require(name);   // an unregistered name is a COMPILER defect and LOUD
        if (!c.Modes.IsOpen) return false;
        _ = c.Open(mode);
        return true;
    }

    /// <summary>Told when this registry starts (<c>true</c>, before an OPEN is dispatched) or stops (<c>false</c>) owing its run
    /// unit an ending: the owning run unit uses it to answer for what it owes at process exit and to be collectable when it
    /// owes nothing (<see cref="RunUnit.EndAtProcessExit"/>).</summary>
    internal Action<bool>? Owing { get; set; }

    private bool _owing;

    /// <summary>The registry owes an ending (§2023:14.6.11 GR2): a file in the open mode, or a transaction standing that
    /// §2023:9.1.18.5 commits at a normal termination.</summary>
    private bool OwesAnEnding() =>
        _files.Values.Any(c => c.Modes.IsOpen) || Transactions.Stand;

    private void NoteOwing()
    {
        if (_owing) return;
        _owing = true;
        Owing?.Invoke(true);
    }

    /// <summary>After a CLOSE, a COMMIT, a ROLLBACK or an OPEN that opened nothing (<c>OpenCore</c>): a registry with nothing
    /// left to end gives its run unit back to the garbage collector, so a host's per-request ambient run units that opened
    /// and closed their files are not pinned until exit.</summary>
    internal void SettleOwing()
    {
        if (!_owing || OwesAnEnding()) return;
        _owing = false;
        Owing?.Invoke(false);
    }

    /// <summary>⛔ THE ONE OPEN DISPATCH (ISO §2023:14.9.27). Every OPEN — phrase-bearing or plain — arbitrates against
    /// the physical-file registry, because §2023:9.1.15's gate is written over the physical file and not over the
    /// connectors that opted in: <i>"Before access to a shared physical file is allowed through an OPEN statement,
    /// the sharing mode and the open mode of that OPEN statement shall be allowed by ALL OTHER FILE CONNECTORS
    /// that are currently associated with the physical file"</i>. If the table were an opt-in overlay consulted
    /// only for connectors carrying a SHARING/LOCK MODE clause, declaring <c>SHARING WITH NO OTHER</c> would make a file
    /// strictly LESS protected than declaring nothing — the clause would turn the connector's OS handle shareable and
    /// then hand arbitration to a table that could not see the plain connector coming.
    /// <para>The RETRY discipline wraps the whole attempt (§2023:14.7.9.3): with no RETRY phrase GR4a makes no further
    /// attempt, so the plain <see cref="Open"/> is the same code path with <see cref="FileRetryKind.None"/>. The
    /// GC-deferred per-object close drains first, on this (mutator) thread, for both entries, not
    /// only the plain one.</para>
    /// <para>⛔ A SHARING OR RETRY PHRASE REGISTERS NO RECORD-LOCKING POSTURE. Whether the opened
    /// connector is a record-locking participant is derived at <see cref="SharedOpenAttempt"/> from the posture the
    /// file control entry registered and the sharing mode THIS open is arbitrated under
    /// (<see cref="ConnectorShare.RecordLocksSetUnder"/>); an OPEN phrase can change the mode but cannot write a LOCK MODE clause, and
    /// §2023:12.4.5.9.4 GR1b.1 says that with a SHARING phrase and no LOCK MODE clause <i>"no record locks are set"</i>.
    /// The phrase registers no lock-less posture on the spot, which would make the connector a participant (and so
    /// pay the whole-file record count of a sequential <c>OPEN EXTEND</c>) for the life of the run unit.</para>
    /// <para><paramref name="tape"/> carries the statement's WITH NO REWIND phrase, applied by
    /// <see cref="NoRewindPhraseEffect"/> AFTER the arbitrated open. It rides here rather than at either entry
    /// point because SHARING/RETRY and NO REWIND are independent phrases of one general format (§2023:14.9.27.2), so
    /// an OPEN may write both and the '07' overlay has to reach the arbitrated path as well as the plain one.
    /// The overlay is self-guarding: §2023:14.9.27.4 GR25a owns an unsuccessful open's status, so
    /// <see cref="NoRewindPhraseEffect"/> writes '07' only over a status whose first digit is '0'.</para></summary>
    private void OpenCore(string name, FileOpenMode mode, FileSharing? sharingOverride,
        FileRetryKind retryKind, long retryAmount, OpenTapePhrase tape, string assign, bool assignDynamic,
        Func<LinagePage>? page)
    {
        DrainPendingObjectCloses();   // reclaim any GC-finalized per-object connectors on this (mutator) thread first
        NoteOwing();
        try { OpenArbitrated(name, mode, sharingOverride, retryKind, retryAmount, tape, assign, assignDynamic, page); }
        finally { SettleOwing(); }   // an OPEN that opened nothing (status 35, 41, a refused association) owes nothing
    }

    private void OpenArbitrated(string name, FileOpenMode mode, FileSharing? sharingOverride,
        FileRetryKind retryKind, long retryAmount, OpenTapePhrase tape, string assign, bool assignDynamic,
        Func<LinagePage>? page)
    {
        if (RefusedAsAlreadyOpen(name, mode)) return;   // §2023:14.9.27.4 GR2 — before anything below touches the connector
        ReleaseWaitingRecords();   // the file this OPEN reads or adds to may be one another connector is writing
        // §2023:14.9.27.4 GR26 → §2023:12.4.5.3 GR3, and BEFORE the Table-19 arbitration: a sharing conflict is defined
        // over "another file connector" holding THE PHYSICAL FILE this OPEN names (§2023:9.1.13.9), so the association
        // this statement establishes has to stand before the physical-file table is consulted. OUTSIDE the RETRY
        // loop: data-name-1's content is read once per OPEN statement (GR3 b), not once per retry attempt.
        // ⛔ ONE call site for BOTH entry points — the plain Open and OpenShared both funnel through here.
        if (!Associate(name, assign, assignDynamic)) return;
        // The REVERSED phrase reaches the connector BEFORE its OPEN body runs, because the position it asks for
        // needs a record count, and nothing after a successful open may read the physical file (the rule
        // below, in SharedOpenAttempt). Set on every open, so it describes THIS statement only.
        if (Require(name) is SequentialConnector sequential)
        {
            sequential.ReversedRequested = tape == OpenTapePhrase.Reversed;
            // The executing element's LINAGE operands are null exactly when its FD has no LINAGE clause
            // (LinageArg), and a LINAGE file's line end is the host newline, not the record sequential print
            // stream's line feed (SequentialConnector.SelectLineEnd).
            sequential.HasLinageClause = page is not null;
        }
        // SharedOpenAttempt sets the connector status on the terminal attempt, and RetryLoop lands an exhausted
        // retry on the CONFLICT'S OWN status (§2023:14.7.9.3 closing paragraph → §2023:9.1.13.9 GR1 = '61'), so there is
        // nothing left to override afterwards — no `if (status == Deadlock) SetStatus(…)` line is needed
        // to re-assert a '52', which RetryLoop never manufactures.
        _ = RetryLoop(() => SharedOpenAttempt(name, mode, sharingOverride, page), retryKind, retryAmount);
        // ⛔ THE ONE TAPE-PHRASE EFFECT SITE, one arm per §2023:14.9.27.2 alternative and never a second copy.
        // Both arms run AFTER the arbitrated open
        // because both describe what the OPEN leaves behind — a status overlay and a file position — and both
        // are self-guarding on an unsuccessful open, whose status and whose "file is not affected" §2023:14.9.27.4
        // GR25 a) owns.
        switch (tape)
        {
            case OpenTapePhrase.NoRewind: NoRewindPhraseEffect(name); break;
            case OpenTapePhrase.Reversed: ReversedPhraseEffect(name); break;
        }
    }

    /// <summary>The arbitrated OPEN body — one attempt under the RETRY discipline. Returns the resulting I-O status
    /// and who holds a conflict; on a Table-19 conflict returns 61 without opening the connector, leaving the file
    /// <i>"not affected"</i> (§2023:14.9.27.4 GR25).</summary>
    private RetryAttempt SharedOpenAttempt(string name, FileOpenMode mode, FileSharing? sharingOverride, Func<LinagePage>? page)
    {
        var c = Require(name);   // an unregistered name is a COMPILER defect and LOUD
        // ⛔ THE STATE OF THE PHYSICAL FILE THE PATH NAMES AT THIS INSTANT: a file removed or renamed away outside
        // the run unit and another made at the path is another file, with none of the first one's Table 19 entries or locks.
        var st = _physical.For(c.HostPath, HostFile.IdentityAt(c.HostPath));
        // ≤2014 CLOSE WITH LOCK: the file connector is locked from 2002, the physical file at 85.
        if (ClosedWithLock(name, c, st)) { c.SetStatus(FileStatusCode.FileLocked); return RetryAttempt.InRunUnit(FileStatusCode.FileLocked); }
        // §2023:9.1.15 / §2023:14.9.27.4 GR23: the OPEN's SHARING phrase overrides the file control entry's SHARING
        // clause; with neither, the implementor default, which is a function of THIS open's mode (see
        // ImplementorDefaultSharing) and so is one of the three modes Table 19 prints.
        var posture = ShareOf(name);
        FileSharing sharing = sharingOverride ?? posture.Sharing ?? ImplementorDefaultSharing(mode, c.Edition);
        // ⛔ EACH EDITION'S OWN TEXT DECIDES A SECOND FILE CONNECTOR'S OPEN OF A PHYSICAL FILE THIS RUN UNIT HOLDS OPEN.
        // From 2002 the file sharing facility arbitrates it: "the sharing mode and the open mode shall be allowed by all other file
        // connectors that are currently associated with the physical file" (§2002:9.1.14, §2014:9.1.14; 2023 reads "the sharing mode
        // and the open mode of that OPEN statement shall be allowed by all other file connectors", §2023:9.1.15), a refusal is
        // the file sharing conflict condition '61' (§2002:9.1.12.8, §2014:9.1.12.8, §2023:9.1.13.9 GR1), and '41' is keyed to the
        // FILE CONNECTOR (§2002:9.1.12.6, §2023:9.1.13.7 GR1: "attempted for a file connector in an open mode"), so it never answers
        // another connector's OPEN. ANSI X3.23-1985 has no sharing facility and keys '41' to the PHYSICAL file: "The terms 'file
        // referenced by file-name' and 'file' mean the physical file regardless of the file-name used in the COBOL program"
        // (§1985:II.2), "each subsequent OPEN statement execution for that same file must be preceded by the execution of a CLOSE
        // statement" (§1985:VII.4.3.4 GR5), and its status 41 is "An OPEN statement is attempted for a file in the open mode"
        // (§1985:VII.1.3.5). So at --std 85 an OPEN of a physical file another connector of the run unit holds open answers '41'
        // whatever the two modes, and the file is not affected.
        // Two ASSIGN values name one physical file exactly when they reach one host path, WiseOwl's mapping (§1985:VII.2.3.3 SR3).
        foreach (var (other, existing) in st.Open)
        {
            if (CobolNames.Same(other, name)) continue;
            string refusal = !c.SharingFacilityInEffect ? FileStatusCode.FileAlreadyOpen                  // 41 — §1985:VII.1.3.5
                : Table19.Conflicts(request: (sharing, mode), existing) ? FileStatusCode.FileSharingConflict   // 61 — §2023:9.1.13.9 GR1
                : "";
            if (refusal.Length == 0) continue;
            c.SetStatus(refusal);
            return RetryAttempt.InRunUnit(refusal);   // held by this run unit
        }
        // ⛔ The registration is gated on the STATUS, not on `IsOpen`. A re-OPEN of a connector that is already
        // open is unsuccessful with '41' (§2023:9.1.13.7 GR1) and FileConnector.Open leaves the connector in its
        // ORIGINAL mode — but `IsOpen` is true throughout, so gating on it re-registered the connector under the
        // mode and sharing of the FAILED request and every later arbitration used them.
        // §2023:9.1.15 / §2023:12.4.5.9.4 participation, derived from the ONE rule that says when record locks are set
        // (RecordLocksSetUnder — the question LocksEffective asks at every I-O statement), at the one moment it is
        // read: for THIS open's arbitrated sharing mode, so a SHARING clause alone, a SHARING or RETRY phrase and the
        // NO OTHER mode (GR1 a), GR1 b) 1., GR3) all leave the connector a non-participant.
        // OpenCore consults it for the release-ordinal mint and the write-ordinal seeding,
        // and this line is its only writer — so it cannot outlive, or lag, the posture map. What it hands over
        // is the physical file's own shared STATE, not a bare bit: a participant needs the
        // §2023:14.9.51.4 GR19 release-ordinal mint that lives on it, and participation IS this being non-null, so
        // the two cannot disagree. It says nothing about the HOST HANDLE — that is the file lock
        // below, derived rather than declared.
        // ⛔ TWO FACTS, ONE WRITER. The physical file's shared state goes to EVERY connector —
        // Table 19 has just arbitrated this open over it, and the read-coherence rule written on it
        // (State.ReleaseGeneration) is a rule about the MEDIUM, which a clause-less pair sharing one file
        // under the implementor default sharing is on exactly as much as a SHARING WITH ALL OTHER pair. The second argument is
        // the RECORD-LOCKING posture, and only the §2023:9.1.16 questions read it through `SharedPhysical`.
        Transactions.Reclaim(name, c);
        c.AssociatePhysical(st, name, posture.RecordLocksSetUnder(sharing));
        // ⛔ AND THE §2023:9.1.15 FILE LOCK, BEFORE THE HANDLE THAT CARRIES IT EXISTS. The share mode of
        // a host handle is fixed when the handle is created, so the posture of THIS connector's sharing mode is
        // handed down here, ahead of c.Open. It is the posture of the mode alone: Table 19 has just admitted this
        // open against every connector already open on the physical file, and for every pair of the three modes it
        // admits, each side's base posture already admits the other's access (FileLockPostureDriftTests proves
        // that over the printed table), so no sibling's handle is ever rebuilt (there is no
        // widening for an undetermined default). The SHARING MODE itself is what is handed down:
        // the connector derives its handle's share mode from it (FileConnector.HostShare) and, in c.Open, the
        // cross-run-unit region lock (RunUnitFileLock), so the two halves of the file lock cannot
        // disagree about which mode this OPEN is under.
        c.HostSharing = sharing;
        // ⛔ AT --std 85 A LINAGE VALUE-RULE VIOLATION REFUSES THE OPEN (DialectBehavior.LinageViolatingOpenLeavesFileOpen):
        // the '90' it answers is an unsuccessful statement of §1985:VII.1.3.5 GR5, so no open mode results (§1985:VII.4.3.4 GR1) and the
        // connector is never opened. RefusedAsAlreadyOpen answered '41' above, so the connector is not open here. From 2002 the
        // OPEN succeeds and the page model below reports the violation with the connector open.
        // The operands are read once per OPEN, through the statement's delegate (LinagePage.cs): at --std 85 before the open
        // the refusal decides, otherwise at its completion and only when it succeeded (§2002:13.16.32.3 GR6b 1).
        LinagePage? read = null;
        LinagePage Page(SequentialConnector connector, Func<LinagePage> evaluate, bool beforeOpen) => read ??= connector.PageAtOpen(evaluate, beforeOpen);
        string? linageRefusal = mode == FileOpenMode.Output && page is { } linage && c is SequentialConnector refused
            && !DialectBehaviors.IsActive(DialectBehavior.LinageViolatingOpenLeavesFileOpen, c.Edition)
            ? refused.RefuseOpenForLinage(Page(refused, linage, beforeOpen: true)) : null;
        string status = linageRefusal ?? c.Open(mode);
        if (status[0] == '0')   // the success family '00'/'05'/'07' — §2023:9.1.13.2
        {
            st.Open[name] = (sharing, mode);   // register only a successful open
            c.OpenNumber = ++_opens;
            if (st.Identity is null && c.FileLock is { } held) _physical.Learn(st, HostFile.IdentityOf(held.SafeFileHandle));   // the handle tells which file
            // ⛔ NOTHING AFTER c.Open(mode) MAY TOUCH THE PHYSICAL FILE. A record-locking
            // participant that is SEQUENTIAL needs its write-ordinal base (§2023:9.1.16 lock identity for the records
            // it releases; §2023:14.9.51.4 GR18/GR19 — EXTEND appends continue the numbering the file had "when it
            // was opened"), and that base is NOT measured HERE, from a second handle on a path the connector
            // has just opened for WRITE: the operating environment can refuse the measurement, and because
            // this line is OUTSIDE FileConnector.Open's try the refusal would escape the run unit as an unhandled
            // IOException instead of as §2023:9.1.13.6 GR1's '30'. It lives in SequentialConnector.OpenCore,
            // before that connector's own writer exists; the ONLY work left after a successful open is
            // arbitration bookkeeping and the LINAGE page model, neither of which reads a byte off the host.
            // ISO §2023:13.18.34.4 GR6b 1 — the LINAGE operand values are read "at the completion of an OPEN statement
            // with the OUTPUT phrase", so the page model is established HERE, with the page the EXECUTING element's
            // own LINAGE clause evaluated to, and only for an open that actually succeeded.
            // ⛔ AND THE PAGE MODEL CAN MAKE THE OPEN UNSUCCESSFUL. §2023:13.18.34.4 GR6b 1 reads the
            // operands "at the completion of" this OPEN and GR6 b) 2 applies its two value rules to them: a
            // violation sets EC-I-O-LINAGE to exist, so the statement has to report an unsuccessful I-O status
            // for §2023:9.1.12's exception processing to see it at all. The connector STAYS OPEN — GR6 b) 2's counter
            // "remains at that value until the file is closed" and its "all subsequent WRITE statements
            // referencing the file" both presuppose an open file connector — so this replaces only the status,
            // after every piece of successful-open bookkeeping above has run.
            if (mode == FileOpenMode.Output && page is { } pg && c is SequentialConnector sq
                && sq.BeginLinagePage(Page(sq, pg, beforeOpen: false)) is { } linageStatus)
                status = linageStatus;
        }
        // A '61' from the connector's own OPEN is the host refusing the handle (FileConnector.Open's
        // HostFaultClassifier.IsSharingRefusal arm), a refused file lock, or the entry step's journal holding: the Table 19 arbiter
        // above has already admitted this open against every OPEN connector of this run unit, so the holder is outside
        // it and can release — unless the run unit itself holds the file against this OPEN, through what
        // a CLOSE under commit control kept or through its own transaction (RunUnitRefusesOpen), which no wait releases.
        return new RetryAttempt(status,
            HolderOutsideRunUnit: status == FileStatusCode.FileSharingConflict && !RunUnitRefusesOpen(name, c, sharing, mode));
    }

    /// <summary>⛔ DOES THIS RUN UNIT ITSELF REFUSE AN OPEN of <paramref name="name"/> in (<paramref name="sharing"/>,
    /// <paramref name="mode"/>) (§2023:14.7.9.3 GR3: a RETRY waits only for a holder outside the
    /// run unit, the one kind that can release while the statement runs; DOC-A.1-109)? Through what a CLOSE under commit
    /// control kept, whose Table 19 column refuses the request (<see cref="RunUnitHoldsAgainst"/>), or through its own
    /// transaction on a sequential file (<see cref="OwnTransactionRefuses"/>), which only a writable OPEN meets: an OPEN
    /// INPUT runs no entry step.</summary>
    private bool RunUnitRefusesOpen(string name, FileConnector c, FileSharing sharing, FileOpenMode mode)
    {
        var row = Table19.Row(sharing, mode);
        return RunUnitHoldsAgainst(name, c.HostPath, column => column is { } held && Table19.Cell(row, held) == OpenSharingOutcome.UnsuccessfulOpen)
            || mode is not FileOpenMode.Input && OwnTransactionRefuses(c, exclusive: mode is FileOpenMode.Output);
    }

    /// <summary>⛔ THE RUN UNIT'S OWN HOLD ON A PHYSICAL FILE (§2023:14.9.7.4 GR4: a file lock a CLOSE under commit control kept stands
    /// until the COMMIT or ROLLBACK): whether what a CLOSE kept on the physical file at <paramref name="host"/> — by any connector
    /// but <paramref name="name"/>, registered or retired (<see cref="TransactionCoordinator.Retire"/>) — still holds the file and its Table 19 column
    /// (null when not known) is one <paramref name="refuses"/> picks.</summary>
    private bool RunUnitHoldsAgainst(string name, string host, Func<ExistingSharingColumn?, bool> refuses)
    {
        foreach (var (other, x) in _files)
            if (!CobolNames.Same(other, name) && !x.Modes.IsOpen && x.KeepsTheFile && HostFile.PhysicalFileComparer.Equals(x.HostPath, host)
                && refuses(x.KeptColumn))
                return true;
        return Transactions.RetiredHoldAgainst(host, refuses);
    }

    /// <summary>The run unit's own transaction journal on a file of either organization refuses a writable OPEN, or with
    /// <paramref name="exclusive"/> an OPEN OUTPUT or a DELETE FILE, of a connector that does not cover it (DESIGN-runtime-library.md
    /// 2.2.2.8, 2.2.2.14: a replaced transaction refuses every writable OPEN, and any live one an exclusive request); a covered
    /// connector's own transaction is the one it changes the file in.</summary>
    private bool OwnTransactionRefuses(FileConnector c, bool exclusive) =>
        !c.CommitControlled && Transactions.Sequential.Of(c.HostPath) is { } own && (exclusive || own.Replaced);

    /// <summary>The holder of a DELETE FILE's sharing conflict the host reported ('62', §2023:9.1.13.9 GR2): this run unit's own when
    /// it holds the file through what a CLOSE under commit control kept or through its own transaction — no RETRY wait releases
    /// that (DOC-A.1-109) — otherwise another run unit, which can.</summary>
    private RetryAttempt DeleteFileHeld(string name, FileConnector c) =>
        RunUnitHoldsAgainst(name, c.HostPath, static _ => true) || OwnTransactionRefuses(c, exclusive: true)
            ? RetryAttempt.InRunUnit(FileStatusCode.DeleteFileSharing)
            : RetryAttempt.OutsideRunUnit(FileStatusCode.DeleteFileSharing);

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
    /// ceiling is judged by <see cref="RetryLoop"/> like every other conflict. Returns the I-O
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

    /// <summary>UNLOCK file [RECORD[S]] (§2023:14.9.47.4 GR1): release every record lock this connector holds and set
    /// status 00; UNLOCK of a file not open is status 42 (§2023:9.1.13.7 GR2). §2023:14.9.47.4 GR3 makes the I-O status
    /// update UNCONDITIONAL, so an unregistered name is a compiler defect and goes through <see cref="Require"/>
    /// like every other entry — the old <c>TryGetValue</c>-and-return set no status and raised nothing, a clean
    /// exit 0 for a statement that did nothing.</summary>
    public void Unlock(string name, bool records)
    {
        _ = records;
        var c = Require(name);
        if (c.Modes.Transition(FileOperation.Unlock) is { } notOpen) { c.SetStatus(notOpen); return; }
        // §2023:9.1.13.1 — a permanent error in effect makes UNLOCK unsuccessful too, with the status that began it;
        // it releases nothing, like every statement the condition holds.
        if (c.PermanentErrorInEffect is { } stuck) { c.SetStatus(stuck); return; }
        PhysicalOf(c).Locks.ReleaseAll(name);
        c.SetStatus(FileStatusCode.Success);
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

    /// <summary>Evaluate <paramref name="attempt"/> under the RETRY discipline (ISO §2023:14.7.9.3 — see
    /// docs/FILES_DESIGN.md "D8. The RETRY phrase and the conflict-status class rule").
    /// <para>GR4 scopes the WHOLE discipline: it engages only "if the I/O operation is unsuccessful on the first
    /// attempt because of a file sharing conflict condition or a record operation conflict condition"
    /// (<see cref="IsConflict"/>). Success — and every other unsuccessful status, an OPEN's '35' included — is
    /// the statement's own answer and is returned untouched, un-retried.</para>
    /// <para>GR4a: no RETRY phrase, or an arithmetic-expression evaluating negative or zero, makes NO further
    /// attempt. GR1: n TIMES makes n further attempts after the initial failure. GR2: FOR n SECONDS clamps the
    /// timeout period to the implementor's maximum meaningful value, which WiseOwl COBOL defines as ZERO (A.1 item
    /// 166, docs/CONFORMANCE.md §7), so its period is zero-length and it likewise makes none. GR3: FOREVER attempts
    /// "until the input-output operation has been completed".</para>
    /// <para>⛔ WHO HOLDS THE LOCKED RESOURCE DECIDES WHETHER A LATER ATTEMPT CAN SUCCEED, and every
    /// attempt says (<see cref="RetryAttempt.HolderOutsideRunUnit"/>). A holder OUTSIDE the executing run unit —
    /// another run unit, or another process holding the host file — can let go while this statement waits, so a
    /// re-attempt against it waits <see cref="RetryInterval"/> first (A.1 item 165) and FOREVER keeps attempting
    /// until the operation completes. A holder INSIDE the run unit is one of its own file connectors, which cannot
    /// close a file or release a record while this statement executes: re-attempts against it are made back to back
    /// (waiting could only delay the same answer), and FOREVER makes one re-check and then stops, because that wait
    /// could never end — the deadlock <see cref="ExhaustionStatus"/> names (A.1 item 109). The loop does not assume
    /// no releaser exists, which would make FOREVER give up after one re-attempt on a file another run
    /// unit holds and releases moments later.</para>
    /// <para>Every landing goes through <see cref="ExhaustionStatus"/> — the status is a function of the
    /// conflict's own class, NEVER a literal at a call site.</para></summary>
    public static string RetryLoop(Func<RetryAttempt> attempt, FileRetryKind kind, long amount,
        FileConnector? waiter = null)
    {
        var a = attempt();
        if (!IsConflict(a.Status)) return a.Status;   // GR4 — success, or an unsuccessful status that is not a conflict
        if (kind == FileRetryKind.Times)
            // GR1 — n further attempts after the initial failure; a zero or negative n makes none (GR4a).
            for (long i = 0; i < amount && IsConflict(a.Status); i++) a = Reattempt(attempt, a, waiter);
        else if (kind == FileRetryKind.Forever)
            // GR3 — until the operation completes, for as long as the holder is one that can release.
            do a = Reattempt(attempt, a, waiter);
            while (IsConflict(a.Status) && a.HolderOutsideRunUnit);
        // The two arms with no `else` are deliberate, not forgotten: FileRetryKind.None makes no further
        // attempt by GR4a, and FileRetryKind.Seconds makes none because GR2 clamps its period to this
        // implementation's maximum meaningful value of ZERO (A.1 item 166) — a zero-length timeout period
        // during which no retry can be attempted. Seconds still RECEIVES its amount because that value is
        // GR4a's screen input, even though the clamp then makes it inert.
        return IsConflict(a.Status) ? ExhaustionStatus(a.Status, kind) : a.Status;
    }

    /// <summary>§2023:14.7.9.3 GR1's <i>"The implementor determines the interval between these attempts"</i> — WiseOwl
    /// COBOL's interval (Annex A.1 item 165, docs/CONFORMANCE.md §7): 100 milliseconds before a re-attempt against a
    /// holder outside the executing run unit, and none against a holder inside it. The same interval paces a
    /// FOREVER wait (GR3).</summary>
    public static readonly TimeSpan RetryInterval = TimeSpan.FromMilliseconds(100);

    /// <summary>The next attempt after <paramref name="previous"/> failed: it waits <see cref="RetryInterval"/> first
    /// only when the previous conflict's holder is outside the run unit, the one case a wait can change the
    /// answer.</summary>
    private static RetryAttempt Reattempt(Func<RetryAttempt> attempt, RetryAttempt previous, FileConnector? waiter)
    {
        if (previous.HolderOutsideRunUnit)
        {
            if (waiter is not null) waiter.WaitOutsideStatement(Pause);
            else Pause();
        }
        return attempt();
    }

    /// <summary>One RETRY interval — observed instead of slept when a test is watching.</summary>
    private static void Pause()
    {
        if (PauseObserver.Value is { } observe) observe(RetryInterval);
        else Thread.Sleep(RetryInterval);
    }

    /// <summary>Test seam: when set, a retry pause is REPORTED instead of performed, so a test asserts WHETHER the
    /// discipline waits without timing a real sleep (the pattern of <c>CobolTiming.SuspensionObserver</c>).
    /// An <see cref="AsyncLocal{T}"/>, so only the calling test's own flow observes.</summary>
    internal static readonly AsyncLocal<Action<TimeSpan>?> PauseObserver = new();

    /// <summary>True when <paramref name="status"/> is one of the two conditions §2023:14.7.9.3 GR4 names as the
    /// RETRY phrase's subject: a RECORD OPERATION conflict (§2023:9.1.13.8, first digit '5') or a FILE SHARING
    /// conflict (§2023:9.1.13.9, first digit '6'). The first digit IS the standard's own classification of these
    /// clauses (§2023:9.1.13.1, which maps '5' → EC-I-O-RECORD-OPERATION and '6' → EC-I-O-FILE-SHARING).</summary>
    private static bool IsConflict(string status) =>
        status.Length == 2 && (status[0] == '5' || status[0] == '6');

    /// <summary>The status an exhausted retry lands on. §2023:14.7.9.3 GR4a and that clause's closing paragraph give
    /// the SAME landing — "the appropriate value is placed in the I-O status associated with the file connector
    /// according to the rules for 9.1.13" — so the answer is the CONFLICT'S OWN status, with exactly one
    /// documented implementor exception.
    /// <para>⛔ THE EXCEPTION IS CLASS-SCOPED, and harmonizing the two classes breaks conformance in one
    /// direction or two green goldens in the other. §2023:9.1.13.9 (file sharing) defines exactly TWO values — '61'
    /// for OPEN and '62' for DELETE FILE — and NO deadlock value, so a file-sharing conflict has no landing but
    /// its own; §2023:14.9.10.4 GR15b is imperative there ("The value … is placed") where its record-conflict twin
    /// GR6b says only "A value". §2023:9.1.13.8 GR2's '52' is a RECORD-conflict value whose detection conditions
    /// the implementor defines (A.1 item 109, recorded in docs/CONFORMANCE.md §7): WiseOwl COBOL detects a deadlock
    /// exactly when a FOREVER retry waits on a record locked by another file connector (§2023:9.1.13.8 GR1), since
    /// that holder is inside the executing run unit and can never release while this statement runs, so GR3's
    /// "until the operation has been completed" would never terminate.</para>
    /// <para>Answering '52' for a FILE conflict would also raise the WRONG exception-name — §2023:9.1.13.1 maps the
    /// first digit — so a USE declarative or exception-checking PERFORM keyed on EC-I-O-FILE-SHARING would
    /// silently not fire.</para></summary>
    private static string ExhaustionStatus(string conflict, FileRetryKind kind) =>
        kind == FileRetryKind.Forever && conflict == FileStatusCode.RecordLocked
            ? FileStatusCode.Deadlock   // §2023:9.1.13.8 GR2 — the implementor-detected deadlock
            : conflict;                 // §2023:14.7.9.3 closing paragraph → §2023:9.1.13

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

    /// <summary>Deregister a connector's open entry on CLOSE and release its record locks (§2023:9.1.15's <i>"The file
    /// lock is removed by an explicit or implicit CLOSE statement executed for that file connector"</i> /
    /// §2023:14.9.6.4 GR9). ⛔ UNCONDITIONAL: every successful OPEN registers, so every CLOSE must deregister — a release
    /// gated on <c>_connectorShares</c> would miss a plain connector, which is registered in every case,
    /// and making the registration total without making the release total would leave a closed
    /// connector arbitrating forever. It runs only inside the CLOSE dispatch, which every close
    /// path enters, with the connector the dispatch already holds — so a displaced registration is
    /// deregistered under its OWN host path, before its replacement is stored.</summary>
    private void SharedClose(string name, FileConnector c)
    {
        if (c.Physical is not { } st) return;   // never opened through this registry: nothing registered
        st.Open.Remove(name);
        // Its record locks go with it, EXCEPT those of a file in an APPLY COMMIT clause: §2023:14.9.6.4 GR9, "Except when the file is specified in an APPLY
        // COMMIT clause, the file lock and any record locks associated with the file connector referenced by file-name-1 are
        // released by the execution of the CLOSE statement", and §2023:9.1.16 releases them at a COMMIT or ROLLBACK
        // (ReleaseCommitLocks), or the run unit's end (CloseAll) - the connector's own decision (FileConnector.CloseKeepsLocks),
        // the one its handle's keeping rests on.
        if (!c.CloseKeepsLocks) st.Locks.ReleaseAll(name);
    }
}
