// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics.CodeAnalysis;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The static file-I/O facade the WiseOwl COBOL backend emits calls to: a pure DELEGATOR onto the one
/// <see cref="FileRegistry"/> (polymorphic connector dispatch). The compiler registers every
/// SELECTed file at program start, then emits a verb call per file statement; the connector owns the ISO §2023:9.1.13
/// status machine. Records cross this boundary as their <b>character image</b> (a <see cref="string"/>): the
/// typed record ↔ image conversion is in the generated code, keeping the substrate typed. The facade stays
/// because it is the emitted surface; the registry instance is the run unit's
/// (<c>RunUnit.Current.Files</c>, established lazily as the ambient run unit).
/// </summary>
[GeneratedCodeCallable]
public static class CobolFile
{
    private static FileRegistry _reg => RunUnit.Current.Files;

    /// <summary>Reset the file registry (emitted once at program start).</summary>
    [GeneratedCodeCallable]
    public static void Init() => _reg.Reset();

    /// <summary>Mint a unique per-object connector key for an instance file (one connector per object, ISO §2023:9.3.1).</summary>
    /// <param name="baseKey">The key of the file in the factory or instance definition.</param>
    [GeneratedCodeCallable]
    public static string MintInstanceKey(string baseKey) => _reg.MintInstanceKey(baseKey);

    /// <summary>Register a SELECTed sequential file (emitted at program start, one per SELECT); the host path is
    /// resolved from the ASSIGN target by <see cref="ResolveHostPath"/>. See <see cref="FileRegistration.Register"/>.</summary>
    /// <param name="cobolName">The key the file connector gets in the run unit's registry.</param>
    /// <param name="assignTarget">The value of the ASSIGN clause.</param>
    /// <param name="recordWidth">The size of the record area, in bytes.</param>
    /// <param name="lineSequential">Whether the file is LINE SEQUENTIAL.</param>
    /// <param name="optional">Whether the SELECT clause has the OPTIONAL phrase.</param>
    /// <param name="varyMin">The fewest bytes of a record, or -1 for a file of fixed-length records.</param>
    /// <param name="varyMax">The most bytes of a record, or -1 for a file of fixed-length records.</param>
    /// <param name="selectName">The file-name as the SELECT clause spells it; null takes the end of the key.</param>
    /// <param name="edition">The edition of the describing element, as its year.</param>
    /// <param name="recordMax">The maximum record size of the RECORD clause where it is above
    /// <paramref name="recordWidth"/>, else 0.</param>
    /// <param name="printFile">Whether a WRITE of the element has the ADVANCING phrase for the file.</param>
    [GeneratedCodeCallable]
    public static void Register(string cobolName, string assignTarget, int recordWidth, bool lineSequential,
        bool optional, int varyMin = -1, int varyMax = -1, string? selectName = null, int edition = 2023,
        int recordMax = 0, bool printFile = false)
        => _reg.Registration.Register(cobolName, assignTarget, recordWidth, lineSequential, optional, varyMin, varyMax, selectName, edition, recordMax, printFile);

    /// <summary>Register a SELECTed REPORT FILE: a file with no record description (§2023:13.4.5.3 SR8), whose width is
    /// the widest report line; see <see cref="FileRegistration.RegisterReport"/>.</summary>
    /// <param name="cobolName">The key the file connector gets in the run unit's registry.</param>
    /// <param name="assignTarget">The value of the ASSIGN clause.</param>
    /// <param name="lineWidth">The width of the widest report line, in characters.</param>
    /// <param name="optional">Whether the SELECT clause has the OPTIONAL phrase.</param>
    /// <param name="selectName">The file-name as the SELECT clause spells it; null takes the end of the key.</param>
    /// <param name="edition">The edition of the describing element, as its year.</param>
    [GeneratedCodeCallable]
    public static void RegisterReport(string cobolName, string assignTarget, int lineWidth, bool optional,
        string? selectName = null, int edition = 2023)
        => _reg.Registration.RegisterReport(cobolName, assignTarget, lineWidth, optional, selectName, edition);

    /// <summary>Register a SELECTed RELATIVE file (emitted at program start).</summary>
    /// <param name="cobolName">The key the file connector gets in the run unit's registry.</param>
    /// <param name="assignTarget">The value of the ASSIGN clause.</param>
    /// <param name="recordWidth">The size of the record area, in bytes.</param>
    /// <param name="optional">Whether the SELECT clause has the OPTIONAL phrase.</param>
    /// <param name="accessMode">The ACCESS MODE of the file.</param>
    /// <param name="relativeKeyDigits">The number of digits of the RELATIVE KEY item, 0 without the clause.</param>
    /// <param name="varyMin">The fewest bytes of a record, or -1 for a file of fixed-length records.</param>
    /// <param name="varyMax">The most bytes of a record, or -1 for a file of fixed-length records.</param>
    /// <param name="selectName">The file-name as the SELECT clause spells it; null takes the end of the key.</param>
    /// <param name="edition">The edition of the describing element, as its year.</param>
    [GeneratedCodeCallable]
    public static void RegisterRelative(string cobolName, string assignTarget, int recordWidth, bool optional,
        FileAccessMode accessMode, int relativeKeyDigits, int varyMin = -1, int varyMax = -1, string? selectName = null,
        int edition = 2023)
        => _reg.Registration.RegisterRelative(cobolName, assignTarget, recordWidth, optional, accessMode, relativeKeyDigits,
            varyMin, varyMax, selectName, edition);

    /// <summary>Register a SELECTed INDEXED file (emitted at program start).</summary>
    /// <param name="cobolName">The key the file connector gets in the run unit's registry.</param>
    /// <param name="assignTarget">The value of the ASSIGN clause.</param>
    /// <param name="recordWidth">The size of the record area, in bytes.</param>
    /// <param name="optional">Whether the SELECT clause has the OPTIONAL phrase.</param>
    /// <param name="accessMode">The ACCESS MODE of the file.</param>
    /// <param name="primeKey">The byte windows of the prime record key, one for each of its data items.</param>
    /// <param name="varyMin">The fewest bytes of a record, or -1 for a file of fixed-length records.</param>
    /// <param name="varyMax">The most bytes of a record, or -1 for a file of fixed-length records.</param>
    /// <param name="primeCollation">The collating sequence of the prime key, or null for the native one.</param>
    /// <param name="primeNational">Whether that sequence is a national one.</param>
    /// <param name="selectName">The file-name as the SELECT clause spells it; null takes the end of the key.</param>
    /// <param name="edition">The edition of the describing element, as its year.</param>
    [GeneratedCodeCallable]
    public static void RegisterIndexed(string cobolName, string assignTarget, int recordWidth, bool optional,
        FileAccessMode accessMode, KeySegment[] primeKey, int varyMin = -1, int varyMax = -1,
        CobolCollation? primeCollation = null, bool primeNational = false, string? selectName = null, int edition = 2023)
        => _reg.Registration.RegisterIndexed(cobolName, assignTarget, recordWidth, optional, accessMode, primeKey,
            varyMin, varyMax, primeCollation, primeNational, selectName, edition);

