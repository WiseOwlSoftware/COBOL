// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>The classes of data item the FORMAT clause selects for formatting (ISO §2023:13.18.24.2, BIT, CHARACTER and
/// NUMERIC sit inside choice indicators, so any non-empty combination is legal). <see cref="None"/> is a file with no FORMAT
/// clause whose record descriptions are still selected, by SELECT WHEN, for the item-by-item CODE-SET conversion
/// (§2023:13.18.13.4 GR4).</summary>
[GeneratedCodeCallable]
[Flags]
public enum RecordFormatKinds
{
    /// <summary>No FORMAT clause: no item is formatted.</summary>
    None = 0,

    /// <summary>FORMAT BIT: §2023:13.18.24.4 GR5: "data items described with class boolean and usage bit".</summary>
    Bit = 1,

    /// <summary>FORMAT CHARACTER: §2023:13.18.24.4 GR4: the alphabetic, alphanumeric, display boolean, national, display
    /// numeric and national numeric items.</summary>
    Character = 2,

    /// <summary>FORMAT NUMERIC: §2023:13.18.24.4 GR6: "class numeric and a usage other than national or display".</summary>
    Numeric = 4,
}

/// <summary>What one <see cref="RecordStep"/> of a record description is, which decides whether a FORMAT kind selects it
/// (§2023:13.18.24.4 GR4 - GR6) and what its external representation is
/// (<see cref="RecordFormat"/> documents the representation, GR10).</summary>
[GeneratedCodeCallable]
public enum RecordStepKind : byte
{
    /// <summary>Bytes no clause converts: a national item (CHARACTER selects it, GR4, and its representation is its UTF-16BE pairs, GR10,
    /// both alphabets of a CODE-SET being identity over the national positions this implementation supports), slack between items,
    /// and every other item a FORMAT clause does not select. GR7: "transferred as is".</summary>
    Raw = 0,

    /// <summary>An item of class alphabetic or alphanumeric, or a boolean item of usage display: characters on the medium
    /// already (selected by CHARACTER, nothing to format), converted by an alphanumeric CODE-SET alphabet (§2023:13.18.13.4 GR4).</summary>
    Display = 1,

    /// <summary>Class numeric, usage display (CHARACTER): formatted as a leading separate sign and the digits (GR8, <see cref="ExternalNumber"/>).</summary>
    Zoned = 2,

    /// <summary>Class numeric, usage national (CHARACTER): the same text as <see cref="Zoned"/>, in national positions.</summary>
    NationalNumeric = 3,

    /// <summary>Class numeric, binary or packed decimal (NUMERIC): a leading separate sign and the digits the
    /// representation can hold.</summary>
    Numeric = 4,

    /// <summary>Class numeric, floating-point (NUMERIC): a fixed-width leading sign and an exponent form that restores the
    /// value exactly.</summary>
    Float = 5,

    /// <summary>A run of usage BIT items (BIT): one character <c>0</c> or <c>1</c> for each bit of each item.</summary>
    BitRun = 6,
}

/// <summary>One step of a <see cref="RecordPlan"/>: a window of the record description's byte image and what it is.
/// <paramref name="Offset"/> and <paramref name="Length"/> are in bytes of the internal image; <paramref name="Profile"/>
/// is the numeric item's own profile (the step kinds that carry a value); <paramref name="Bits"/> lists, for a
/// <see cref="RecordStepKind.BitRun"/>, the absolute start bit and the bit count of each item in the run, two integers per item.</summary>
/// <param name="Kind">What the window is and how it is translated.</param>
/// <param name="Offset">The first byte of the window, 0-based.</param>
/// <param name="Length">The size of the window, in bytes.</param>
/// <param name="Profile">The description of a numeric item; the default for another step.</param>
/// <param name="Bits">The start bit and the bit count of each item of a run, two numbers per item; null for another
/// step.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public readonly record struct RecordStep(RecordStepKind Kind, int Offset, int Length, NumProfile Profile = default,
    int[]? Bits = null)
{
    /// <summary>How many items at the end of a <see cref="RecordStepKind.BitRun"/> are in a table whose number of occurrences varies (OCCURS DEPENDING ON). The size of a record is
    /// in bytes and an occurrence of such a table can begin inside one, so the last byte of a record can hold a part of the first occurrence the record does not have: those bits are
    /// filler. An init property, so the constructor stays the one every other step states.</summary>
    [GeneratedCodeCallable]
    public int VariableItems { get; init; }
}

/// <summary>An item of a record description whose size the program decides as it runs, so that it has no window in the entry's fixed image
/// (ISO §2023:8.5.1.10, a dynamic-length elementary item; §2023:8.5.1.9, a dynamic-capacity table). <see cref="RecordFormat"/> puts it in its place in each record, at the
/// length it has there, and translates the record as one of fixed layout.</summary>
/// <param name="FixedAt">Where the part stands in the entry's image with every part empty, 0-based, the position <see cref="RecordExtents.FixedAt"/> gives it.</param>
/// <param name="Kind">What a dynamic-length item is: <see cref="RecordStepKind.Display"/> or, for a national one, <see cref="RecordStepKind.Raw"/>.</param>
/// <param name="LayoutCode">The layout code of the item: its unit and its DYNAMIC LENGTH STRUCTURE.</param>
/// <param name="MaxSize">The most characters of a dynamic-length item, or the most occurrences of a table.</param>
/// <param name="Element">The plan of one occurrence of a table; null for a dynamic-length item.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public sealed record RecordPart(int FixedAt, RecordStepKind Kind, int LayoutCode, int MaxSize, RecordPlan? Element = null);

/// <summary>A record description entry's elementary items as the steps of its byte image, in memory order, contiguous and
/// not overlapping: every byte of <see cref="Width"/> belongs to exactly one step. The compiler builds it from the bound
/// description (<c>RecordPlans</c>), so the runtime knows no data description.</summary>
[GeneratedCodeCallable]
public sealed class RecordPlan
{
    /// <summary>The steps, in memory order.</summary>
    public RecordStep[] Steps { get; }

    /// <summary>The bytes of the record description's internal image.</summary>
    public int Width { get; }

    /// <summary>Whether the entry is described as national, "a national data item or … an elementary data item of usage national and of category
    /// numeric, numeric-edited, or boolean" (§2023:14.9.40.4 GR7a): the record a SORT or MERGE transfer fills with national spaces, not
    /// alphanumeric ones, when it is shorter than a fixed-length file's records.</summary>
    [GeneratedCodeCallable]
    public bool National { get; init; }

    /// <summary>Whether the entry is one elementary alphanumeric or national item of run-time length (a dynamic-length item, or the data item reference modification creates,
    /// §2023:8.4.3.3.4 GR5), the plan's one step stretching over the whole image of the record whatever its length (§2023:13.18.24.4 GR2c): CHARACTER selects such
    /// an item (GR4) and its representation is itself (GR10), its characters converted by the alphanumeric CODE-SET alphabet when it has one.</summary>
    [GeneratedCodeCallable]
    public bool WholeItem { get; init; }

