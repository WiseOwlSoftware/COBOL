// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Store;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// What a program declares of its files, made into file connectors: one registration per SELECT, by organization, each of which
/// enters its connector in the run unit's open-file table (<see cref="FileRegistry.Enter"/>), and the clauses that follow a
/// registration for exactly the files that write them (ALTERNATE RECORD KEY, RESERVE, RERUN, CODE-SET, FORMAT, SELECT WHEN, a
/// national record area, RECORD DEPENDING).The SHARING and LOCK MODE clauses are <see cref="SharingPolicy.RegisterSharing"/>'s and the APPLY COMMIT
/// clause <see cref="TransactionCoordinator.RegisterCommitControl"/>'s. An EXTERNAL connector is one per run unit (§2023:13.18.22.4 GR4a), so a
/// later describer's registration keeps the one that is there.
/// </summary>
internal sealed class FileRegistration(FileRegistry registry)
{
    // ── The connectors ──────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Register a SELECTed sequential file (one per SELECT). Re-registering an internal connector
    /// replaces it: a registration only runs from a §2023:14.6.2.3.2 INITIAL-state activation (an INITIAL/fresh
    /// instance, or a unit-scoped RECURSIVE unit after run-unit start/CANCEL reset its static guard),
    /// where "not ... in any open mode" (action 3) is exactly a fresh connector; anything the
    /// replacement displaces is closed first (<see cref="FileRegistry.Enter"/>). An EXTERNAL connector (the
    /// <see cref="FileRegistryKey.ExternalFileBand"/> key band) is one per run unit shared by every describing program (ISO §2023:13.18.22.4
    /// GR4a): a later describer keeps the existing live connector (IC227A).</summary>
    public void Register(string cobolName, string assignTarget, int recordWidth, bool lineSequential,
        bool optional, int varyMin, int varyMax, string? selectName = null, int edition = 2023, int recordMax = 0, bool printFile = false)
    {
        if (FileRegistryKey.IsExternal(cobolName) && registry.Connectors.TryGetValue(cobolName, out var existing))
        {
            // the run-unit EXTERNAL connector already exists (§2023:13.18.22.4 GR4a); it is a print file when ANY describing program writes ADVANCING to it
            if (printFile && existing is SequentialConnector shared) shared.AdvancingDeclared = true;
            return;
        }
        registry.Enter(cobolName, new SequentialConnector(CobolFile.ResolveHostPath(assignTarget), recordWidth,
            lineSequential, varyMin, varyMax)
        { IsOptional = optional, SelectName = selectName ?? FileRegistry.KeyTail(cobolName), Edition = edition, Area = { RecordMax = recordMax }, Transactions = registry.Transactions.Sequential, AdvancingDeclared = printFile });
    }

    /// <summary>Register a SELECTed REPORT FILE (§2023:9.1.22; a file description entry with REPORT IS and, legally, no
    /// record description, §2023:13.4.5.3 SR8). It is a <see cref="SequentialConnector"/> whose
    /// <paramref name="lineWidth"/> is the widest hosted RD's line width, not a record length, so the connector is
    /// told it has no record description (<c>recordDescribed: false</c>) and no rule that compares the file's bytes
    /// with a record length applies to it. The one registration a record-less FD makes, beside
    /// <see cref="Register"/>'s one for every FD that has records.</summary>
    public void RegisterReport(string cobolName, string assignTarget, int lineWidth, bool optional,
        string? selectName = null, int edition = 2023)
    {
        if (FileRegistryKey.IsExternal(cobolName) && registry.Connectors.ContainsKey(cobolName))
            return;   // the run-unit EXTERNAL connector already exists (§2023:13.18.22.4 GR4a)
        // The two arguments answer two questions, whatever ORGANIZATION the file names (docs/conformance DOC-A.1-159).
        // recordDescribed: false makes the line end the host newline (SequentialConnector.SelectLineEnd).
        // lineSequential: false keeps the connector off the line sequential arm of the WRITE rules, so a print line
        // holding a character above U+00FF is refused with '91' (§2023:9.1.13.11), never the '71' of
        // §2023:14.9.51.4 GR23, which is a line sequential file's WRITE rule.
        // The value is not observable: GENERATE sets no FILE STATUS item and runs no USE procedure (§2023:9.1.13.1).
        registry.Enter(cobolName, new SequentialConnector(CobolFile.ResolveHostPath(assignTarget), lineWidth,
            lineSequential: false, recordDescribed: false)
        { IsOptional = optional, SelectName = selectName ?? FileRegistry.KeyTail(cobolName), Edition = edition, Transactions = registry.Transactions.Sequential });
    }