    /// <summary>The SELECT-spelled name of a registered connector (ISO §2023:15.28.4 RV1c/r2b): the
    /// no-argument FUNCTION EXCEPTION-FILE's display of the last-exception connector.</summary>
    internal static string SelectNameOf(string cobolName) => _reg.SelectNameOf(cobolName);

    /// <summary>Register one ALTERNATE RECORD KEY (§2023:12.4.5.6) by its byte windows (<see cref="KeySegment"/>, one per
    /// data-name-2 of the SOURCE phrase, §2023:12.4.5.6.4 GR2), in declaration order, with its optional §2023:12.4.5.7
    /// collating sequence (null = native ordinal; <paramref name="national"/> when it is a national one, declared for a key of
    /// class national) and §2023:12.4.5.6.4 GR6 SUPPRESS WHEN value. A window that
    /// follows a variable-length member carries its record type's layout.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="key">The byte windows of the key, one for each of its data items.</param>
    /// <param name="duplicates">Whether the clause has the DUPLICATES phrase.</param>
    /// <param name="collation">The collating sequence of the key, or null for the native one.</param>
    /// <param name="national">Whether that sequence is a national one.</param>
    /// <param name="suppress">The value for which a record gets no entry under the key, or null without the SUPPRESS
    /// phrase.</param>
    [GeneratedCodeCallable]
    public static void AddAlternateKey(string name, KeySegment[] key, bool duplicates, CobolCollation? collation = null,
        bool national = false, string? suppress = null)
        => _reg.Registration.AddAlternateKey(name, key, duplicates, collation, national, suppress);

    // Every OPEN entry carries the executing element's own ASSIGN specification and LINAGE PAGE, and none of
    // the three parameters has a default: ISO §2023:12.4.5.3 GR3 a)/b) and §2023:13.18.34.4 GR6b both name the runtime
    // element that executes the statement, and one file connector can be described by several of them (an
    // EXTERNAL file connector is one object per run unit, §2023:13.18.22.4 GR4 a; a RECURSIVE unit's is unit-scoped
    // across activations, §2023:8.6.4). Requiring the arguments makes an emitter path that forgets them a compile
    // error rather than a silent wrong file or wrong page, so the connector holds neither.
    //   assign, data-name-1's CONTENT when assignDynamic, else literal-1 / device-name-1's value.
    //   assignDynamic, the executing element's file control entry writes the USING phrase (GR3 b).
    //   page, the executing element's LINAGE operand values, or null when its FD has no LINAGE clause.
    /// <summary>OPEN INPUT for the file (ISO §2023:14.9.27).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="assign">The file's ASSIGN value in the executing element: the content of data-name-1 when
    /// <paramref name="assignDynamic"/> is true, else the value of the literal or device-name.</param>
    /// <param name="assignDynamic">Whether the element's file control entry has the USING phrase.</param>
    /// <param name="page">Reads the element's LINAGE operands; null when its file description entry has no LINAGE
    /// clause.</param>
    [GeneratedCodeCallable]
    public static void OpenInput(string name, string assign, bool assignDynamic, Func<LinagePage>? page)
        => _reg.Open(name, FileOpenMode.Input, assign, assignDynamic, page);
    /// <summary>OPEN OUTPUT for the file (ISO §2023:14.9.27).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="assign">The file's ASSIGN value in the executing element: the content of data-name-1 when
    /// <paramref name="assignDynamic"/> is true, else the value of the literal or device-name.</param>
    /// <param name="assignDynamic">Whether the element's file control entry has the USING phrase.</param>
    /// <param name="page">Reads the element's LINAGE operands; null when its file description entry has no LINAGE
    /// clause.</param>
    [GeneratedCodeCallable]
    public static void OpenOutput(string name, string assign, bool assignDynamic, Func<LinagePage>? page)
        => _reg.Open(name, FileOpenMode.Output, assign, assignDynamic, page);
    /// <summary>OPEN EXTEND for the file (ISO §2023:14.9.27).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="assign">The file's ASSIGN value in the executing element: the content of data-name-1 when
    /// <paramref name="assignDynamic"/> is true, else the value of the literal or device-name.</param>
    /// <param name="assignDynamic">Whether the element's file control entry has the USING phrase.</param>
    /// <param name="page">Reads the element's LINAGE operands; null when its file description entry has no LINAGE
    /// clause.</param>
    [GeneratedCodeCallable]
    public static void OpenExtend(string name, string assign, bool assignDynamic, Func<LinagePage>? page)
        => _reg.Open(name, FileOpenMode.Extend, assign, assignDynamic, page);
    /// <summary>OPEN I-O for the file (ISO §2023:14.9.27).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="assign">The file's ASSIGN value in the executing element: the content of data-name-1 when
    /// <paramref name="assignDynamic"/> is true, else the value of the literal or device-name.</param>
    /// <param name="assignDynamic">Whether the element's file control entry has the USING phrase.</param>
    /// <param name="page">Reads the element's LINAGE operands; null when its file description entry has no LINAGE
    /// clause.</param>
    [GeneratedCodeCallable]
    public static void OpenIO(string name, string assign, bool assignDynamic, Func<LinagePage>? page)
        => _reg.Open(name, FileOpenMode.IO, assign, assignDynamic, page);

    /// <summary>The one written-form OPEN entry for a file-name carrying a §2023:14.9.27.2 TAPE phrase: WITH NO
    /// REWIND (the OPEN twin of <see cref="CloseNoRewind"/>) and COBOL-85's REVERSED. It takes the mode rather
    /// than splitting into mode-specific entries because neither phrase's effect depends on which admitted mode
    /// was written, and it takes the phrase as one enum rather than a bool per phrase for the reason
    /// <see cref="OpenTapePhrase"/> states: with a parameter per phrase, one phrase can be passed and another
    /// dropped. The medium determination itself belongs to
    /// <see cref="PhysicalFileCategory"/>, not to this facade.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="mode">The open mode the statement names.</param>
    /// <param name="tape">The phrase the file-name has.</param>
    /// <param name="assign">The file's ASSIGN value in the executing element: the content of data-name-1 when
    /// <paramref name="assignDynamic"/> is true, else the value of the literal or device-name.</param>
    /// <param name="assignDynamic">Whether the element's file control entry has the USING phrase.</param>
    /// <param name="page">Reads the element's LINAGE operands; null when its file description entry has no LINAGE
    /// clause.</param>
    [GeneratedCodeCallable]
    public static void OpenTape(string name, FileOpenMode mode, OpenTapePhrase tape, string assign,
        bool assignDynamic, Func<LinagePage>? page)
        => _reg.OpenTape(name, mode, tape, assign, assignDynamic, page);

    /// <summary>CLOSE the file (emitted for each closed file-name).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    [GeneratedCodeCallable]
    public static void Close(string name) => _reg.Close(name);

    /// <summary>The guard of a program's IMPLICIT CLOSE (CANCEL §2023:14.9.5.4 GR9 / §1985:X.5.3.4 GR10, and the INITIAL
    /// program's return, §2023:14.9.18.4 GR2 / §1985:X.5.4.4 GR3): the implicit CLOSE is executed only for a connector
    /// "that is open", so a closed one is skipped, never stamped '42', and so is a name the registry does
    /// not hold. The CLOSE itself is the explicit CLOSE's own emitted sequence.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    [GeneratedCodeCallable]
    public static bool IsOpen(string name) => _reg.IsOpen(name);