    /// <summary>The items whose size varies from record to record, in the order of the record; the steps are then those of the image with every one of them empty.</summary>
    [GeneratedCodeCallable]
    public RecordPart[] Parts { get; init; } = [];

    /// <summary>For an entry with <see cref="Parts"/> that also holds an OCCURS DEPENDING ON table, the byte the table starts in, in the image with every part empty; −1 without one.
    /// The steps and the parts are those of the most occurrences.</summary>
    [GeneratedCodeCallable]
    public int TableAt { get; init; } = -1;

    /// <summary>The parts one occurrence of that table holds: zero when its occurrences have one size.</summary>
    [GeneratedCodeCallable]
    public int TableParts { get; init; }

    /// <summary>The plan of a record description whose image is <paramref name="width"/> bytes.</summary>
    /// <param name="width">The size of the image, in bytes.</param>
    /// <param name="steps">The steps, in the order of the image.</param>
    [GeneratedCodeCallable]
    public RecordPlan(int width, params RecordStep[] steps)
    {
        Width = width;
        Steps = steps;
    }
}

/// <summary>
/// The one FORMAT and SELECT WHEN engine (ISO §2023:13.18.24 FORMAT clause, §2023:13.18.51 SELECT WHEN clause; ISO/IEC 1989:2002
/// §2002:13.16.22 and §2002:13.16.49, the editions that require them): the translation of a record between its internal image (the
/// record area) and its EXTERNAL image, the bytes on the medium, item by item over the selected record description entry.
/// One instance per file connector.
/// <para><b>Selection.</b> A file has one <see cref="RecordPlan"/> for each record description entry and, with SELECT WHEN clauses, a
/// selector (<see cref="Select"/>, compiled from the SELECT WHEN clauses) that evaluates their conditions in the order the
/// entries are written until one is true (SELECT WHEN GR3); none true is I-O status 45, a record identification failure
/// (GR4, §2023:9.1.13.7 GR5). A file with one entry uses it (§2023:13.18.24.4 GR2a).</para>
/// <para><b>The representation the FORMAT clause produces</b> (GR10, Annex A.1 item 84, required user documentation,
/// docs/conformance/7/DOC-A.1-84.md): a selected item becomes TEXT, and the text of every item is as wide as its item
/// needs for any value it can hold, so a record's external length is fixed by its record description entry and the
/// plan alone. A numeric item (CHARACTER for display and national, NUMERIC for binary, packed decimal and floating-point)
/// is the text <see cref="ExternalNumber"/> states: its sign, <c>+</c> or <c>-</c> (GR8: "Signs are presented as SIGN IS LEADING
/// SEPARATE"), then its unscaled digits, the decimal point staying implied, and content that is no such number in a form that
/// keeps it. A BIT item is one <c>0</c> or <c>1</c> for each bit. An alphabetic, alphanumeric or national item is itself. An item
/// no kind selects, and the bytes between items, cross the medium as they are (GR7). Reading restores each selected item
/// to the same internal representation (GR11), whatever its content; the exclusions are Annex A.1 item 85's: the filler bits that
/// complete a byte of BIT items are restored as zero, and a CODE-SET alphabet's highest code unit reads back as HIGH-VALUE.</para>
/// <para><b>Items whose size varies</b> (<see cref="RecordPlan.Parts"/>): the record's extent table says how long each is in the record (determination D-FRA (v)), and where a record
/// has none the determination's take step does, over the text on the medium for a READ. The entry is then a plan of fixed layout for that one record (<see cref="Placed"/>), so
/// every rule above holds of it unchanged; a dynamic-length item keeps its width, being its own characters on the medium.</para>
/// <para><b>CODE-SET with SELECT WHEN</b> (§2023:13.18.13.4 GR4): the alphabet converts, for the selected entry only, each
/// item described with usage display; and after FORMAT on output, before it on input (GR5), so the text an item is formatted
/// to is converted too.</para>
/// </summary>
[GeneratedCodeCallable]
public sealed class RecordFormat
{
    private readonly RecordFormatKinds _kinds;
    private readonly RecordPlan[] _plans;
    private readonly int _selectorOffset;

    /// <summary>The index of the entry when no record description entry is selected (SELECT WHEN GR4: I-O status 45).</summary>
    private const int NoSelection = -1;

    /// <summary>The entry argument of <see cref="EntryToWrite"/> that asks for the SELECT WHEN selection (the statement names no record description entry).</summary>
    public const int BySelectWhen = -1;

    /// <summary>The entry the as-if WRITE of a SORT or MERGE uses for a file with several entries where SELECT WHEN has no effect on that WRITE
    /// (§2023:14.9.40.4 GR15 b, §2023:14.9.24.4 GR12 b; §2023:13.18.51.4 GR2): the entry the conditions choose for the fill of the same record
    /// (§2023:14.9.40.4 GR16 b, §2023:14.9.24.4 GR13 b), and the first entry for a record no condition is true of, which is written all the same.</summary>
    public const int SelectedElseFirst = -2;

    /// <summary>The CODE-SET conversion of alphanumeric characters this file applies item by item, or null.</summary>
    private readonly CodeSetConversion? _codeSet;

    /// <summary>The SELECT WHEN selector: whether the condition of the record description entry of an index is true of an internal image
    /// whose bytes up to the end of the conditional variable are valid; a null image is the one it was last asked of (compiled from the SELECT WHEN clauses
    /// and registered by the program that declares the file; null for a file without them).</summary>
    public Func<string?, int, bool>? Select { get; set; }

    /// <summary>Whether the SELECT WHEN conditions select the record description entry of a record (§2023:13.18.51.4 GR3). They do so for a file with
    /// one entry too: a record its condition is not true of has no description, a record identification failure (GR4).</summary>
    private bool Selects => _selectorOffset >= 0;

    /// <summary>The record format of a file whose record description entries are <paramref name="plans"/>.</summary>
    /// <param name="kinds">The FORMAT clause's kinds, <see cref="RecordFormatKinds.None"/> without the clause.</param>
    /// <param name="plans">One plan per record description entry, in the order they are written.</param>
    /// <param name="selectorOffset">The byte offset of the conditional variable of the SELECT WHEN conditions (SELECT WHEN SR4:
    /// the same in every entry), or −1 for a file without them, which has one entry.</param>
    /// <param name="codeSetToNative">The CODE-SET correspondence (<see cref="CodeSetConversion"/>), or null.</param>
    [GeneratedCodeCallable]
    public RecordFormat(RecordFormatKinds kinds, RecordPlan[] plans, int selectorOffset, char[]? codeSetToNative = null)
    {
        ArgumentNullException.ThrowIfNull(plans);
        if (plans.Length == 0) throw new ArgumentException("a record format needs at least one record description entry", nameof(plans));
        if (plans.Length > 1 && selectorOffset < 0)
            throw new ArgumentException("a file with several record description entries selects one by its SELECT WHEN clauses (ISO §2023:13.18.51.4 GR1)", nameof(selectorOffset));
        _kinds = kinds;
        _plans = plans;
        _selectorOffset = selectorOffset;
        _codeSet = codeSetToNative is null ? null : new CodeSetConversion(codeSetToNative);
    }