    /// <summary>Register a SELECTed RELATIVE file (§2023:12.4.5.13; <paramref name="relativeKeyDigits"/> drives the
    /// '14'/'24' RRN-digit statuses, 0 = no RELATIVE KEY clause).</summary>
    public void RegisterRelative(string cobolName, string assignTarget, int recordWidth, bool optional,
        FileAccessMode accessMode, int relativeKeyDigits, int varyMin, int varyMax, string? selectName = null,
        int edition = 2023)
    {
        if (FileRegistryKey.IsExternal(cobolName) && registry.Connectors.ContainsKey(cobolName))
            return;   // §2023:13.18.22.4 GR4a
        registry.Enter(cobolName, new RelativeConnector(CobolFile.ResolveHostPath(assignTarget), recordWidth,
            accessMode, relativeKeyDigits, varyMin, varyMax)
        {
            IsOptional = optional, SelectName = selectName ?? FileRegistry.KeyTail(cobolName), SharedStores = registry.Stores,
            KeyCheck = KeyCheck, Edition = edition, KeptSink = kept => registry.Transactions.Keep(cobolName, kept), Transactions = registry.Transactions.Sequential,
        });
    }

    /// <summary>Register a SELECTed INDEXED file with its prime key's byte windows (§2023:12.4.5.12; one per data-name-2 of
    /// the SOURCE phrase, GR2, <see cref="KeySegment"/>) and its optional §2023:12.4.5.7 collating sequence (null = native
    /// ordinal; <paramref name="primeNational"/> when it is a national one).</summary>
    public void RegisterIndexed(string cobolName, string assignTarget, int recordWidth, bool optional,
        FileAccessMode accessMode, KeySegment[] primeKey, int varyMin, int varyMax, CobolCollation? primeCollation = null,
        bool primeNational = false, string? selectName = null, int edition = 2023)
    {
        if (FileRegistryKey.IsExternal(cobolName) && registry.Connectors.ContainsKey(cobolName))
        {
            // §2023:13.18.22.4 GR4a: the connector exists; this describer's alternate keys are the same keys
            // (§2023:12.4.5.3 GR1, refused when they differ), so its AddAlternateKey calls must not append them again.
            _alternateKeysDescribed = cobolName;
            return;
        }
        _alternateKeysDescribed = null;
        registry.Enter(cobolName, new IndexedConnector(CobolFile.ResolveHostPath(assignTarget), recordWidth,
            accessMode, primeKey, varyMin, varyMax, primeCollation, primeNational)
        {
            IsOptional = optional, SelectName = selectName ?? FileRegistry.KeyTail(cobolName), SharedStores = registry.Stores,
            KeyCheck = KeyCheck, Edition = edition, KeptSink = kept => registry.Transactions.Keep(cobolName, kept), Transactions = registry.Transactions.Sequential,
        });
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
        if (registry.Connectors.TryGetValue(name, out var c) && c is IndexedConnector ix)
            ix.AddAlternateKey(key, duplicates, collation, national, suppress);
    }

    // ── The key check of the keyed connectors ───────────────────────────────────────────────────────────────