    /// <summary>The CLOSE of a file a terminated SORT left open (<see cref="FileRegistry.CloseLeftOpen"/>).</summary>
    internal static void CloseLeftOpen(string name) => _reg.CloseLeftOpen(name);

    /// <summary>CLOSE … WITH LOCK: close, then prevent reopen (a subsequent OPEN is status 38).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    [GeneratedCodeCallable]
    public static void CloseWithLock(string name) => _reg.CloseWithLock(name);

    /// <summary>CLOSE … REEL/UNIT: Table 14's <c>CLOSE UNIT</c> row (§2023:14.9.6.4 GR3); on the Non-unit medium
    /// symbol e, the file staying open with status 07 (42 when it was not open).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    [GeneratedCodeCallable]
    public static void CloseReelUnit(string name) => _reg.CloseReelUnit(name);

    /// <summary>CLOSE … REEL/UNIT FOR REMOVAL: Table 14's own <c>CLOSE UNIT FOR REMOVAL</c> row; its Non-unit
    /// cell is the same symbol e, its (b)/(c) cells add symbol d.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    [GeneratedCodeCallable]
    public static void CloseReelUnitForRemoval(string name) => _reg.CloseReelUnitForRemoval(name);

    /// <summary>CLOSE … WITH NO REWIND: Table 14's <c>CLOSE WITH NO REWIND</c> row; on the Non-unit medium the
    /// cell is c,g, so the file is closed and a successful close reports '07' (§2023:9.1.13.2 GR6). The medium
    /// determination itself belongs to <see cref="PhysicalFileCategory"/>, not to this facade.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    [GeneratedCodeCallable]
    public static void CloseNoRewind(string name) => _reg.CloseNoRewind(name);

    // And every WRITE entry carries the executing element's LINAGE PAGE, for the same reason and with the same
    // no-default discipline: §2023:13.18.34.4 GR6b 2 and 3 read the operand values during a WRITE statement (the
    // ADVANCING PAGE one and the one that causes a page overflow) so the values belong to the element executing
    // that WRITE. `null` says the FD referenced by this statement has no LINAGE clause at all.

    /// <summary>Plain <c>WRITE record</c> (ISO §2023:14.9.51); <paramref name="length"/> is the varying-record length
    /// (ISO §2023:13.18.43.4 GR13a), -1 = the record's own size.</summary>
    internal static void Write(string name, string image, int length, Func<LinagePage>? page)
        => _reg.Write(name, image, length, page);

    /// <summary><c>WRITE record {BEFORE|AFTER} ADVANCING {n LINES | PAGE}</c>; <paramref name="lines"/> = -1 is PAGE.</summary>
    internal static void WriteAdvancing(string name, string image, int lines, bool before, Func<LinagePage>? page)
        => _reg.WriteAdvancing(name, image, lines, before, page);

    /// <summary>Take the print device of the connector of <paramref name="name"/> for <paramref name="holder"/>, a report of the
    /// file (<see cref="FileConnector.ClaimPrintDevice"/>).</summary>
    internal static void ClaimPrintDevice(string name, IPrintLineHolder holder) => _reg.ClaimPrintDevice(name, holder);

    /// <summary>Whether the line the print device stands on is <paramref name="holder"/>'s
    /// (<see cref="FileConnector.OpenLineHolder"/>).</summary>
    internal static bool OpenLineIsOf(string name, IPrintLineHolder holder) => _reg.OpenLineIsOf(name, holder);

    /// <summary>The line just written is <paramref name="holder"/>'s (<see cref="FileConnector.OpenLineHolder"/>).</summary>
    internal static void SetOpenLineHolder(string name, IPrintLineHolder holder) => _reg.SetOpenLineHolder(name, holder);

    /// <summary>Write a print line of a report and the blank lines above it (<see cref="SequentialConnector.WriteReportLine"/>).</summary>
    internal static void WriteReportLine(string name, string line, int blankLines, string blankLine) =>
        _reg.WriteReportLine(name, line, blankLines, blankLine);

    // No ungoverned READ / REWRITE / BEFORE-AND-AFTER-WRITE entry exists on this facade, and none may
    // be added: the emitted code reaches those verbs only through ReadShared / RewriteShared /
    // WriteShared, which decide record-lock governance where the OPEN statement's own SHARING phrase is visible
    // (§2023:9.1.15) and govern every connector, a miss on the posture map is §2023:12.4.5.9.4 GR1b 2.'s implementor
    // default, not an ungoverned path. The physical bodies live on the connectors, reached from
    // those governed entries. `Write` and `WriteAdvancing`
    // are the physical layer the runtime's own report writer and the unit tests drive directly.

    /// <summary>The file's LINAGE-COUNTER register (ISO §2023:8.4.3.14 / §2023:13.18.34.4 GR7).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    [GeneratedCodeCallable]
    public static long LinageCounter(string name) => _reg.LinageCounter(name);

    /// <summary>The end-of-page condition of the file's most recent WRITE (ISO §2023:14.9.51.4 GR26a/b).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    [GeneratedCodeCallable]
    public static bool EndOfPage(string name) => _reg.EndOfPage(name);

    /// <summary>The length of the most recently read record (ISO §2023:13.18.43.4 GR15).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    [GeneratedCodeCallable]
    public static int LastReadLength(string name) => _reg.LastReadLength(name);

    /// <summary>The number of bytes in the record the most recent successful READ read, before a record longer than the maximum
    /// size is truncated (ISO §2023:14.9.30.4 GR14): the size the implicit release of SORT and MERGE tests
    /// (§2023:14.9.40.4 GR12 b), §2023:14.9.24.4 GR7 b)).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    [GeneratedCodeCallable]
    public static int RecordReadLength(string name) => _reg.RecordReadLength(name);

    /// <summary>The record the most recent successful READ made available, at its own length: what an
    /// out-of-line record of the area receives (docs/conformance/3 D-FRA).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    [GeneratedCodeCallable]
    public static string CurrentRecord(string name) => _reg.CurrentRecord(name);

    /// <summary>The extent table <see cref="CurrentRecord"/> was sent with, where each variable-length component of
    /// the variable-length group that wrote it ended (docs/conformance/3 D-FRA (v)); null when
    /// the record carries none. An out-of-line variable-length group record decomposes the current record by it.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    [GeneratedCodeCallable]
    public static RecordExtents? CurrentRecordExtents(string name) => _reg.CurrentRecordExtents(name);

    /// <summary>A READ whose just-landed record has an OCCURS DEPENDING ON item that makes it exceed the file
    /// description's maximum is unsuccessful with '34' (§2023:9.1.13.6 item 4 b)), see
    /// <see cref="GovernedStatement.ReadExceedsRecordMaximum"/>. Returns the status.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    [GeneratedCodeCallable]
    public static string ReadExceedsRecordMaximum(string name) => _reg.ReadExceedsRecordMaximum(name);