    /// <summary>The record format of a file with a FORMAT clause and no record description entry (ISO/IEC 1989:2002 §2002:13.16.22.3 GR2 c; §2023:13.18.24.4 GR2c), and the
    /// list of the FROM operands' entries of a file with a CODE-SET clause alone (<see cref="OnlyConverts"/>; §2023:13.18.13.4 GR4): the
    /// entry a record is translated by is the data description entry of the READ INTO or WRITE FROM operand of the statement, so each statement names its entry
    /// (<see cref="FileRegistry.NameOperandEntry"/>) and the file has no SELECT WHEN selector. A statement names its entry by the key of the entry's plan, never by
    /// its place in one program's list: an EXTERNAL file's connector is one object for the run unit (§2023:13.18.22.4 GR4a), every program that describes the file
    /// registers the plans of its own statements' operands (§2002:13.16.22.3 GR12 lets each of those descriptions have no record description entry), and the
    /// connector holds them all (<see cref="AdoptOperandPlans"/>).</summary>
    /// <param name="kinds">The FORMAT clause's kinds, <see cref="RecordFormatKinds.None"/> without the clause.</param>
    /// <param name="entryKeys">The key of each plan: the same for two operand entries whose items are formatted alike, so one key names one plan whichever
    /// program registered it.</param>
    /// <param name="plans">One plan for each distinct operand entry of the program's statements that reference the file, in the order of <paramref name="entryKeys"/>.</param>
    /// <param name="codeSetToNative">The CODE-SET correspondence (<see cref="CodeSetConversion"/>), or null.</param>
    [GeneratedCodeCallable]
    public static RecordFormat ByStatementOperand(RecordFormatKinds kinds, string[] entryKeys, RecordPlan[] plans, char[]? codeSetToNative = null)
    {
        ArgumentNullException.ThrowIfNull(entryKeys);
        ArgumentNullException.ThrowIfNull(plans);
        if (entryKeys.Length != plans.Length) throw new ArgumentException("each operand plan has one key", nameof(entryKeys));
        var format = new RecordFormat(kinds, plans, 0, codeSetToNative) { _operandPlans = new(StringComparer.Ordinal) };
        for (int i = 0; i < plans.Length; i++) format._operandPlans[entryKeys[i]] = plans[i];
        return format;
    }

    /// <summary>The plans of a file with no record description entry by their keys (<see cref="ByStatementOperand"/>), or null for a file whose
    /// records are translated by its own record description entries.</summary>
    private Dictionary<string, RecordPlan>? _operandPlans;

    /// <summary>Whether each statement names the entry it translates by (<see cref="ByStatementOperand"/>).</summary>
    internal bool ByStatement => _operandPlans is not null;

    /// <summary>Take the operand plans another program registered for the same connector (<see cref="FileRegistration.RegisterRecordFormat"/>): a plan of a key
    /// already held is replaced by the registered one, which describes the same items.</summary>
    internal void AdoptOperandPlans(RecordFormat registered)
    {
        if (_operandPlans is null || registered._operandPlans is null)
            throw new InvalidOperationException("only a file with no record description entry takes another program's operand plans");
        foreach (var (key, plan) in registered._operandPlans) _operandPlans[key] = plan;
    }

    /// <summary>Whether this is the entry list of a file with a CODE-SET clause, no FORMAT clause and no record description entry: no item is formatted, and
    /// the named entry only says which characters of the record the alphabet converts (<see cref="ItemsToMedium"/>).</summary>
    internal bool OnlyConverts => ByStatement && _kinds is RecordFormatKinds.None;

    // ── CODE-SET without FORMAT and without a record description entry (§2023:13.18.13.4 GR4) ────────────────────────

    /// <summary>The plan of the entry <paramref name="operandEntry"/> names, for the record <paramref name="record"/>.</summary>
    /// <param name="operandEntry">The key of the FROM operand's entry (<see cref="ByStatementOperand"/>).</param>
    /// <param name="record">The record as the program holds it, whole.</param>
    /// <param name="extents">The extent table of the record, or null.</param>
    /// <param name="fixedForm">The record is in the form a file of fixed-length records holds it in (<see cref="CobolContiguousLayout.ToFixedForm"/>).</param>
    internal RecordPlan PlanToConvert(string operandEntry, string record, RecordExtents? extents, bool fixedForm) =>
        Placed(OperandPlan(operandEntry), record, extents, fixedForm, external: false);

    /// <summary>The storage-medium form of a record the FROM operand of a WRITE or REWRITE statement describes (ISO §2023:13.18.13.4 GR4: "the record description used for
    /// conversion is the description of the identifier or literal specified in the FROM phrase"): "Alphabet-name-1 is used for code-set conversion of each data item
    /// described with usage display", so the characters of every other item, and the bytes between items, reach the medium as they are ("There is no conversion of
    /// data items described with other usages unless a FORMAT clause applies"). Alphabet-name-2 is the identity over the national positions
    /// (<see cref="RecordStepKind.Raw"/>). Every step keeps its width, so the record's length, fill and framing are the caller's, taken before the conversion.</summary>
    /// <param name="plan">The plan of the FROM operand's entry for this record (<see cref="PlanToConvert"/>).</param>
    /// <param name="record">The record's characters in the native set, at the length it has on the medium.</param>
    /// <param name="national">The record is described as national: the spaces that fill it past the operand are national too, and no alphabet converts them.</param>
    /// <param name="codeSet">The file's alphanumeric alphabet.</param>
    internal static string ItemsToMedium(RecordPlan plan, string record, bool national, CodeSetConversion codeSet)
    {
        var medium = new StringBuilder(record.Length);
        foreach (var (start, length, converted) in ConvertedWindows(plan, record.Length, national))
            medium.Append(FileCharacterSet.ToChannel(record.Substring(start, length), converted ? codeSet : null));
        return medium.ToString();
    }

    /// <summary>Whether <paramref name="record"/> holds a character with no image on the medium: none in the alphabet for an item it converts
    /// (§2023:13.18.13.4 GR6b), no byte in the file character set for every other one.</summary>
    internal static bool ItemsHoldCharacterWithoutImage(RecordPlan plan, ReadOnlySpan<char> record, bool national, CodeSetConversion codeSet)
    {
        foreach (var (start, length, converted) in ConvertedWindows(plan, record.Length, national))
        {
            var window = record.Slice(start, length);
            if (converted ? codeSet.HasCharacterWithoutImage(window) : FileCharacterSet.HasCharacterWithoutByteImage(window)) return true;
        }
        return false;
    }