    /// <summary>The documented runtime opt-out from the INDEXED key check: GnuCOBOL's <c>COB_KEYCHECK=OFF</c>
    /// under this repository's own naming, and part of the Annex A.1 item 129 determination rather than an
    /// escape from it (docs/conformance row <c>DOC-A.1-129</c>).
    /// With it off, the key table leaves §2023:14.9.27.4 GR10's validated set for the run and the organization,
    /// record type and record sizes stay in it.
    /// <para><c>WISEOWL_COBOL_</c>, never <c>COBOL_</c>: <see cref="SwitchStore.Prefix"/> is <c>COBOL_</c>, so a
    /// <c>COBOL_KEYCHECK</c> would fall inside the §2023:12.3.7 external-switch family that
    /// <see cref="RuntimeConfig"/> registers as a pattern. It belongs with <see cref="SystemClock.PinVariable"/>
    /// in the <c>WISEOWL_COBOL_</c> family, and <see cref="RuntimeConfig"/> lists it like every other variable the
    /// runtime reads (<c>RuntimeConfigTests</c> refuses an unregistered one).</para></summary>
    public const string KeyCheckVariable = "WISEOWL_COBOL_KEYCHECK";

    /// <summary>Whether this run unit validates an INDEXED file's key table on OPEN, see
    /// <see cref="KeyCheckVariable"/>. Read once per run unit, at its first use (the first keyed file's registration),
    /// and forgotten by <see cref="Clear"/> at <see cref="FileRegistry.Reset"/>, which is the run-unit boundary the runtime has (the emitted driver calls
    /// <c>CobolFile.Init</c>), so an OPEN never re-reads the environment and a run unit's answer cannot change under it
    /// mid-run. Lazy, not read at construction or at the reset: an unreadable value stops the run
    /// (<see cref="EnvironmentSetting.Switch"/>), and only a statement runs inside the activation boundary
    /// that reports the stop; the driver's <c>Init</c> runs before it.</summary>
    public bool KeyCheck => _keyCheck ??= ReadKeyCheck();

    /// <summary><see cref="KeyCheck"/>'s answer for this run unit; null until its first use.</summary>
    private bool? _keyCheck;

    /// <summary>On/off in <see cref="EnvironmentSetting.Switch"/>'s vocabulary; on when unset, because the check is the
    /// default and only an explicit request removes it; any other value stops the run.</summary>
    internal static bool ReadKeyCheck(string? value) => EnvironmentSetting.Switch(KeyCheckVariable, value, whenUnset: true);

    private static bool ReadKeyCheck() => ReadKeyCheck(Environment.GetEnvironmentVariable(KeyCheckVariable));

    /// <summary>A new run unit (<see cref="FileRegistry.Reset"/>): the environment is read again at the first keyed registration
    /// (<see cref="KeyCheck"/>), and no registration is under way.</summary>
    public void Clear()
    {
        _keyCheck = null;
        _alternateKeysDescribed = null;
    }

    // ── The clauses that follow a registration ──────────────────────────────────────────────────────────────

    /// <summary>Declare a SELECTed file's record area NATIONAL (§2023:14.9.30.4 GR15; emitted right after
    /// registration, only for a file whose record area is of category national). It changes the
    /// short-record pad from the alphanumeric space to the national one.</summary>
    public void RegisterNationalArea(string name)
    {
        if (registry.Connectors.TryGetValue(name, out var c)) c.Area.National = true;
    }

    /// <summary>Declare that the file's RECORD clause has a DEPENDING phrase (§2023:14.9.51.4 GR21/GR22; emitted right after
    /// registration, only for such a file): its line sequential records are written at data-name-1's
    /// length, so the connector never trims their trailing spaces.</summary>
    public void RegisterRecordLengthFromDepending(string name)
    {
        if (registry.Connectors.TryGetValue(name, out var c)) c.Area.LengthFromDepending = true;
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
        if (registry.Connectors.TryGetValue(name, out var c)) c.InputOutputAreas = areas;
    }