    /// <summary>The logical record a WRITE, REWRITE or RELEASE releases, at its released length, what the
    /// "also available as a record of other files referenced in the same SAME RECORD AREA clause" rule makes
    /// available in the other records of the area (§2023:14.9.51.4 GR4, §2023:14.9.35.4 GR6, §2023:14.9.32.4 GR3):
    /// the record-area image cut to the §2023:13.18.43.4 GR13a length when a DEPENDING ON item names one
    /// (<paramref name="length"/> ≥ 0), else the image itself (GR13 b)/c), a record of its own size). A length past
    /// the image releases the image: a record cannot be longer than the area it was released from, so there is
    /// nothing to pad (and a byte-level pad would be wrong for a national area).</summary>
    /// <param name="image">The image of the record area.</param>
    /// <param name="length">The record's length in bytes, or below 0 when no DEPENDING ON item gives it.</param>
    [GeneratedCodeCallable]
    public static string ReleasedRecord(string image, int length) =>
        length < 0 || length >= image.Length ? image : image[..length];

    /// <summary>The file's current FILE STATUS two-character code (ISO §2023:9.1.13). A name that was never registered throws.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    [GeneratedCodeCallable]
    public static string Status(string name) => _reg.Status(name);

    /// <summary>The generated I-O hook invokes a USE procedure <paramref name="name"/>'s I-O status selected, inside the returned
    /// scope: every selection of a file's USE procedure (the file-name and open-mode tiers <c>UseTierEmitter</c> renders for
    /// <c>__IoCheck</c>, <c>__IoCheckEc</c> and <c>__RunGlobalUse</c>, and the EC-I-O tier behind them in <c>__IoCheckEc</c>). It
    /// changes nothing: the declarative that starts inside the scope names the file on the I-O status trace's <c>enter</c> event
    /// (<see cref="IoStatusTrace"/>), which tells the USE procedure that applies to a status from a later, unrelated one.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    [GeneratedCodeCallable]
    public static UseSelection UseSelected(string name) =>
        IoStatusTrace.On ? _reg.TraceUseSelected(name) : default;

    /// <summary>The EC-I-O level-3 exception-name the file's last I-O operation set to exist, or null: the
    /// generated <c>__IoCheckEc</c> hook's source for the raised name (ISO §2023:9.1.13.1 + the rules that name their
    /// own condition; see <see cref="FileRegistry.IoConditionName"/>).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    [GeneratedCodeCallable]
    public static string? IoConditionName(string name) => _reg.IoConditionName(name);

    /// <summary>The abnormal termination of a fatal I-O status nothing covers (Annex A.1 item 103):
    /// the generated hook calls this only when the file's status is fatal (§2023:9.1.13.1: first digit 3, 4, 7, or a
    /// fatal 9x), the file has no FILE STATUS clause and no USE procedure ran, so the run unit ends
    /// (§2023:14.6.12 abnormal termination) with a message naming the condition, the statement, the file and the status, and the
    /// rule in the executing element's edition (<see cref="FileRegistry.UncoveredFatalStatusRule"/>).
    /// <c>Dispatched</c> is set because nothing remains to dispatch: no enclosing exception-checking guard may
    /// select a handler for a condition that checking never enabled.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="statement">The name of the statement, for the message.</param>
    [GeneratedCodeCallable]
    public static void TerminateOnUncoveredFatalStatus(string name, string statement)
    {
        string status = _reg.Status(name);
        string detail = $"I-O status {status} on {_reg.SelectNameOf(name)} ({statement}); the file has no FILE STATUS clause and no USE procedure applies ({_reg.UncoveredFatalStatusRule(name)})";
        // COBOL-85 has no exception conditions, so the report names none: its I-O status paragraph leaves the action to the
        // implementor (§1985:VII.1.3.5 p3, VIII.1.3.4 p3, IX.1.3.4 p3), and the run unit ends on the status and file alone.
        if (RunUnit.Current.Exceptions.IsCobol85) throw new Exceptions.CobolImplementorFatalException(detail);
        throw new Exceptions.CobolFatalException(_reg.IoConditionName(name) ?? "EC-I-O", detail) { Dispatched = true };
    }

    /// <summary>The mode a USE open-mode switch selects on (<see cref="OpenModeMachine.UseModeView"/>); <paramref name="declaredModes"/> is
    /// a bit mask of the mode ordinals the unit has a procedure for.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="declaredModes">One bit for each <see cref="FileOpenMode"/> that has a procedure.</param>
    [GeneratedCodeCallable]
    public static int UseModeOf(string name, int declaredModes) => _reg.UseModeOf(name, declaredModes);

    /// <summary>The EC-I-O checking that WHEN phrases naming an open mode enable for a file (ISO §2023:14.9.28.4 GR14, GR17): <paramref name="mask"/>, the names'
    /// <c>ExceptionCatalog.IoBit</c> bits, when the file is in one of <paramref name="modes"/> or being opened in one by the rule that selects the phrase
    /// (<see cref="UseModeOf"/>), and none otherwise. A statement's hook asks it before any procedure runs, which could change the mode.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="modes">One bit for each <see cref="FileOpenMode"/> a WHEN phrase names.</param>
    /// <param name="mask">The exception-names the phrases check for.</param>
    [GeneratedCodeCallable]
    public static int CheckedInModes(string name, int modes, int mask) =>
        _reg.UseModeOf(name, modes) is >= 0 and var mode && (modes >> mode & 1) != 0 ? mask : 0;

    /// <summary>An OPEN statement begins on a file in <paramref name="mode"/> (§2023:14.9.49.4 GR6 b)-e), "in the process of being
    /// opened"): emitted before the OPEN, paired with <see cref="EndModeScope"/> after the statement's USE hook.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="mode">The open mode the statement names.</param>
    [GeneratedCodeCallable]
    public static void BeginOpen(string name, FileOpenMode mode) => _reg.BeginOpen(name, mode);

    /// <summary>A CLOSE statement begins on a file (§2023:14.9.49.4 GR6 b)-e): the file stays in the mode it was open in for the
    /// statement's whole execution): emitted before the CLOSE, paired with <see cref="EndModeScope"/> after the statement's USE hook.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    [GeneratedCodeCallable]
    public static void BeginClose(string name) => _reg.BeginClose(name);

    /// <summary>The OPEN (<see cref="BeginOpen"/>) or CLOSE (<see cref="BeginClose"/>) statement ends, its USE procedure run.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    [GeneratedCodeCallable]
    public static void EndModeScope(string name) => _reg.EndModeScope(name);

    /// <summary>How often the file's I-O status has been set. A statement's guard reads it where the input-output operation begins, and
    /// compares when an exception condition leaves the statement (ISO §2023:9.1.13.1).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    [GeneratedCodeCallable]
    public static int StatusUpdates(string name) => _reg.StatusUpdates(name);

    /// <summary>An exception condition left an input-output statement on this file, which began when <see cref="StatusUpdates"/> was
    /// <paramref name="before"/>: the I-O status is the statement's own afterwards (ISO §2023:9.1.13.1), and the answer is whether the guard stores it into
    /// the FILE STATUS item. False when the operation had not begun (<paramref name="before"/> negative). <paramref name="positions"/>: the statement is a READ
    /// or START.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="before">The answer of <see cref="StatusUpdates"/> where the operation began, or below 0 when it had not
    /// begun.</param>
    /// <param name="positions">Whether the statement is a READ or START.</param>
    [GeneratedCodeCallable]
    public static bool EndAtCondition(string name, int before, bool positions) => _reg.EndAtCondition(name, before, positions);