    /// <summary>The first <paramref name="length"/> characters of a record as windows the alphabet converts and windows it does not: the plan's steps, then the fill
    /// past the operand. An OCCURS DEPENDING ON table is planned at its maximum, and the record holds as much of it as its length reaches.</summary>
    private static IEnumerable<(int Start, int Length, bool Converted)> ConvertedWindows(RecordPlan plan, int length, bool national)
    {
        if (plan.WholeItem)
        {
            yield return (0, length, plan.Steps[0].Kind is not RecordStepKind.Raw);
            yield break;
        }
        int at = 0;
        foreach (var step in plan.Steps)
        {
            if (step.Offset >= length) break;
            at = Math.Min(step.Offset + step.Length, length);
            yield return (step.Offset, at - step.Offset, step.Kind is RecordStepKind.Display or RecordStepKind.Zoned);
        }
        if (at < length) yield return (at, length - at, !national);
    }

    /// <summary>The plan of the operand entry <paramref name="operandEntry"/> names. A key no registration declared is a compiler defect: the program that
    /// executes the statement registered the plans of all its statements' operands when it began.</summary>
    private RecordPlan OperandPlan(string? operandEntry) =>
        operandEntry is null ? throw StatementEntryRequired()
        : _operandPlans!.TryGetValue(operandEntry, out var plan) ? plan
        : throw new InvalidOperationException($"no program registered the operand entry '{operandEntry}' of this file with no record description entry");

    /// <summary>Why an image could not be translated.</summary>
    internal enum Failure
    {
        /// <summary>No failure.</summary>
        None,

        /// <summary>No record description entry is selected: I-O status 45 (SELECT WHEN GR4).</summary>
        NoRecordSelected,

        /// <summary>An alphanumeric character the CODE-SET alphabet does not represent (§2023:13.18.13.4 GR6b).</summary>
        CharacterWithoutImage,

        /// <summary>The external text of an item is not the representation of any content of the item (a record this
        /// implementation did not write), or the record ends inside it: a READ's answer alone, for every content of an item has a text.</summary>
        NotRepresentable,

        /// <summary>The record about to be written ends inside an item whose text is not its own characters (<see cref="IsReformatted"/>): a part of the item has no text, so the record
        /// has no size on the medium.</summary>
        PartOfItem,
    }

    /// <summary>Whether the record description entry selected for <paramref name="record"/> is described as national, the fill a short
    /// record of a SORT or MERGE transfer takes (ISO §2023:14.9.40.4 GR7 b, GR16 b; §2023:14.9.24.4 GR2 b, GR13 b: "the rules of the SELECT WHEN
    /// clause are applied to the record to select its description"). False when none is selected: the rule's
    /// last arm, "Otherwise", fills with alphanumeric spaces.</summary>
    internal bool SelectedIsNational(TransferRecord record)
    {
        int index = ByStatement ? throw StatementEntryRequired() : Selects ? SelectedEntry(record.Image, record.Extents, fixedForm: false) : 0;
        return index is not NoSelection && _plans[index].National;
    }

    /// <summary>The record on the medium, padded on the right to <paramref name="width"/> as a FIXED-length file's record is
    /// (§2023:13.18.43.4 GR6): with the space of the medium's coded character set when the record is alphanumeric, the CODE-SET alphabet
    /// replaces the native space like every other character of the record (§2023:13.18.13.4 GR6b), and the national space when it is national
    /// (§2023:14.9.51.4 GR22).</summary>
    internal string PadToWidth(string external, int width, bool national)
    {
        if (external.Length >= width) return external;
        return national ? RecordFill.Fit(external, width, national: true) : external.PadRight(width, MediumSpace);
    }

    /// <summary>Whether every item keeps its width on the medium: a file whose record plans only say which characters the CODE-SET alphabet
    /// converts (§2023:13.18.13.4 GR4), with no FORMAT clause. Its records have the sizes of any other file's.</summary>
    internal bool KeepsSizes => _kinds is RecordFormatKinds.None;

    /// <summary>The CODE-SET alphabet of the file, or null.</summary>
    internal CodeSetConversion? CodeSet => _codeSet;

    /// <summary>The alphanumeric space character as this file's records hold it on the medium: the CODE-SET alphabet's (§2023:13.18.13.4 GR6b), the native one without
    /// a CODE-SET clause. An alphabet with no space cannot have written a record that ends in one: the statement refused it.</summary>
    internal char MediumSpace => Converted(" ", out string space) ? space[0] : ' ';

    // ── Internal → external (WRITE, REWRITE) ─────────────────────────────────────────────────────────────────────────

    // A WRITE evaluates program text here at one point, the SELECT WHEN conditions (EntryToWrite), and an exception condition one of them sets to exist ends the statement with
    // its own I-O status (docs/conformance/3/D-IO-EVALUATED-CONDITION.md). ToExternal evaluates none.

    /// <summary>The plan of the record description entry a record about to be written is translated by (ISO §2023:13.18.24.4 GR2), or null when the SELECT WHEN
    /// clauses select none (§2023:13.18.51.4 GR3, GR4). It evaluates their conditions.</summary>
    /// <param name="internalImage">The record as the program holds it.</param>
    /// <param name="namedEntry">The index of the record description entry the statement names (a record-name-1 WRITE or REWRITE of 2014 and after,
    /// whose SELECT WHEN clauses "have no effect", §2023:13.18.51.4 GR2), <see cref="BySelectWhen"/> or <see cref="SelectedElseFirst"/>.</param>
    /// <param name="operandEntry">The key of the FROM operand's entry the statement names, for a file with no record description entry
    /// (<see cref="ByStatementOperand"/>).</param>
    /// <param name="extents">The extent table of the record, or null.</param>
    /// <param name="fixedForm">The record is in the form a file of fixed-length records holds it in (<see cref="CobolContiguousLayout.ToFixedForm"/>).</param>
    internal RecordPlan? EntryToWrite(string internalImage, int namedEntry = BySelectWhen, string? operandEntry = null, RecordExtents? extents = null, bool fixedForm = false)
    {
        return Entry() is { } plan ? Placed(plan, internalImage, extents, fixedForm, external: false) : null;

        RecordPlan? Entry()
        {
            if (ByStatement) return OperandPlan(operandEntry);
            if (namedEntry >= 0) return _plans[namedEntry];
            if (!Selects) return _plans[0];
            if (SelectedEntry(internalImage, extents, fixedForm) is var index and not NoSelection) return _plans[index];
            return namedEntry == SelectedElseFirst ? _plans[0] : null;
        }
    }