    /// <summary>Declare the file's X3.23-1985 RERUN clause of the integer-1 RECORDS form (§1985:VII.2.12.4 GR2 d: the rerun
    /// information is written on the device of implementor-name-1 "whenever integer-1 records of file-name-2 have been
    /// processed"), emitted right after registration for exactly the files such a clause names. The compiler
    /// registers no clause whose integer-1 is zero, so a value below 1 here is a broken caller.</summary>
    public void RegisterRerunRecords(string name, long every, string device, string file)
    {
        ArgumentOutOfRangeException.ThrowIfLessThan(every, 1);
        if (registry.Connectors.TryGetValue(name, out var c)) c.RerunRecords = new RerunRecordsPoint(every, device, file);
    }

    /// <summary>Declare the file's §2023:13.18.13 CODE-SET conversion (§2023:13.18.13.4 GR2: the coded character set used
    /// to represent data on the storage medium, established at OPEN and constant thereafter).
    /// <paramref name="toNative"/> is §2023:12.3.7.4 GR7 i's correspondence (the native character each medium code
    /// unit represents) which the compiler computed from the named alphabet's coded character set.</summary>
    public void RegisterCodeSet(string name, char[] toNative)
    {
        if (registry.Connectors.TryGetValue(name, out var c)) c.CodeSet = new CodeSetConversion(toNative);
    }

    /// <summary>Declare the national alphabet of the file's §2023:13.18.13 CODE-SET clause where it is not the native UTF-16
    /// (<see cref="NationalCodeSetConversion"/>).</summary>
    public void RegisterNationalCodeSet(string name, NationalMediumCode code)
    {
        if (registry.Connectors.TryGetValue(name, out var c)) c.NationalCodeSet = new NationalCodeSetConversion(code);
    }

    /// <summary>Declare the file's record format (§2023:13.18.24 FORMAT clause; §2023:13.18.51 SELECT WHEN clause): the
    /// translation of each record between the record area and the medium, item by item over the selected record description
    /// entry. A file with a record format carries its CODE-SET alphabet in it (<see cref="RecordFormat"/>), never in
    /// <see cref="FileConnector.CodeSet"/>, which converts a record whole. Only a sequential connector has records to translate:
    /// FORMAT belongs to the sequential file description entry (§2023:13.4.5.2 Format 1) and a record that SELECT WHEN selects
    /// for the CODE-SET clause is a sequential file's too.
    /// <para>A file with no record description entry (<see cref="RecordFormat.ByStatementOperand"/>) adds the plans of the registering program's operands to the
    /// ones the connector holds: an EXTERNAL connector is shared by every program that describes the file (§2023:13.18.22.4 GR4a), and a statement of one of them
    /// still names the entry of its own operand when another program registered last.</para>
    /// <para>The operand entries of a file with a CODE-SET clause and neither a FORMAT clause nor a record description entry
    /// (<see cref="RecordFormat.OnlyConverts"/>) are held beside <see cref="FileConnector.CodeSet"/>, which still converts the record of every READ and of
    /// every WRITE or REWRITE that names no entry.</para></summary>
    public void RegisterRecordFormat(string name, RecordFormat format)
    {
        if (!registry.Connectors.TryGetValue(name, out var c)) return;
        var sequential = c as SequentialConnector ?? throw new InvalidOperationException($"file '{name}' is not sequential: a FORMAT or SELECT WHEN record translation is the sequential file description entry's (ISO §2023:13.4.5.2)");
        if (format.ByStatement && (format.OnlyConverts ? sequential.OperandItems : sequential.Format) is { ByStatement: true } held) held.AdoptOperandPlans(format);
        else if (format.OnlyConverts) sequential.OperandItems = format;
        else sequential.Format = format;
    }

    /// <summary>Declare the SELECT WHEN selector of the file's record format (§2023:13.18.51.4 GR3): the compiled evaluation of the
    /// clauses' conditions over an internal image, in the order the record description entries are written.</summary>
    public void RegisterRecordSelector(string name, Func<string, int> selector)
    {
        if (registry.Connectors.TryGetValue(name, out var c) && c is SequentialConnector { Format: { } format }) format.Select = selector;
    }
}