    /// <summary>The open mode of a connector that IS OPEN, null otherwise (ISO §2023:9.1.4) -- the
    /// §2023:14.9.21.4 GR3 report-file-mode test. See <see cref="OpenModeMachine.OpenModeIfOpen"/> for why this is
    /// not the USE mode view (<see cref="UseModeOf"/>).</summary>
    internal static FileOpenMode? OpenModeIfOpen(string name) => _reg.OpenModeIfOpen(name);

    /// <summary>Stage the RELATIVE KEY item's value for the next keyed verb.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="rrn">The 1-based relative record number.</param>
    [GeneratedCodeCallable]
    public static void SetRelativeKey(string name, long rrn) => _reg.SetRelativeKey(name, rrn);

    /// <summary>The RRN last made available/released (§2023:14.9.30.4 GR25 / §2023:14.9.51.4 GR29a).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    [GeneratedCodeCallable]
    public static long RelativeSlot(string name) => _reg.RelativeSlot(name);

    /// <summary>START on a relative file (§2023:14.9.41.4 GR8-GR12).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="op">The relation, one of <c>==</c>, <c>&gt;</c>, <c>&gt;=</c>, <c>&lt;</c> and <c>&lt;=</c>.</param>
    /// <param name="rrn">The relative record number to compare with.</param>
    [GeneratedCodeCallable]
    public static string StartRelative(string name, string op, long rrn) => _reg.StartRelative(name, op, rrn);

    /// <summary>START on an indexed file (§2023:14.9.41.4 GR13-GR17); <paramref name="keyedRecordImage"/> is the RECORD
    /// AREA, which GR17 a) makes the source of the search key.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="keyIndex">The 0-based index of the alternate key, or -1 for the prime key.</param>
    /// <param name="op">The relation, one of <c>==</c>, <c>&gt;</c>, <c>&gt;=</c>, <c>&lt;</c> and <c>&lt;=</c>.</param>
    /// <param name="keyedRecordImage">The image of the record area, which holds the key.</param>
    /// <param name="length">How much of the key is compared.</param>
    /// <param name="areaExtents">The extent table of the record image when it is a variable-length group's, or null.</param>
    [GeneratedCodeCallable]
    public static string StartIndexed(string name, int keyIndex, string op, string keyedRecordImage, StartKeyLength length,
        RecordExtents? areaExtents = null)
        => _reg.StartIndexed(name, keyIndex, op, keyedRecordImage, length, areaExtents);

    /// <summary>START FIRST/LAST (COBOL-2002+; §2023:14.9.41.4 GR11/GR12), either keyed organization.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="last">Whether the phrase is LAST and not FIRST.</param>
    [GeneratedCodeCallable]
    public static string StartFirstLast(string name, bool last) => _reg.StartFirstLast(name, last);

    /// <summary>DELETE FILE (§2023:14.9.10 Format 2, COBOL-2023); <paramref name="overridden"/> is the GR18 OVERRIDE
    /// phrase, which suppresses the fixed-file-attribute match.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="overridden">Whether the statement has the OVERRIDE phrase.</param>
    [GeneratedCodeCallable]
    public static string DeleteFile(string name, bool overridden = false) => _reg.DeleteFile(name, overridden);

    /// <summary>FUNCTION EXCEPTION-FILE(file-connector-name) (ISO §2023:15.28.4 RV2): the named connector's I-O status +
    /// SELECT-spelled name, or two spaces when never opened/attempted/accessed.</summary>
    internal static string ExceptionFile(string name) => _reg.ExceptionFile(name);

    /// <summary>Declare a SELECTed file's record area NATIONAL (§2023:14.9.30.4 GR15, the short-record fill is then
    /// the national space character).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    [GeneratedCodeCallable]
    public static void RegisterNationalArea(string name) => _reg.Registration.RegisterNationalArea(name);

    /// <summary>A record's image as the VALIDATE statement processes it (ISO §2023:14.9.50.4 GR8: "as though filled or extended on the right, as
    /// applicable, by spaces"): the character positions from <paramref name="length"/>, the record length the RECORD clause's DEPENDING item holds,
    /// to the end of <paramref name="image"/> are spaces, the national space where the record area is national (<see cref="RecordFill.Fit"/>, the one
    /// short-record fill). A length at or beyond the image leaves it as it is; a negative one fills the whole image.</summary>
    /// <param name="image">The image of the record area.</param>
    /// <param name="length">The record's length, in positions of the image.</param>
    /// <param name="national">Whether the record area is national.</param>
    [GeneratedCodeCallable]
    public static string FilledBeyond(string image, long length, bool national) =>
        length >= image.Length ? image : RecordFill.Fit(image[..(int)Math.Max(0, length)], image.Length, national);

    /// <summary>Declare a SELECTed file's RECORD clause as carrying a DEPENDING phrase, see
    /// <see cref="FileRegistration.RegisterRecordLengthFromDepending"/> (§2023:14.9.51.4 GR21/GR22).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    [GeneratedCodeCallable]
    public static void RegisterRecordLengthFromDepending(string name) => _reg.Registration.RegisterRecordLengthFromDepending(name);

    /// <summary>Register the file's RESERVE clause, its input-output area count (§2023:12.4.5.14.3 GR1), see
    /// <see cref="FileRegistration.RegisterReserve"/>.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="areas">The number of input-output areas, 1 or more.</param>
    [GeneratedCodeCallable]
    public static void RegisterReserve(string name, int areas) => _reg.Registration.RegisterReserve(name, areas);

    /// <summary>Register the file's RERUN clause of the integer-1 RECORDS form, X3.23-1985 §1985:VII.2.12.4 GR2 d, see
    /// <see cref="FileRegistration.RegisterRerunRecords"/>.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="every">The number of records between two reruns, 1 or more.</param>
    /// <param name="device">The device the rerun information is written on.</param>
    /// <param name="file">The file-name of the clause, whose records are counted.</param>
    [GeneratedCodeCallable]
    public static void RegisterRerunRecords(string name, long every, string device, string file) =>
        _reg.Registration.RegisterRerunRecords(name, every, device, file);

    // ── COMMIT AND ROLLBACK (ISO §2023:9.1.18), see TransactionControl ───────────────────────────────────

    private static TransactionControl _txn => RunUnit.Current.Transactions;

    /// <summary>Activate the executing element's APPLY COMMIT clause (§2023:12.4.6.3.4 GR5), see
    /// <see cref="TransactionControl.Activate"/>.</summary>
    /// <param name="owner">The program instance the clause is active for.</param>
    /// <param name="files">The keys of the connectors the clause names.</param>
    /// <param name="items">Answers where the clause's data items are now.</param>
    /// <param name="storeStatus">Stores the I-O status of a file into the element's FILE STATUS item; false when the element
    /// has none for it.</param>
    [GeneratedCodeCallable]
    public static void ActivateApplyCommit(object owner, string[] files, Func<CommitItem[]> items, Func<string, bool> storeStatus) =>
        _txn.Activate(owner, files, items, storeStatus);