    /// <summary>The entry the SELECT WHEN conditions select for a record about to be written, or <see cref="NoSelection"/>.</summary>
    private int SelectedEntry(string internalImage, RecordExtents? extents, bool fixedForm) =>
        FirstTrue(plan => PartsBeforeSelector(plan) == 0 ? internalImage
            : WithoutParts(plan, internalImage, LengthsBeforeSelector(plan, internalImage, extents, fixedForm, external: false)));

    /// <summary>The first entry whose condition is true, "in the order the record description entries are written" (§2023:13.18.51.4 GR3), or <see cref="NoSelection"/>. The condition
    /// "is evaluated for each record description entry", so each is asked of the record as its own entry divides it: the entries can hold different items of varying size, and a record
    /// with no extent table (a line, the fixed form of a file of fixed-length records) is then divided differently by each.</summary>
    /// <param name="imageBy">The record up to the conditional variable, by the plan of an entry.</param>
    private int FirstTrue(Func<RecordPlan, string> imageBy)
    {
        string? held = null;   // the image the record area holds
        bool moves = false;    // whether the entry that image was made by has items of varying size before the variable
        for (int i = 0; i < _plans.Length; i++)
        {
            bool shared = !moves;
            moves = PartsBeforeSelector(_plans[i]) > 0;
            string? image = held is not null && shared && !moves ? null : imageBy(_plans[i]);
            if (image == held) image = null;
            held = image ?? held;
            if (Select!(image, i)) return i;
        }
        return NoSelection;
    }

    /// <summary>The characters of the parts before the conditional variable, the others left at zero. An extent table whose first components stand where these parts do says them,
    /// whichever entry the record was written by and whatever follows the variable, which every entry has at the same position of the record (§2023:13.18.51.3 SR4).</summary>
    private int[] LengthsBeforeSelector(RecordPlan plan, string text, RecordExtents? extents, bool fixedForm, bool external)
    {
        int before = PartsBeforeSelector(plan);
        bool stated = !fixedForm && extents is not null && extents.Count >= before && !Enumerable.Range(0, before).Any(k => extents.FixedAt[k] != plan.Parts[k].FixedAt);
        int[] lengths = stated ? new int[plan.Parts.Length] : Lengths(plan, text, extents, fixedForm, external);
        for (int k = 0; k < lengths.Length; k++) lengths[k] = k >= before ? 0 : stated ? extents!.SizeOf(k) : lengths[k];
        return lengths;
    }

    /// <summary>How many items of varying size stand before the conditional variable of the SELECT WHEN conditions.</summary>
    private int PartsBeforeSelector(RecordPlan plan) => plan.Parts.Count(p => p.FixedAt <= _selectorOffset);

    /// <summary>The image the conditions are asked of when items of varying size stand before their variable: up to the end of the variable, with those items empty. The record area
    /// takes a record in with no extent table as one whose fixed items come first in its length, so the variable is then at the position every entry gives it (§2023:13.18.51.3 SR4).</summary>
    private string WithoutParts(RecordPlan plan, string image, int[] lengths)
    {
        var kept = new StringBuilder(image);
        for (int k = 0; k < lengths.Length; k++)
            if (plan.Parts[k].FixedAt is var at && at < kept.Length) kept.Remove(at, Math.Min(lengths[k], kept.Length - at));
        int end = plan.Steps.Where(s => s.Offset <= _selectorOffset && _selectorOffset < s.Offset + s.Length).Select(s => s.Offset + s.Length).FirstOrDefault(_selectorOffset);
        return kept.ToString(0, Math.Min(end, kept.Length));
    }

    /// <summary>The bytes of the conditional variable, the item at the selector offset; zero when a byte before it holds the start of it (a run of bits).</summary>
    private int SelectorLength(RecordPlan plan) => plan.Steps.Where(s => s.Offset == _selectorOffset).Select(s => s.Length).FirstOrDefault();

    // ── The plan of one record of an entry with items whose size varies ─────────────────────────────────────────────

    /// <summary>The plan of <paramref name="text"/>, one record of the entry <paramref name="plan"/>: each of the entry's parts a window of the length it has in this record. A plan
    /// without parts is that of every record.</summary>
    /// <param name="plan">The plan of the entry.</param>
    /// <param name="text">The record, whole: as the program holds it, or (<paramref name="external"/>) as the medium does.</param>
    /// <param name="extents">The extent table the record was sent with, which counts characters of the program's record, or null.</param>
    /// <param name="fixedForm">Every part fills its largest size, as in a file of fixed-length records (determination D-FRA (vi)).</param>
    /// <param name="external">Whether <paramref name="text"/> is the record on the medium, whose items have the widths of their texts.</param>
    private RecordPlan Placed(RecordPlan plan, string text, RecordExtents? extents, bool fixedForm, bool external)
    {
        if (plan.Parts.Length == 0) return plan;
        return Expanded(plan, Lengths(plan, text, extents, fixedForm, external), extents?.Elements);
    }

    /// <summary>The characters each part has in the record <paramref name="text"/> (<see cref="Placed"/>).</summary>
    private int[] Lengths(RecordPlan plan, string text, RecordExtents? extents, bool fixedForm, bool external) =>
        fixedForm ? Largest(plan) : Stated(plan, text, extents, external) ?? Taken(plan, text, external);

    /// <summary>The largest size of each part, its DYNAMIC LENGTH STRUCTURE included.</summary>
    private static int[] Largest(RecordPlan plan) =>
        [.. plan.Parts.Select(p => p.Element is { } element ? p.MaxSize * element.Width : p.MaxSize + (CobolDynStructure.FromCode(p.LayoutCode)?.Overhead ?? 0))];

    /// <summary>The length of each part by the record's extent table, or null when the table is no description of this record by this entry (§2023:8.5.1.12.2, the correspondence
    /// <see cref="RecordExtents.Describes"/> asks): a part of another place or one the record does not hold. The record itself can end before the entry does, or after it. When the occurrences of an OCCURS DEPENDING ON table hold parts, the extent table lists those of the occurrences the record has:
    /// the parts of the others are empty, and the size of the record leaves their occurrences out.</summary>
    private int[]? Stated(RecordPlan plan, string text, RecordExtents? extents, bool external)
    {
        if (extents is null) return null;
        int parts = plan.Parts.Length, beyond = parts - extents.Count;
        bool table = plan.TableAt >= 0;
        if (plan.TableParts > 0 ? beyond < 0 || beyond % plan.TableParts != 0 : beyond != (table ? -1 : 0)) return null;
        var lengths = new int[parts];
        int at = 0, next = 0;
        for (int k = 0; k < Math.Min(parts, extents.Count); k++)
        {
            if (extents.FixedAt[k] != plan.Parts[k].FixedAt) return null;
            for (; next < plan.Steps.Length && plan.Steps[next].Offset < plan.Parts[k].FixedAt; next++) at += external ? ExternalWidth(plan.Steps[next]) : plan.Steps[next].Length;
            lengths[k] = extents.SizeOf(k);
            at += lengths[k];
            if (lengths[k] > 0 && at > text.Length) return null;
        }
        return lengths;
    }