    /// <summary>The element instance has been canceled or has returned as an INITIAL program, see
    /// <see cref="TransactionControl.Retire"/>.</summary>
    /// <param name="owner">The program instance.</param>
    [GeneratedCodeCallable]
    public static void RetireApplyCommit(object owner) => _txn.Retire(owner);

    /// <summary>The address <paramref name="to"/> for the based item now at <paramref name="from"/>, where checking for EC-FLOW-APPLY-COMMIT is
    /// enabled (§2023:12.4.6.3.4 GR6), see <see cref="TransactionControl.ChangeAddress"/>.</summary>
    /// <param name="from">The item's present address, or null.</param>
    /// <param name="width">The size of the item, in characters.</param>
    /// <param name="to">The new address.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer ChangeAddress(ManagedPointer? from, int width, ManagedPointer to) => _txn.ChangeAddress(from, width, to);

    /// <summary>The COMMIT statement (§2023:14.9.7), see <see cref="TransactionControl.Commit"/>.</summary>
    [GeneratedCodeCallable]
    public static string? Commit() => _txn.Commit();

    /// <summary>The ROLLBACK statement (§2023:14.9.36), see <see cref="TransactionControl.Rollback"/>.</summary>
    [GeneratedCodeCallable]
    public static string? Rollback() => _txn.Rollback();

    /// <summary>§2023:14.6.13.1.3 GR8's question, asked at the raise, see <see cref="TransactionControl.RollbackDueOnFatal"/>.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="checkingEnabled">Whether checking for the raised condition is on at the statement.</param>
    [GeneratedCodeCallable]
    public static string? RollbackDueOnFatal(string name, bool checkingEnabled) => _txn.RollbackDueOnFatal(name, checkingEnabled);

    /// <summary>§2023:14.6.13.1.3 GR8's unconditional ROLLBACK statement, see <see cref="TransactionControl.RollbackOnFatal"/>.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="status">The fatal I-O status the ROLLBACK is due for.</param>
    [GeneratedCodeCallable]
    public static void RollbackOnFatal(string name, string status) => _txn.RollbackOnFatal(name, status);

    /// <summary>A refused COMMIT or ROLLBACK on a file no element gives a FILE STATUS item: DOC-A.1-103's termination, for
    /// a file the executing element does not describe (its own files take their statement's exception processing).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="statement">The name of the statement, for the message.</param>
    [GeneratedCodeCallable]
    public static void TerminateOnRefusalWithoutStatusItem(string name, string statement)
    {
        if (!_txn.HasStatusItem(name)) TerminateOnUncoveredFatalStatus(name, statement);
    }

    /// <summary>Register the file's §2023:13.18.13 CODE-SET conversion, see
    /// <see cref="FileRegistration.RegisterCodeSet"/>.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="toNative">The native character for each code unit of the medium, indexed by the unit.</param>
    [GeneratedCodeCallable]
    public static void RegisterCodeSet(string name, char[] toNative) => _reg.Registration.RegisterCodeSet(name, toNative);

    /// <summary>Register the national alphabet of the file's CODE-SET clause (<see cref="FileRegistration.RegisterNationalCodeSet"/>).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="code">The national coded character set of the alphabet.</param>
    [GeneratedCodeCallable]
    public static void RegisterNationalCodeSet(string name, NationalMediumCode code) => _reg.Registration.RegisterNationalCodeSet(name, code);

    /// <summary>Declare a file's record format (<see cref="FileRegistration.RegisterRecordFormat"/>).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="format">The plans of the file's record description entries.</param>
    [GeneratedCodeCallable]
    public static void RegisterRecordFormat(string name, RecordFormat format) => _reg.Registration.RegisterRecordFormat(name, format);

    /// <summary>Name the operand entry the READ, WRITE or REWRITE about to execute translates its record by (<see cref="FileRegistry.NameOperandEntry"/>).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="entry">The key of the operand entry's plan.</param>
    [GeneratedCodeCallable]
    public static void NameOperandEntry(string name, string entry) => _reg.NameOperandEntry(name, entry);

    /// <summary>Whether the record description entry a file's SELECT WHEN clauses select for an image is national (<see cref="FileRegistry.SelectedRecordIsNational"/>).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="internalImage">The image of the record.</param>
    [GeneratedCodeCallable]
    public static bool SelectedRecordIsNational(string name, string internalImage) => _reg.SelectedRecordIsNational(name, internalImage);

    /// <summary>Declare a file's SELECT WHEN selector (<see cref="FileRegistration.RegisterRecordSelector"/>).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="selector">Answers the 0-based index of the entry the conditions choose for an image, or
    /// <see cref="RecordFormat.NoSelection"/>.</param>
    [GeneratedCodeCallable]
    public static void RegisterRecordSelector(string name, Func<string, int> selector) => _reg.Registration.RegisterRecordSelector(name, selector);

    /// <summary>Register a SELECTed file's declared SHARING / LOCK MODE (§2023:12.4.5.15/§2023:12.4.5.9). A null
    /// <paramref name="sharing"/> means the file control entry writes no SHARING clause, a LOCK MODE clause is not
    /// a sharing specification (§2023:9.1.15), so each OPEN gives the connector the
    /// <see cref="SharingPolicy.ImplementorDefaultSharing"/> of its open mode.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="sharing">The SHARING clause, or null without one.</param>
    /// <param name="lockMode">The LOCK MODE clause.</param>
    /// <param name="multiple">Whether the clause has the phrase WITH LOCK ON MULTIPLE RECORDS.</param>
    [GeneratedCodeCallable]
    public static void RegisterSharing(string name, FileSharing? sharing, FileLockMode lockMode, bool multiple)
        => _reg.Sharing.RegisterSharing(name, sharing, lockMode, multiple);

    /// <summary>OPEN with an explicit SHARING override and/or a RETRY phrase (§2023:14.9.27). <paramref name="tape"/>
    /// carries the independent per-file-name TAPE phrase, which a sharing-phrase OPEN may also write
    /// (§2023:14.9.27.2 prints both in one general format).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="mode">The open mode the statement names.</param>
    /// <param name="hasSharingOverride">Whether the statement has a SHARING phrase.</param>
    /// <param name="sharingOverride">That phrase; not read without one.</param>
    /// <param name="retryKind">The RETRY phrase of the statement.</param>
    /// <param name="retryAmount">The number in the phrase: attempts, or milliseconds for a time.</param>
    /// <param name="tape">The TAPE phrase of the file-name.</param>
    /// <param name="assign">The file's ASSIGN value in the executing element: the content of data-name-1 when
    /// <paramref name="assignDynamic"/> is true, else the value of the literal or device-name.</param>
    /// <param name="assignDynamic">Whether the element's file control entry has the USING phrase.</param>
    /// <param name="page">Reads the element's LINAGE operands; null when its file description entry has no LINAGE
    /// clause.</param>
    [GeneratedCodeCallable]
    public static void OpenShared(string name, FileOpenMode mode, bool hasSharingOverride, FileSharing sharingOverride,
        FileRetryKind retryKind, long retryAmount, OpenTapePhrase tape, string assign, bool assignDynamic, Func<LinagePage>? page)
        => _reg.OpenShared(name, mode, hasSharingOverride, sharingOverride, retryKind, retryAmount, tape,
            assign, assignDynamic, page);