    /// <summary>The length of each part in a record with no extent table (determination D-FRA's take step, <see cref="CobolContiguousLayout.Decompose"/>): what the record has beyond
    /// the entry's fixed items goes to the first part up to its largest size, then to the next, and an item with a DYNAMIC LENGTH STRUCTURE says its own length.</summary>
    private int[] Taken(RecordPlan plan, string text, bool external)
    {
        var lengths = new int[plan.Parts.Length];
        long excess = Math.Max(0, text.Length - FixedWidth(plan, external));
        int at = 0, next = 0;
        for (int k = 0; k < lengths.Length; k++)
        {
            var part = plan.Parts[k];
            for (; next < plan.Steps.Length && plan.Steps[next].Offset < part.FixedAt; next++) at += external ? ExternalWidth(plan.Steps[next]) : plan.Steps[next].Length;
            if (CobolDynStructure.FromCode(part.LayoutCode) is { } structure) lengths[k] = structure.TakeAt(external ? Restored(text) : text, Math.Min(at, text.Length), out _);
            else
            {
                long available = Math.Max(0, excess - plan.Parts.Skip(k + 1).Sum(p => (long)(CobolDynStructure.FromCode(p.LayoutCode)?.Overhead ?? 0)));
                int unit = part.Element is { } element ? Math.Max(1, element.Width) : CobolDynStructure.UnitOf(part.LayoutCode);
                lengths[k] = (int)Math.Min(available / unit, part.Element is null ? part.MaxSize / unit : part.MaxSize) * unit;
            }
            excess -= lengths[k];
            at += lengths[k];
        }
        return lengths;
    }

    /// <summary>The characters of the entry's items of fixed size, those of an OCCURS DEPENDING ON table of fixed-size occurrences left out: it follows every part.</summary>
    private long FixedWidth(RecordPlan plan, bool external)
    {
        bool cut = plan.TableAt >= 0 && plan.TableParts == 0;
        if (!external) return cut ? plan.TableAt : plan.Width;
        long width = 0;
        foreach (var step in plan.Steps)
        {
            if (!cut) width += ExternalWidth(step);
            else if (step.VariableItems > 0) return width + (Formats(step.Kind) ? BitCount(step with { Bits = step.Bits![..^(step.VariableItems * 2)] }) : Math.Max(0, plan.TableAt - step.Offset));
            else if (step.Offset < plan.TableAt) width += ExternalWidth(step);
        }
        return width;
    }

    /// <summary>The plan with each part a window of its length: a dynamic-length item one step, a table the steps of each of its occurrences.</summary>
    /// <param name="plan">The plan of the entry.</param>
    /// <param name="lengths">The characters each part has.</param>
    /// <param name="elements">For a part that is a table whose occurrences hold parts of their own, the content of each occurrence.</param>
    private static RecordPlan Expanded(RecordPlan plan, int[] lengths, Func<int, CobolVarGroup[]?>? elements)
    {
        var steps = new List<RecordStep>();
        int next = 0, shift = 0;
        for (int k = 0; k < plan.Parts.Length; k++)
        {
            var part = plan.Parts[k];
            for (; next < plan.Steps.Length && plan.Steps[next].Offset < part.FixedAt; next++) steps.Add(Moved(plan.Steps[next], shift));
            int start = part.FixedAt + shift;
            if (part.Element is not { } element)
            {
                if (lengths[k] > 0) steps.Add(new RecordStep(part.Kind, start, lengths[k]));
            }
            else if (element.Parts.Length == 0)
            {
                for (int at = 0; element.Width > 0 && at + element.Width <= lengths[k]; at += element.Width)
                    steps.AddRange(element.Steps.Select(s => Moved(s, start + at)));
            }
            else
            {
                int at = start;
                foreach (var occurrence in elements?.Invoke(k) ?? throw new InvalidOperationException("a table whose occurrences vary in size has no content to place them by"))
                {
                    var one = Expanded(element, [.. occurrence.Components.Select(c => RecordExtents.SizeOf(c.Content.Length, c.Elements))], occurrence.ElementsAt);
                    steps.AddRange(one.Steps.Select(s => Moved(s, at)));
                    at += one.Width;
                }
            }
            shift += lengths[k];
        }
        for (; next < plan.Steps.Length; next++) steps.Add(Moved(plan.Steps[next], shift));
        return new RecordPlan(plan.Width + shift, [.. steps]) { National = plan.National };
    }

    private static RecordStep Moved(RecordStep step, int by) => by == 0 ? step
        : step with { Offset = step.Offset + by, Bits = step.Bits is { } bits ? [.. bits.Select((b, i) => i % 2 == 0 ? b + by * 8 : b)] : null };

    /// <summary>Translate a record about to be written by <paramref name="plan"/> (<see cref="EntryToWrite"/>): format its selected items and
    /// convert its display items (ISO §2023:13.18.24.4 GR8; §2023:13.18.13.4 GR4, GR5, formatting first on output). The record has the bytes the RECORD clause gives it
    /// (§2023:13.18.43.4 GR13), and the entry says which items those bytes are (§2023:13.18.24.4 GR3): the medium holds the items they reach, one that is its own characters there cut
    /// where they end, and then the bytes past the entry. A record that ends inside an item with a text of another form has none (<see cref="Failure.PartOfItem"/>). No DEPENDING ON data item is read: a statement that sends a record of a table reads it when it forms the record, and the record a
    /// SORT or MERGE returns has the size it was read with, "regardless of the content of the data item" (§2023:14.9.40.4 GR15 b, §2023:14.9.24.4 GR12 b).</summary>
    /// <param name="plan">The plan of the record's entry.</param>
    /// <param name="internalImage">The record as the program holds it, at its size.</param>
    /// <param name="external">The record as the medium holds it; empty when the translation fails.</param>
    /// <returns><see cref="Failure.None"/> and the external image, or the reason there is none.</returns>
    internal Failure ToExternal(RecordPlan plan, string internalImage, out string external)
    {
        external = "";
        if (plan.WholeItem)
        {
            if (plan.Steps[0].Kind is not RecordStepKind.Display) { external = internalImage; return Failure.None; }
            if (!Converted(internalImage, out external)) return Failure.CharacterWithoutImage;
            return Failure.None;
        }
        int size = internalImage.Length;
        var text = new StringBuilder(Math.Max(size, plan.Width) + 16);
        foreach (var step in plan.Steps)
        {
            if (step.Offset >= size) break;
            var failure = EncodeStep(step, internalImage, out string piece);
            if (failure is not Failure.None) return failure;
            text.Append(piece);
        }
        if (size > plan.Width)
        {
            string past = internalImage[plan.Width..];   // the bytes past the entry belong to no item: they are the record's own characters
            if (!plan.National && !Converted(past, out past)) return Failure.CharacterWithoutImage;
            text.Append(past);
        }
        external = text.ToString();
        return Failure.None;
    }

    /// <summary>Whether the medium holds an item as a text that is not the item's own characters, so that a part of the item has no text and a part of the text is no part of
    /// the item. An item that is its own characters there is one whose bytes a record may end among, as in a file without a FORMAT clause.</summary>
    private bool IsReformatted(in RecordStep step) => Formats(step.Kind) && step.Kind switch
    {
        RecordStepKind.Display => false,
        RecordStepKind.Zoned or RecordStepKind.NationalNumeric => !ExternalNumber.IsItsImage(step.Profile),
        _ => true,
    };

    /// <summary>Whether the CODE-SET alphabet converts an item that is its own characters on the medium: one of usage display (§2023:13.18.13.4 GR4).</summary>
    private static bool IsDisplay(RecordStepKind kind) => kind is RecordStepKind.Display or RecordStepKind.Zoned;

    private bool Formats(RecordStepKind kind) => kind switch
    {
        RecordStepKind.Display or RecordStepKind.Zoned or RecordStepKind.NationalNumeric => (_kinds & RecordFormatKinds.Character) != 0,
        RecordStepKind.Numeric or RecordStepKind.Float => (_kinds & RecordFormatKinds.Numeric) != 0,
        RecordStepKind.BitRun => (_kinds & RecordFormatKinds.Bit) != 0,
        _ => false,
    };

    /// <summary>The characters a step contributes to the external image of the record <paramref name="record"/>, which reaches it.</summary>
    /// <returns><see cref="Failure.None"/>, or why the bytes of the record there have no text.</returns>
    private Failure EncodeStep(in RecordStep step, string record, out string piece)
    {
        string window = record.Substring(step.Offset, Math.Min(step.Length, record.Length - step.Offset));
        piece = window;
        if (!IsReformatted(step))
            return IsDisplay(step.Kind) && !Converted(window, out piece) ? Failure.CharacterWithoutImage : Failure.None;
        if (step.Kind is RecordStepKind.BitRun)
        {
            var bits = new StringBuilder();
            int variable = step.Bits!.Length - step.VariableItems * 2;
            for (int i = 0; i < step.Bits.Length && step.Bits[i] < record.Length * 8; i += 2)
            {
                if (step.Bits[i] + step.Bits[i + 1] > record.Length * 8)
                {
                    if (i >= variable && step.Bits[i] > (record.Length - 1) * 8) break;   // filler after the last occurrence the record has (VariableItems)
                    return Failure.PartOfItem;
                }
                bits.Append(CobolBits.ReadWindow(record, step.Bits[i], step.Bits[i + 1]));
            }
            piece = bits.ToString();
        }
        else if (window.Length < step.Length) return Failure.PartOfItem;
        else if (step.Kind is RecordStepKind.NationalNumeric)
        {
            piece = NationalText(ExternalNumber.TextOf(NationalCharacters(window), step.Profile));
            return Failure.None;
        }
        else piece = step.Kind is RecordStepKind.Float ? ExternalNumber.FloatTextOf(window, step.Profile) : ExternalNumber.TextOf(window, step.Profile);
        return Converted(piece, out piece) ? Failure.None : Failure.CharacterWithoutImage;
    }

    /// <summary>The alphanumeric CODE-SET alphabet's replacement of the native characters of <paramref name="text"/>
    /// (§2023:13.18.13.4 GR6b); the text itself when the file has none.</summary>
    private bool Converted(string text, out string converted)
    {
        if (_codeSet is null) { converted = text; return true; }
        if (_codeSet.HasCharacterWithoutImage(text)) { converted = ""; return false; }
        converted = _codeSet.ToMedium(text);
        return true;
    }

    // ── External → internal (READ) ───────────────────────────────────────────────────────────────────────────────────

    /// <summary>The plan of the record description entry a record just read is translated by (§2023:13.18.24.4 GR2), selected by the conditional variable of the SELECT
    /// WHEN clauses, whose conditions it evaluates.</summary>
    /// <returns><see cref="Failure.None"/> and the plan, or the reason there is none.</returns>
    /// <param name="external">The record as the medium holds it.</param>
    /// <param name="operandEntry">The key of the INTO operand's entry the READ names, for a file with no record description entry
    /// (<see cref="ByStatementOperand"/>).</param>
    /// <param name="plan">The plan selected; the first one when none is.</param>
    /// <param name="extents">The extent table the record was sent with, or null.</param>
    /// <param name="fixedForm">The record is in the form a file of fixed-length records holds it in.</param>
    internal Failure EntryRead(string external, string? operandEntry, RecordExtents? extents, bool fixedForm, out RecordPlan plan)
    {
        plan = _plans[0];
        if (ByStatement) plan = OperandPlan(operandEntry);
        else if (Selects)
        {
            int index;
            try { index = FirstTrue(entry => SelectorImage(entry, external, extents, fixedForm)); }
            catch (FormatException) { return Failure.NotRepresentable; }
            if (index is NoSelection) return Failure.NoRecordSelected;
            plan = _plans[index];
        }
        plan = Placed(plan, external, extents, fixedForm, external: true);
        return Failure.None;
    }

    /// <summary>Translate a record just read by <paramref name="plan"/> (<see cref="EntryRead"/>): restore its selected items and convert its display items
    /// (§2023:13.18.24.4 GR9; §2023:13.18.13.4 GR4, GR5, code-set conversion first on input). The record holds what its length says, whatever a DEPENDING ON data item says:
    /// the items the text reaches, one that is its own characters there cut where the text ends, and then the bytes past the entry. The part of the record area to the right of the last
    /// valid character is undefined, and the READ is successful (§2002:14.8.29.3 GR13; §2023:14.9.30.4 GR14). A text that ends inside an item of another form
    /// (<see cref="IsReformatted"/>) holds no content of the item: there is no item to restore (GR9), and the READ is unsuccessful.</summary>
    /// <param name="plan">The plan of the record's entry.</param>
    /// <param name="external">The record as the medium holds it.</param>
    /// <param name="maximum">The most characters of the text the record has: it is cut there (§2023:14.9.30.4 GR14), and an item of another form whose text the cut falls in
    /// is restored from the whole of it.</param>
    /// <param name="spacesLost">The record is a line, which lost the spaces at its end when it was written: the item of another form that the line ends in has them again.</param>
    /// <param name="internalImage">The record as the program holds it; empty when the translation fails.</param>
    /// <returns><see cref="Failure.None"/> and the internal image, or the reason there is none.</returns>
    internal Failure ToInternal(RecordPlan plan, string external, int maximum, bool spacesLost, out string internalImage)
    {
        internalImage = "";
        try
        {
            internalImage = Decode(plan, external, maximum, stopAfterOffset: -1, spacesLost);
            return Failure.None;
        }
        catch (FormatException)
        {
            return Failure.NotRepresentable;
        }
    }