    /// <summary>The one governed FORMAT-2 (random) keyed READ: relative and indexed (§2023:9.1.16 /
    /// §2023:14.9.30.4 GR9-GR12). Returns the I-O status; a record was made available iff it begins '0'.
    /// <paramref name="phrase"/> is the retention bracket (WITH LOCK / WITH NO LOCK) and
    /// <paramref name="ignoringLock"/> the independent IGNORING lock phrase (§2023:14.9.30.2's other bracket, GR12).
    /// A Format-1 read of any organization uses <see cref="ReadShared"/> instead.
    /// <para><paramref name="areaExtents"/> (here and on every entry below that takes a record-area image) is the
    /// record area's extent table when the record is a variable-length group (D-FRA (v)): what
    /// frames the written record, and what locates a key the record's variable-length members precede.</para></summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="keyIndex">The 0-based index of the alternate key, or -1 for the prime key.</param>
    /// <param name="keyedRecordImage">The image of the record area, which holds the key.</param>
    /// <param name="phrase">The LOCK phrase of the statement.</param>
    /// <param name="ignoringLock">Whether the statement has the IGNORING LOCK phrase.</param>
    /// <param name="retryKind">The RETRY phrase of the statement.</param>
    /// <param name="retryAmount">The number in the phrase: attempts, or milliseconds for a time.</param>
    /// <param name="image">The record read, for the record area.</param>
    /// <param name="areaExtents">The extent table of the record image when it is a variable-length group's, or null.</param>
    [GeneratedCodeCallable]
    public static string ReadKeyedShared(string name, int keyIndex, string keyedRecordImage, FileRecordLock phrase,
        bool ignoringLock, FileRetryKind retryKind, long retryAmount, out string image, RecordExtents? areaExtents = null)
        => _reg.ReadKeyedShared(name, keyIndex, keyedRecordImage, phrase, ignoringLock, retryKind, retryAmount, out image,
            areaExtents);

    /// <summary>The one governed FORMAT-1 READ: sequential, relative and indexed (§2023:9.1.16 / §2023:14.9.30.4 GR9-GR12
    /// and the GR22 ADVANCING ON LOCK skip-scan). Returns the I-O status; a record was made available iff it
    /// begins '0'. <paramref name="previous"/> is the READ's PREVIOUS direction (§2023:14.9.30.2 Format 1);
    /// <paramref name="advancingOnLock"/> and <paramref name="ignoringLock"/> are two alternatives of the same
    /// printed bracket, so at most one is ever true; <paramref name="phrase"/> is the other bracket.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="previous">Whether the phrase is PREVIOUS and not NEXT.</param>
    /// <param name="phrase">The LOCK phrase of the statement.</param>
    /// <param name="advancingOnLock">Whether the statement has the ADVANCING ON LOCK phrase.</param>
    /// <param name="ignoringLock">Whether the statement has the IGNORING LOCK phrase.</param>
    /// <param name="retryKind">The RETRY phrase of the statement.</param>
    /// <param name="retryAmount">The number in the phrase: attempts, or milliseconds for a time.</param>
    /// <param name="image">The record read, for the record area.</param>
    [GeneratedCodeCallable]
    public static string ReadShared(string name, bool previous, FileRecordLock phrase, bool advancingOnLock,
        bool ignoringLock, FileRetryKind retryKind, long retryAmount, out string image)
        => _reg.ReadShared(name, previous, phrase, advancingOnLock, ignoringLock, retryKind, retryAmount, out image);

    /// <summary>The one WRITE entry the emitter renders, every organization and every print-control shape
    /// (§2023:14.9.51.4 GR10/GR11). <paramref name="advance"/> carries the statement's ADVANCING phrases as DATA,
    /// see <see cref="WriteAdvanceKind"/> for why a WRITE's presentation shape may not pick its own entry.
    /// <paramref name="nationalRecord"/> is the category of the record the statement sends
    /// (§2023:14.9.51.4 GR21 / GR22: record-name-1 "implicitly or explicitly as national"), which only a LINE SEQUENTIAL
    /// file's rules key on. <paramref name="namedEntry"/> is the record description entry record-name-1 names, for a file
    /// whose records are translated by entry (<see cref="RecordFormat.BySelectWhen"/>: the statement selects the entry by its SELECT WHEN clauses).
    /// <paramref name="implicitRecord"/> says that <paramref name="image"/> is the FILE phrase's implicit-record-1, identifier-1 or literal-1
    /// itself, whose own size §2023:14.9.51.4 GR14 bounds beside the <paramref name="length"/> of the record written
    /// (<see cref="FileConnector.ImplicitRecord"/>). <paramref name="ownEntry"/> says that the image is that entry's own record at its current size, so its length is the
    /// size of its OCCURS DEPENDING ON table (<see cref="RecordFormat.OccurrencesToWrite"/>).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="image">The image of the record to write.</param>
    /// <param name="length">The record's length in bytes, or -1 for the image's own.</param>
    /// <param name="phrase">The LOCK phrase of the statement.</param>
    /// <param name="retryKind">The RETRY phrase of the statement.</param>
    /// <param name="retryAmount">The number in the phrase: attempts, or milliseconds for a time.</param>
    /// <param name="page">Reads the element's LINAGE operands; null when its file description entry has no LINAGE
    /// clause.</param>
    /// <param name="advance">The ADVANCING phrases of the statement; the default for none.</param>
    /// <param name="areaExtents">The extent table of the record image when it is a variable-length group's, or null.</param>
    /// <param name="nationalRecord">Whether the record sent is of class national.</param>
    /// <param name="namedEntry">The 0-based index of the record description entry record-name-1 names, or one of the
    /// constants of <see cref="RecordFormat"/>.</param>
    /// <param name="implicitRecord">Whether <paramref name="image"/> is the operand of the FILE phrase itself.</param>
    /// <param name="ownEntry">The 0-based index of the record description entry whose own record <paramref name="image"/> is, for a file with a FORMAT clause and an entry whose
    /// DEPENDING ON data item has no fixed place in it, or <see cref="RecordFormat.NoSelection"/>.</param>
    [GeneratedCodeCallable]
    public static string WriteShared(string name, string image, int length, FileRecordLock phrase,
        FileRetryKind retryKind, long retryAmount, Func<LinagePage>? page, WriteAdvance advance = default,
        RecordExtents? areaExtents = null, bool nationalRecord = false, int namedEntry = RecordFormat.BySelectWhen, bool implicitRecord = false,
        int ownEntry = RecordFormat.NoSelection)
        => _reg.WriteShared(name, image, length, phrase, retryKind, retryAmount, page, advance, areaExtents, nationalRecord, namedEntry, implicitRecord, ownEntry);