    /// <summary>The internal image up to the end of the conditional variable of the SELECT WHEN conditions as the entry <paramref name="plan"/> divides the record: the bytes before it
    /// are unspecified (zero), the variable's own bytes are restored. Its external position is the sum of the external widths of
    /// the steps before it: SELECT WHEN SR4 gives every entry the same position, and SR5 makes it the first
    /// item when the FORMAT clause is written. A record that ends in the variable, or before it, has spaces there.</summary>
    private string SelectorImage(RecordPlan plan, string external, RecordExtents? extents, bool fixedForm)
    {
        bool moves = PartsBeforeSelector(plan) > 0;
        int[] lengths = moves ? LengthsBeforeSelector(plan, external, extents, fixedForm, external: true) : [];
        int at = _selectorOffset + lengths.Sum();
        string prefix = Decode(moves ? Expanded(plan, lengths, null) : plan, external, int.MaxValue, stopAfterOffset: at, spacesLost: true).PadRight(at + SelectorLength(plan));
        return moves ? WithoutParts(plan, prefix, lengths) : prefix;
    }

    private static InvalidOperationException StatementEntryRequired() =>
        new("a file with no record description entry formats a record by the entry of its statement's operand: the statement named none");

    /// <summary>The internal image of a record on the medium, its items restored one after another until the text ends, or up to the item at
    /// <paramref name="stopAfterOffset"/> when that is not negative.</summary>
    /// <exception cref="FormatException">The text of an item is not the representation of any content of the item.</exception>
    private string Decode(RecordPlan plan, string external, int maximum, int stopAfterOffset, bool spacesLost)
    {
        int length = Math.Min(external.Length, maximum);
        if (plan.WholeItem)
        {
            string whole = external[..length];
            return plan.Steps[0].Kind switch
            {
                RecordStepKind.Display => Restored(whole),
                RecordStepKind.BitRun when Formats(RecordStepKind.BitRun) => CobolBits.WriteWindow(new string(StorageByte.ToChar(0), (length + 7) / 8), 0, Restored(whole)),
                _ => whole,
            };
        }
        var image = new char[plan.Width];
        Array.Fill(image, StorageByte.ToChar(0));
        int at = 0;   // the position in the external image
        int end = 0;  // the end of the last item the record holds
        foreach (var step in plan.Steps)
        {
            if (at >= length) return Items();
            int width = ExternalWidth(step);
            bool reformatted = IsReformatted(step);
            string text = external.Substring(at, Math.Min(width, (reformatted ? external.Length : length) - at));
            string bytes = reformatted ? DecodeStep(step, text, spacesLost) : IsDisplay(step.Kind) ? Restored(text) : text;
            bytes.CopyTo(0, image, step.Offset, bytes.Length);
            at += width;
            end = step.Offset + bytes.Length;
            if (step.Offset == stopAfterOffset) return Items();
        }
        if (at >= length) return Items();
        return Items() + (plan.National ? external[at..length] : Restored(external[at..length]));   // the bytes past the entry belong to no item: they are the record's own characters

        string Items() => new(image, 0, end);
    }

    /// <summary>The bytes of an item whose text is of another form than the item (<see cref="IsReformatted"/>).</summary>
    /// <exception cref="FormatException">The text is not the representation of any content of the item, or of an item of the run.</exception>
    private string DecodeStep(in RecordStep step, string text, bool spacesLost)
    {
        if (step.Kind is RecordStepKind.BitRun) return BitRunImage(step, Restored(text));   // a text of bits ends in no space
        int width = ExternalWidth(step);
        if (spacesLost) text = text.PadRight(width, MediumSpace);
        if (text.Length < width) throw new FormatException("the record ends inside the text of an item");
        return step.Kind switch
        {
            RecordStepKind.NationalNumeric => NationalText(ExternalNumber.ImageOf(NationalCharacters(text), step.Profile)),
            RecordStepKind.Float => ExternalNumber.FloatImageOf(Restored(text), step.Profile),
            _ => ExternalNumber.ImageOf(Restored(text), step.Profile),
        };
    }

    /// <summary>The bytes of the items of a run that <paramref name="bits"/> holds, which ends with one of them: the bytes those items reach.</summary>
    /// <exception cref="FormatException">The text ends inside an item.</exception>
    private static string BitRunImage(in RecordStep step, string bits)
    {
        var run = new char[step.Length];
        Array.Fill(run, StorageByte.ToChar(0));
        int from = 0, end = 0;
        for (int i = 0; i < step.Bits!.Length && from < bits.Length; i += 2)
        {
            int count = step.Bits[i + 1], start = step.Bits[i] - step.Offset * 8;
            if (from + count > bits.Length) throw new FormatException("the record ends inside the text of an item");
            CobolBits.WriteWindowInto(run, start, bits.Substring(from, count));
            from += count;
            end = (start + count + 7) / 8;
        }
        return new string(run, 0, end);
    }

    /// <summary>The native characters of an alphanumeric CODE-SET alphabet's coded characters (§2023:13.18.13.4 GR6a).</summary>
    private string Restored(string text) => _codeSet is null ? text : _codeSet.ToNative(text);

    /// <summary>How many characters of the external image a step occupies (the width of the text it is formatted to, else its own bytes).</summary>
    private int ExternalWidth(in RecordStep step)
    {
        if (!Formats(step.Kind)) return step.Length;
        return step.Kind switch
        {
            RecordStepKind.Zoned or RecordStepKind.Numeric => ExternalNumber.Width(step.Profile, step.Length),
            RecordStepKind.NationalNumeric => ExternalNumber.Width(step.Profile, step.Length / NationalImage.BytesPerNational) * NationalImage.BytesPerNational,
            RecordStepKind.Float => ExternalNumber.FloatWidth(step.Profile),
            RecordStepKind.BitRun => BitCount(step),
            _ => step.Length,
        };
    }

    private static int BitCount(in RecordStep step)
    {
        int bits = 0;
        for (int i = 1; i < step.Bits!.Length; i += 2) bits += step.Bits[i];
        return bits;
    }

    /// <summary>The characters of a national window's UTF-16BE byte pairs.</summary>
    private static string NationalCharacters(string window) => NationalImage.ReadWindow(window, 0, window.Length / NationalImage.BytesPerNational);

    /// <summary>The UTF-16BE byte pairs of a run of national positions.</summary>
    private static string NationalText(string text) => NationalImage.Bytes(text);
}