    /// <summary>Governed REWRITE for a sharing-active connector, any organization (§2023:14.9.35.4 GR11/GR12).
    /// <paramref name="nationalRecord"/> is the category of the record the statement sends, as for
    /// <see cref="WriteShared"/> (§2023:14.9.35.4 GR17c's space fill), and <paramref name="implicitRecord"/> its FILE phrase's
    /// (§2023:14.9.35.4 GR16, GR17 b) and GR20 measure identifier-1 or literal-1).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="image">The image of the record to write.</param>
    /// <param name="length">The record's length in bytes, or -1 for the image's own.</param>
    /// <param name="phrase">The LOCK phrase of the statement.</param>
    /// <param name="retryKind">The RETRY phrase of the statement.</param>
    /// <param name="retryAmount">The number in the phrase: attempts, or milliseconds for a time.</param>
    /// <param name="areaExtents">The extent table of the record image when it is a variable-length group's, or null.</param>
    /// <param name="nationalRecord">Whether the record sent is of class national.</param>
    /// <param name="namedEntry">The 0-based index of the record description entry record-name-1 names, or one of the
    /// constants of <see cref="RecordFormat"/>.</param>
    /// <param name="implicitRecord">Whether <paramref name="image"/> is the operand of the FILE phrase itself.</param>
    [GeneratedCodeCallable]
    public static string RewriteShared(string name, string image, int length, FileRecordLock phrase,
        FileRetryKind retryKind, long retryAmount, RecordExtents? areaExtents = null, bool nationalRecord = false, int namedEntry = RecordFormat.BySelectWhen,
        bool implicitRecord = false)
        => _reg.RewriteShared(name, image, length, phrase, retryKind, retryAmount, areaExtents, nationalRecord, namedEntry, implicitRecord);

    /// <summary>Governed DELETE RECORD for a sharing-active connector (§2023:14.9.10.4 GR6/GR7).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="keyedRecordImage">The image of the record area, which holds the key.</param>
    /// <param name="retryKind">The RETRY phrase of the statement.</param>
    /// <param name="retryAmount">The number in the phrase: attempts, or milliseconds for a time.</param>
    /// <param name="areaExtents">The extent table of the record image when it is a variable-length group's, or null.</param>
    [GeneratedCodeCallable]
    public static string DeleteShared(string name, string keyedRecordImage, FileRetryKind retryKind, long retryAmount,
        RecordExtents? areaExtents = null)
        => _reg.DeleteShared(name, keyedRecordImage, retryKind, retryAmount, areaExtents);

    /// <summary>DELETE FILE with a RETRY phrase (§2023:14.9.10.4 GR15, the '62' file-sharing conflict re-attempt) and
    /// the GR18 OVERRIDE flag.</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="retryKind">The RETRY phrase of the statement.</param>
    /// <param name="retryAmount">The number in the phrase: attempts, or milliseconds for a time.</param>
    /// <param name="overridden">Whether the statement has the OVERRIDE phrase.</param>
    [GeneratedCodeCallable]
    public static string DeleteFile(string name, FileRetryKind retryKind, long retryAmount, bool overridden = false)
        => _reg.DeleteFile(name, retryKind, retryAmount, overridden);

    /// <summary>UNLOCK file [RECORD[S]] (§2023:14.9.47.4 GR1).</summary>
    /// <param name="name">The key of the file connector in the run unit's registry.</param>
    /// <param name="records">Whether the statement is written UNLOCK RECORDS and not UNLOCK RECORD.</param>
    [GeneratedCodeCallable]
    public static void Unlock(string name, bool records) => _reg.Unlock(name, records);

    /// <summary>Acquire a record lock (§2023:12.4.5.9.4 GR7 ceilings enforced; the CobolFileLockTests surface).</summary>
    internal static string LockRecord(string name, string recId) => _reg.LockRecord(name, recId);

    /// <summary>True when <paramref name="recId"/> is locked by a connector OTHER than <paramref name="name"/>.</summary>
    internal static bool IsLockedByOther(string name, string recId) => _reg.IsLockedByOther(name, recId);

    /// <summary>Release every record lock held by <paramref name="name"/> (UNLOCK, CLOSE).</summary>
    internal static void ReleaseAllForConnector(string name) => _reg.ReleaseAllForConnector(name);

    /// <summary>Release a single record lock (the LOCK MODE single-lock discipline, §2023:12.4.5.9.4 GR6).</summary>
    internal static void ReleaseSingle(string name, string recId) => _reg.ReleaseSingle(name, recId);

    /// <summary>Resolve an ASSIGN target to a host file path: a target that already looks like a path (has a
    /// directory separator or an extension) is used verbatim; otherwise it becomes <c>&lt;lowercased&gt;.txt</c> in the
    /// current directory, the convention the NIST and differential corpora rely on to find the same file.
    /// <para>The result is absolute, made so against the current directory at the moment of the
    /// association (§2023:12.4.5.3 GR3: the OPEN, SORT or MERGE that establishes it), which is the directory the host
    /// would have resolved the relative spelling against anyway. The host path is the physical file's identity to
    /// the run unit, Table 19's arbitration state and the keyed record stores are keyed on it, compared under the
    /// host's case rule (<see cref="HostFile.PhysicalFileComparer"/>), so <c>data.dat</c>, <c>./data.dat</c> and the
    /// full path must be one key. (A symbolic or hard link is still a second spelling: the identity is the path,
    /// docs/conformance DOC-A.1-71.)</para>
    /// <para>The method is total: it runs where no OPEN's I-O-status catch exists (at registration, and in
    /// <see cref="FileConnector.AssociationFailure"/> before the OPEN body) and the content of a data-name-1
    /// (§2023:12.4.5.3 GR3b)) is an arbitrary string, so a spelling the host cannot make absolute (a path longer than the
    /// host allows, a NUL) must not escape as a .NET exception. Such a spelling names no physical file the host can
    /// reach, so it is returned as written; it is its own identity, and the OPEN that follows meets the host's
    /// refusal where every other open failure is already an I-O status ('35' for a probe that finds nothing, '30'
    /// for a creation the host refuses; <c>FileConnector.Open</c>). The content that §2023:12.4.5.3 GR3b itself calls
    /// not consistent, empty or carrying a control character, is '31' before this is asked.</para></summary>
    [SuppressMessage("Globalization", "CA1308:Normalize strings to uppercase",
        Justification = "The mapping of a target that is not a path is documented as lower case with a .txt extension (docs/conformance DOC-A.1-71, DOC-A.1-73): on a host whose file names are case-sensitive, upper case names another file.")]
    internal static string ResolveHostPath(string assignTarget)
    {
        // An empty target identifies no physical file, and the empty host path is exactly how a connector says
        // "not yet associated" (FileConnector.HostPath). A bare `ASSIGN USING data-name-1` file registers with one,
        // because §2023:12.4.5.3 GR3 gives it no device-name-1/literal-1 to be associated with until an OPEN/SORT/MERGE
        // runs FileConnector.Associate. (Without this test the empty target would become the literal file ".txt".)
        if (assignTarget.Length == 0) return "";
        bool looksLikeAPath = assignTarget.Contains('.') || assignTarget.Contains('/') || assignTarget.Contains('\\');
        string spelling = looksLikeAPath ? assignTarget : assignTarget.ToLowerInvariant() + ".txt";
        try { return Path.GetFullPath(spelling); }
        catch (Exception refused) when (refused is ArgumentException or IOException or NotSupportedException)
        {
            return spelling;   // the host cannot make it absolute: see the remarks, the OPEN reports what the host says
        }
    }
}
