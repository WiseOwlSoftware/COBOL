// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>What ONE operand of a SET statement IS, as the seventeen general formats of ISO §2023:14.9.39.2
/// distinguish operands. One member per brace the printed formats write, so a format's admissibility is a SET of
/// these and never a scalar "the category of operand zero".
/// <para>The members are properties of the ITEM (§2023:8.5.2.1 Table 2's class and category, §2023:13.18.38's index-name,
/// §2023:13.18.38.3 SR30's register), so the same classification answers for a RECEIVING operand — which is what
/// selects the format — and for a SENDING one, which §2023:14.9.39.2 constrains in each format's own sending brace
/// (<see cref="SetFormatSelection.SelectForTo"/>).</para></summary>
internal enum SetOperandKind
{
    /// <summary>The reference identifies nothing resolvable here. NOT a category verdict: the committing
    /// resolution that follows reports it (the R30 probe contract), so selection ignores these operands rather
    /// than letting an undefined name pick — or veto — a format.</summary>
    Unclassified,
    /// <summary>An INDEXED BY index-name (§2023:13.18.38) — index-name-1 (Format 1) / index-name-3 (Format 2).</summary>
    IndexName,
    /// <summary>A USAGE INDEX data item — class index, §2023:8.5.2.1 Table 2; identifier-1's first alternative.</summary>
    IndexDataItem,
    /// <summary>An integer data item (§2023:14.9.39.3 SR1's second alternative, <see cref="PicInfo.IsIntegerDescription"/>).</summary>
    IntegerItem,
    /// <summary>A resolvable data item that is none of the above — admitted by Format 1's <c>identifier-1</c>
    /// BRACE and refused by its SR1 CATEGORY rule, which is a screen of its own, not a format
    /// selection question. Selection therefore treats it as a Format-1 receiver.</summary>
    OtherDataItem,
    /// <summary>An OCCURS DYNAMIC CAPACITY register — data-name-2, §2023:14.9.39.3 SR29 (Format 14).</summary>
    CapacityRegister,
    /// <summary>A dynamic-length elementary item — data-name-3, §2023:14.9.39.3 SR33 (Format 16).</summary>
    DynamicLength,
    /// <summary>Category data-pointer — identifier-5 (Format 7, SR17) / identifier-9 (Format 10, SR23).</summary>
    DataPointer,
    /// <summary>Category program-pointer — identifier-7 (Format 9, SR21).</summary>
    ProgramPointer,
    /// <summary>Category function-pointer — identifier-12 (Format 8, SR20).</summary>
    FunctionPointer,
    /// <summary>Class object — identifier-3 (Format 5, SR8).</summary>
    ObjectReference,
    /// <summary>A message-tag data item — data-name-4 / data-name-5 (Format 17, §2023:14.9.39.3 SR35 "Data-name-4
    /// and data-name-5 shall be message-tag data items"). §2023:13.18.60.4 GR9 makes the class and category of such
    /// an item message-tag, which no other printed receiving brace names — so it selects Format 17 and nothing
    /// else, which this implementation provides and <c>SetPointerBinder.BindMessageTagSet</c> binds.</summary>
    MessageTag,
}

/// <summary>The ISO §2023:14.9.39.2 general format a SET statement selects. Only the formats whose GRAMMAR shape is
/// shared — and so must be told apart semantically — appear here; the formats a reserved word already
/// discriminates (3 switch, 4 condition, 6 attribute, 11/12 locale, 13 last-exception, 15 content) are chosen in
/// <c>SetBinder.BindSet</c> by their own alternative.
/// <para>⛔ FORMAT 17 IS ONE OF THEM: <c>SET MT-A TO MT-B</c> / <c>SET MT-A TO NULL</c> select
/// it by the message-tag operand's category, so the message-tag rules (§2023:14.9.39.3 SR35) speak, and no other format's
/// screen does — a rule about a format the program is not.</para></summary>
internal enum SetFormat
{
    /// <summary>Format 1 — index-assignment.</summary>
    F1,
    /// <summary>Format 2 — index-arithmetic.</summary>
    F2,
    /// <summary>Format 5 — object-reference-assignment.</summary>
    F5,
    /// <summary>Format 7 — data-pointer-assignment.</summary>
    F7,
    /// <summary>Format 8 — function-pointer-assignment.</summary>
    F8,
    /// <summary>Format 9 — program-pointer-assignment.</summary>
    F9,
    /// <summary>Format 10 — data-pointer-arithmetic.</summary>
    F10,
    /// <summary>Format 14 — dynamic-capacity-table.</summary>
    F14,
    /// <summary>Format 16 — dynamic-length-elementary-data-item.</summary>
    F16,
    /// <summary>Format 17 — message-tag. The DATA half of the Annex A.3 item-4 asynchronous messaging facility,
    /// which this implementation provides (docs/CONFORMANCE.md DOC-A.3-4).</summary>
    F17,
}

/// <summary>Which written shape the receiving operands stand in — the two grammar rules that carry more than one
/// general format (<c>setToStatement</c> and
/// <c>setIndexStatement</c>).</summary>
[Flags]
internal enum SetDirections
{
    /// <summary><c>SET … TO …</c>.</summary>
    To = 1,
    /// <summary><c>SET … {UP|DOWN} BY …</c>.</summary>
    UpDown = 2,
    /// <summary>Both (Format 14 is written all three ways).</summary>
    Any = To | UpDown,
}

/// <summary>⛔ THE ONE PLACE A SET STATEMENT'S GENERAL FORMAT IS CHOSEN (ISO §2023:14.9.39.2).
/// <para>Several of §2023:14.9.39.2's seventeen printed formats share one token shape, so the format is a SEMANTIC
/// question — and §2023:14.9.39.2 asks it of the whole receiving brace, every one of which is written
/// <c>{ … } …</c> (one or more operands). Before this, each candidate format peeked at <c>receivers[0]</c> — and
/// at the SENDER — on its own, so the SAME two operands gave a correct SR23 diagnostic in one order and a
/// run-time crash in the other, and a statement no printed format admits fell through to Format 1/2 arithmetic.
/// A scalar "the category of operand zero" would stand in for what the standard makes a
/// SET-valued question (feedback_model_the_rule_shape_not_one_case).</para>
/// <para><b>The shape.</b> Classify every receiving operand ONCE (<see cref="KindOf"/>), then pick the single
/// row of <see cref="Formats"/> whose printed receiving brace admits ALL of them. When no row does, pick the
/// NEAREST row — the first, in specificity order, that admits ANY of them — and the selected format's OWN
/// syntax rule then refuses the operands it does not admit, BY NAME and in the format's own words. That is what
/// makes the two orders agree: <c>SET P1 WS-N UP BY 4</c> and <c>SET WS-N P1 UP BY 4</c> both select Format 10
/// and both draw SR23 against WS-N. When nothing matches at all there IS no format, and
/// <see cref="ReportNoFormat"/> says so instead of executing the statement as Format 1/2.</para>
/// <para><b>The sender does not select — except against Format 1's catch-all brace.</b> §2023:14.9.39.2 writes the
/// format's identity into its receiving brace; the sending brace is then constrained by that format's own syntax
/// rules (SR9 for Format 5, SR17/SR20/SR21 for the carriers). Routing on the sender is what let <c>SET U TO 5</c>
/// — an object-reference receiver with a literal sender — escape every operand rule and abort at run time:
/// the re-route's precondition was "the sender is exactly one bare data reference", so it
/// declined, and nothing stood behind it. The ONE case where the sender still decides is the one where the
/// receiving brace says nothing: Format 1's <c>identifier-1</c> admits any identifier, so a receiving list can
/// select Format 1 while the SENDER is of a category Format 1's own sending brace cannot hold —
/// <c>arithmetic-expression-1</c> takes numeric operands only (§2023:8.8.1.1) and SR2 makes <c>identifier-2</c> class
/// index. A data item of class object, or of category data-pointer / program-pointer / function-pointer, is
/// admitted as a sending operand by exactly ONE printed format each (Format 5, 7, 9, 8), so that is the format
/// the statement is, and its own receiving rule refuses the receiver BY NAME. Before this,
/// <c>SET N4 TO U</c> reached the ARITHMETIC screen and was reported as "'U' is not a numeric operand"
/// (COBOL0844) — true of §2023:8.8.1.1 and silent about §2023:14.9.39.3 SR8, which is the rule the program broke.
/// <see cref="SelectForTo"/> is that arm; <see cref="Select"/> stays the receiving-list-only answer.</para></summary>
internal sealed class SetFormatSelection(BinderContext ctx, StatementBindContext host)
{
    /// <summary>The receiving data references of a SET format, in source order — every one a data reference once
    /// <c>SetBinder.RefuseNonReceivable</c> has passed the statement.</summary>
    internal static Core.DataReferenceContext[] Receivers(Core.SetReceivingIdentifierContext[] receivers) =>
        Array.ConvertAll(receivers, r => r.dataReference());

    /// <summary>The receiving data references of a <c>setToStatement</c> that spells no ADDRESS phrase (the Format-7
    /// statements that do go to <c>PtrBinder.BindSetAddress</c> with their receivers whole).</summary>
    internal static Core.DataReferenceContext[] Receivers(Core.SetToReceiverContext[] receivers) =>
        Array.ConvertAll(receivers, r => r.dataReference());

    /// <summary>One table row: the receiving brace as printed, plus the syntax rule that governs the operands it
    /// admits. <see cref="Mask"/> is <see cref="Admits"/> as a bit per
    /// <see cref="SetOperandKind"/>, computed once at class initialization: selection runs at every SET
    /// statement in the program, and the set algebra it needs ("are all present kinds admitted", "is any") is a
    /// single machine instruction over a mask where it would otherwise allocate a <c>HashSet</c> per statement.
    /// <para><see cref="IntroducedIn"/> is the first edition (85/2002/2014/2023, the <see cref="EditionInfo"/> year)
    /// whose general-format list prints this format; the diagnostics name only the rows the compiled edition has.
    /// Formats 5, 7, 9 and 10 begin at 2002 (§2002:14.8.35.1 prints them; the registry rows
    /// <c>set-object-reference-2002</c>, <c>set-program-pointer-2002</c>, <c>pointer-arithmetic-2002</c>), Format 8 at
    /// 2014 (<c>set-function-pointer-2014</c>), Format 14 at 2014 (<c>occurs-dynamic-2014</c>: Annex E compares only
    /// 2014 with 2023 and lists no SET Format 14), Formats 16 and 17 at 2023 (VERSION_CHANGE_REFERENCE row 60;
    /// <c>usage-message-tag-2023</c>).</para>
    /// <see cref="Admits"/> stays the readable form the table is written in and the drift test reads.
    /// <para><see cref="SendsOnly"/> is the other half of the printed format: the operand kinds this format's
    /// SENDING brace admits and Format 1's does NOT (§2023:8.8.1.1 numeric operands and SR2's class index). A kind
    /// named here is named by exactly one row, which is what makes a sender able to identify the format when the
    /// receiving list landed on Format 1's catch-all brace — <see cref="SelectForTo"/>.</para></summary>
    private readonly record struct Row(
        SetFormat Format, SetDirections Dir, SetOperandKind[] Admits, SetOperandKind[] SendsOnly,
        string Rule, string Brace, int IntroducedIn, RowWording? At1985, RowWording? At2002, RowWording? At2014)
    {
        public uint Mask { get; } = Bits(Admits);

        public uint SendsMask { get; } = Bits(SendsOnly);
    }

    /// <summary>A row's wording in an edition older than 2023 that also prints its format, each in that edition's own
    /// numbering (kb/Work PB6488). §1985:VI.6.23.2 prints only Format 1 (index assignment) and Format 2 (index arithmetic)
    /// as receiver-taking SET formats — its Formats 3 and 4 are the switch and condition-name statements, chosen by
    /// their own alternative. §2002:14.8.35.1 has no function-pointer format, so its program-pointer and data-pointer
    /// arithmetic formats are Formats 8 and 9 where §2014:14.9.35.1 and §2023:14.9.39.2 print them as 9 and 10. A row
    /// carries the wording of exactly the editions that print its format (<c>SetFormatSelectionDriftTests</c>).</summary>
    /// <param name="Brace">The receiving brace as that edition prints it.</param>
    /// <param name="Rule">The syntax or general rule that governs the operands it admits, in that edition.</param>
    private readonly record struct RowWording(string Brace, string Rule);

    /// <summary>The clause that prints the SET formats in the governing edition.</summary>
    private string FormatsClause => ctx.Edition.Edition.CiteRule("§1985:VI.6.23.2", "§2023:14.9.39.2", y2002: "§2002:14.8.35.1", y2014: "§2014:14.9.35.1");

    /// <summary>The row's format exists in the compiled edition: <see cref="Row.IntroducedIn"/> is the first edition
    /// whose general-format list prints it.</summary>
    private bool InEdition(Row row) => new EditionWindow(row.IntroducedIn).IsInForceAt(ctx.Edition.DialectLevel);

    /// <summary>The row's receiving brace in the governing edition's words. A row the edition lacks is never named
    /// in <see cref="ReportNoFormat"/>'s list, but <see cref="ReportNotAdmitted"/> and
    /// <see cref="ReportNotSoleReceiver"/> name the SELECTED row, and selection reads the operands' kinds, not the
    /// edition: a refused declaration still binds its item, and an item the edition declares can select a format the
    /// edition does not print. Both are reached: a dynamic-length item is declarable from 2014
    /// (registry <c>dynamic-length-item-2014</c>) while Format 16 begins at 2023, so <c>SET D N TO 5</c> at
    /// <c>--std 2014</c> selects Format 16; and a CAPACITY register declared at 2002 (refused COBOL0900, still bound)
    /// selects Format 14, which begins at 2014. The brace is then labelled with the edition that introduced it
    /// instead of being printed as though the compiled edition had it;
    /// <c>SetFormatSelectionDriftTests.ASelectedRowTheEditionLacks_IsLabelledWithItsIntroducingEdition</c> pins the
    /// wording.</summary>
    private string BraceOf(Row row) =>
        !InEdition(row) ? $"{row.Brace} (a format first printed in COBOL-{row.IntroducedIn}, absent from this edition)"
        : ctx.Edition.Edition.Cite(row.At1985?.Brace ?? row.Brace, row.Brace, y2002: row.At2002?.Brace, y2014: row.At2014?.Brace);

    /// <summary>The row's governing rule in the governing edition's words (a row the edition lacks keeps the 2023
    /// rule, which <see cref="BraceOf"/> has already labelled).</summary>
    private string RuleOf(Row row) => !InEdition(row) ? row.Rule
        : ctx.Edition.Edition.Cite(row.At1985?.Rule ?? row.Rule, row.Rule, y2002: row.At2002?.Rule, y2014: row.At2014?.Rule);

    /// <summary>The kinds as a bit set — one bit per <see cref="SetOperandKind"/> member.</summary>
    private static uint Bits(IEnumerable<SetOperandKind> kinds)
    {
        uint m = 0;
        foreach (var k in kinds) m |= 1u << (int)k;
        return m;
    }

    /// <summary>⛔ ORDERED BY SPECIFICITY — the register/carrier formats first, Format 1's catch-all
    /// <c>identifier-1</c> brace LAST — because the nearest-row fallback reads it in order. A new amount- or
    /// carrier-taking format is a row here and nothing else; <c>SetFormatSelectionDriftTests</c> pins that
    /// within one direction no kind is admitted by two rows, so the table can never become ambiguous.</summary>
    private static readonly Row[] Formats =
    [
        new(SetFormat.F14, SetDirections.Any,    [SetOperandKind.CapacityRegister], [], "ISO §2023:14.9.39.3 SR29",
            "Format 14's receiving operand is data-name-2, a register defined in the CAPACITY phrase of a dynamic-capacity-table OCCURS clause", 2014,
            null, null, new("Format 14's receiving operand is data-name-2, a register defined in the CAPACITY phrase of a dynamic-capacity-table OCCURS clause", "ISO §2014:14.9.35.2 SR29")),
        new(SetFormat.F16, SetDirections.To,     [SetOperandKind.DynamicLength],    [], "ISO §2023:14.9.39.3 SR33",
            "Format 16's receiving operand is data-name-3, a dynamic-length elementary data item", 2023, null, null, null),
        new(SetFormat.F7,  SetDirections.To,     [SetOperandKind.DataPointer],
            [SetOperandKind.DataPointer],                                               "ISO §2023:14.9.39.3 SR17",
            "Format 7's receiving operand is identifier-5, of category data-pointer", 2002,
            null, new("Format 7's receiving operand is identifier-5, of category data-pointer", "ISO §2002:14.8.35.2 SR17"), new("Format 7's receiving operand is identifier-5, of category data-pointer", "ISO §2014:14.9.35.2 SR17")),
        new(SetFormat.F8,  SetDirections.To,     [SetOperandKind.FunctionPointer],
            [SetOperandKind.FunctionPointer],                                           "ISO §2023:14.9.39.3 SR20",
            "Format 8's receiving operand is identifier-12, of category function-pointer", 2014,
            null, null, new("Format 8's receiving operand is identifier-12, of category function-pointer", "ISO §2014:14.9.35.2 SR20")),
        new(SetFormat.F9,  SetDirections.To,     [SetOperandKind.ProgramPointer],
            [SetOperandKind.ProgramPointer],                                            "ISO §2023:14.9.39.3 SR21",
            "Format 9's receiving operand is identifier-7, of category program-pointer", 2002,
            null, new("Format 8's receiving operand is identifier-7, of category program-pointer", "ISO §2002:14.8.35.2 SR20"),
            new("Format 9's receiving operand is identifier-7, of category program-pointer", "ISO §2014:14.9.35.2 SR21")),
        new(SetFormat.F5,  SetDirections.To,     [SetOperandKind.ObjectReference],
            [SetOperandKind.ObjectReference],                                           "ISO §2023:14.9.39.3 SR8",
            "Format 5's receiving operand is identifier-3, an item of class object permitted as a receiving item", 2002,
            null, new("Format 5's receiving operand is identifier-3, an item of class object permitted as a receiving item", "ISO §2002:14.8.35.2 SR8"), new("Format 5's receiving operand is identifier-3, an item of class object permitted as a receiving item", "ISO §2014:14.9.35.2 SR8")),
        // Format 17 (message-tag). §2023:14.9.39.3 SR35 makes BOTH its operands message-tag data items, so the kind
        // names this row from either side and `SET N TO MT` is Format 17 just as `SET MT TO N` is; SetPointerBinder's
        // BindMessageTagSet refuses the operand that is not one.
        new(SetFormat.F17, SetDirections.To,     [SetOperandKind.MessageTag],
            [SetOperandKind.MessageTag],                                                "ISO §2023:14.9.39.3 SR35",
            "Format 17's receiving operand is data-name-4, a message-tag data item", 2023, null, null, null),
        new(SetFormat.F10, SetDirections.UpDown, [SetOperandKind.DataPointer],      [], "ISO §2023:14.9.39.3 SR23",
            "Format 10's receiving operand is identifier-9, of category data-pointer", 2002,
            null, new("Format 9's receiving operand is identifier-9, of category data-pointer", "ISO §2002:14.8.35.2 SR22"),
            new("Format 10's receiving operand is identifier-9, of category data-pointer", "ISO §2014:14.9.35.2 SR23")),
        new(SetFormat.F2,  SetDirections.UpDown, [SetOperandKind.IndexName],        [], "ISO §2023:14.9.39.2 Format 2 / §2023:14.9.39.4 GR4",
            "Format 2's receiving operand is index-name-3, an index-name of an INDEXED BY phrase", 85,
            new("Format 2's receiving operand is index-name-3, an index-name of an INDEXED BY phrase",
                "§1985:VI.6.23.2 Format 2 / §1985:VI.6.23.4 GR4"),
            new("Format 2's receiving operand is index-name-3, an index-name of an INDEXED BY phrase", "ISO §2002:14.8.35.1 Format 2 / §2002:14.8.35.3 GR3"),
            new("Format 2's receiving operand is index-name-3, an index-name of an INDEXED BY phrase", "ISO §2014:14.9.35.1 Format 2 / §2014:14.9.35.3 GR4")),
        // ⛔ LAST, AND DELIBERATELY WIDE. Format 1's brace is `{ index-name-1 | identifier-1 } …`: the BRACE
        // admits any identifier and SR1 ("a data item of class index or an integer data item") is a CATEGORY
        // screen over it, not a selection question: SetIndexBinder.ScreenIndexAssignmentReceiver asks it once Format 1
        // is chosen. Putting it here would make a failed screen look like a missing FORMAT and would
        // change the diagnostic every non-integer Format-1 receiver draws.
        new(SetFormat.F1,  SetDirections.To,
            [SetOperandKind.IndexName, SetOperandKind.IndexDataItem, SetOperandKind.IntegerItem, SetOperandKind.OtherDataItem],
            [],
            "ISO §2023:14.9.39.3 SR1",
            "Format 1's receiving operand is index-name-1 or identifier-1, a data item of class index or an integer data item", 85,
            new("Format 1's receiving operand is index-name-1 or identifier-1, an index data item or an elementary item described as an integer",
                "§1985:VI.6.23.3 SR2"),
            new("Format 1's receiving operand is index-name-1 or identifier-1, a data item of class index or an integer data item", "ISO §2002:14.8.35.2 SR1"),
            new("Format 1's receiving operand is index-name-1 or identifier-1, a data item of class index or an integer data item", "ISO §2014:14.9.35.2 SR1")),
    ];

    /// <summary>The rows, for the drift test that pins the table unambiguous.</summary>
    internal static IEnumerable<(SetFormat Format, SetDirections Dir, SetOperandKind[] Admits,
                                 SetOperandKind[] SendsOnly)> Rows =>
        Formats.Select(f => (f.Format, f.Dir, f.Admits, f.SendsOnly));

    /// <summary>Each row's introducing edition and whether it carries 1985 wording, for the drift test that pins the
    /// two together.</summary>
    internal static IEnumerable<(SetFormat Format, int IntroducedIn, bool HasWording1985, bool HasWording2002,
                                 bool HasWording2014)> RowEditions =>
        Formats.Select(f => (f.Format, f.IntroducedIn, f.At1985 is not null, f.At2002 is not null, f.At2014 is not null));

    /// <summary>What ONE receiving operand is (§2023:14.9.39.2's receiving braces, in the order that makes each
    /// answer decidable): the CAPACITY register first — it is implicitly defined at the OCCURS entry and is not
    /// a storage name (§2023:13.18.38.4 GR15) — then an index-name, which is not a data item at all (§2023:13.18.38.3 SR7),
    /// then the item's own description.
    /// <para>⛔ PURE. The probe is the R30 non-diagnosing form: a name that identifies nothing answers
    /// <see cref="SetOperandKind.Unclassified"/> and the committing resolution the selected format performs
    /// reports it, so a typo is never re-reported here and never steers the format.</para></summary>
    public SetOperandKind KindOf(Core.DataReferenceContext dref)
    {
        // ⛔ A PREDEFINED OBJECT REFERENCE IS CLASSIFIED BEFORE THE GENERAL LOOKUP. §2023:8.4.3.6.3 SR2 describes
        // EXCEPTION-OBJECT as "class object and category object reference", and NO data description entry
        // declares it — so the general resolution below answers "'EXCEPTION-OBJECT' is not defined"
        // (COBOL1639), which is false about a name the standard itself declares, and the statement then
        // binds as Format 1. Classified here, the receiving list selects Format 5 and the rule the program
        // actually broke is the one it draws: §2023:8.4.3.6.3 SR1, "EXCEPTION-OBJECT shall not be specified as a
        // receiving operand" (COBOL2196, reported by OoBindSetObjectRef — the SAME code the general receiving
        // chokepoint draws, because it is the same rule).
        // ⚠ Its three siblings never reach this classifier: NULL, SELF and SUPER are grammar TOKENS, which a SET
        // receiving list parses as a `nonReceivableIdentifier`, and SetBinder.BindSet refuses every
        // such receiver by its own rule (§2023:8.4.3.7.3 SR1 / §2023:8.4.3.8.3 SR2, the receiving chokepoint's form table)
        // before a format is selected. EXCEPTION-OBJECT is the one spelled as an ordinary word.
        if (ctx.Refs.IsExceptionObjectRegister(dref)) return SetOperandKind.ObjectReference;          // §2023:8.4.3.6.3 SR2
        // PAGE-COUNTER, LINE-COUNTER and LINAGE-COUNTER are integer data items the reference resolver gives no place (§2023:8.4.3.14.4 GR1,
        // §2023:8.4.3.15.4 GR1), so they are classified by what they are, never by the probe below.
        if (dref.Register() != SpecialRegister.None) return SetOperandKind.IntegerItem;               // SR1
        if (ctx.Refs.CapacityRegisterFor(dref, report: false) is not null) return SetOperandKind.CapacityRegister;   // SR29
        if (host.Operand.IndexFieldOf(dref) is not null) return SetOperandKind.IndexName;                // §2023:13.18.38.3 SR7
        if (ctx.Refs.Probe(dref) is not { } sniff) return SetOperandKind.Unclassified;
        return KindOfItem(sniff.Item, sniff.OperandCategory);
    }

    /// <summary>What a RESOLVED data item is, as §2023:14.9.39.2's braces distinguish operands — the half of
    /// <see cref="KindOf"/> that needs no reference, so a sender that IS an item without being written as a data
    /// reference (the temporary a function-identifier or an inline invocation returns — §2023:8.4.3.2.1, §2023:8.4.3.4.4 GR1) is
    /// classified by the SAME table as one that is.</summary>
    private static SetOperandKind KindOfItem(DataItem item, PicCategory? operandCategory)
    {
        if (item.IsDynamicLength) return SetOperandKind.DynamicLength;                                // SR33
        if (item.Pic is { Usage: Usage.Index }) return SetOperandKind.IndexDataItem;                  // §2023:8.5.2.1 Table 2
        if (ItemCategory.IsMessageTag(item)) return SetOperandKind.MessageTag;                        // SR35
        return operandCategory switch
        {
            PicCategory.Pointer => SetOperandKind.DataPointer,                 // SR17 / SR23
            PicCategory.ProgramPointer => SetOperandKind.ProgramPointer,       // SR21
            PicCategory.FunctionPointer => SetOperandKind.FunctionPointer,     // SR20
            PicCategory.ObjectReference => SetOperandKind.ObjectReference,     // SR8
            // A refused description says neither "integer" nor "not an integer": the entry's report is the one diagnostic (kb/Work PB8596).
            _ when item.Pic is { IsRecovery: true } => SetOperandKind.Unclassified,
            _ => item.Pic is { IsIntegerDescription: true }
                ? SetOperandKind.IntegerItem : SetOperandKind.OtherDataItem,  // SR1
        };
    }

    /// <summary>What a SET SENDER is, as the sending braces distinguish operands. A data
    /// reference is classified like a receiver; a function-identifier or inline invocation by the data item it
    /// references — its returned temporary when it has one (a user function's RETURNING item, an invocation's
    /// result), and class INDEX for an index intrinsic (§2023:15.2 GR6), which has no item but is of class index just
    /// as an index data item is. Anything else — a numeric or character intrinsic's computed value, a literal, an
    /// expression — is <see cref="SetOperandKind.Unclassified"/>: it names no carrier format's sending brace, and
    /// the format that takes it refuses it by its own rule.</summary>
    public SetOperandKind KindOfSender(SetSender sender)
    {
        if (sender.Ref is { } dref) return KindOf(dref);
        // SELF / SUPER: class object, category object reference (§2023:8.4.3.8.3 SR7) — Format 5's sending brace.
        if (sender.Predefined is not null) return SetOperandKind.ObjectReference;
        if (sender.TemporaryItem is { } temp)
            return KindOfItem(temp.Item, Table16Operand.Of(temp).Category);
        return sender.IdentifierClass is Table2Class.Index ? SetOperandKind.IndexDataItem : SetOperandKind.Unclassified;
    }

    /// <summary>Classify every receiving operand of one SET statement, in source order.</summary>
    public SetOperandKind[] KindsOf(IReadOnlyList<Core.DataReferenceContext> receivers)
    {
        var kinds = new SetOperandKind[receivers.Count];
        for (int i = 0; i < receivers.Count; i++) kinds[i] = KindOf(receivers[i]);
        return kinds;
    }

    /// <summary>THE format selection (ISO §2023:14.9.39.2). <paramref name="exact"/> is true when the chosen format's
    /// receiving brace admits EVERY classified operand; false when it is the nearest row and the format's own
    /// syntax rule is about to refuse the rest. Null when no printed format admits ANY of the operands — the
    /// residual arm, reported by <see cref="ReportNoFormat"/>.
    /// <para>Operands classified <see cref="SetOperandKind.Unclassified"/> are ignored: they carry no category
    /// evidence. When EVERY operand is unclassified the direction's own catch-all is chosen (Format 1 for TO;
    /// for UP/DOWN there is none but Format 2), so the statement still reaches a binder that reports the
    /// unresolved name.</para></summary>
    public static SetFormat? Select(IReadOnlyList<SetOperandKind> kinds, SetDirections dir, out bool exact)
    {
        exact = true;
        uint present = 0;
        foreach (var k in kinds)
            if (k != SetOperandKind.Unclassified) present |= 1u << (int)k;
        if (present == 0) return dir == SetDirections.UpDown ? SetFormat.F2 : SetFormat.F1;
        foreach (var row in Formats)                                         // every present kind admitted
            if ((row.Dir & dir) != 0 && (present & ~row.Mask) == 0) return row.Format;
        exact = false;
        foreach (var row in Formats)                                         // the NEAREST row — any admitted
            if ((row.Dir & dir) != 0 && (present & row.Mask) != 0) return row.Format;
        return null;
    }

    /// <summary>THE format selection for the <c>SET … TO …</c> shape, where §2023:14.9.39.2 also prints a SENDING
    /// brace per format. <see cref="Select"/>'s answer stands, with ONE exception: when the receiving list
    /// selected Format 1 — whose <c>identifier-1</c> brace admits any identifier — and the sender is of a
    /// category Format 1's own sending brace cannot hold, the statement is the format whose sending brace DOES
    /// name that category, and that format's receiving rule refuses the receiver by name.
    /// <para>Format 1's sending brace is <c>{ arithmetic-expression-1 | index-name-2 | identifier-2 }</c>:
    /// §2023:8.8.1.1 admits only numeric operands in an arithmetic expression and §2023:14.9.39.3 SR2 makes identifier-2
    /// "a data item of class index", so an item of class object or of category data-/program-/function-pointer
    /// is admissible in NO Format-1 sending position — while each is named by exactly one other format's
    /// sending brace (<see cref="Row.SendsOnly"/>). Without this the sender reached the arithmetic screen and
    /// the user was told "'U' is not a numeric operand" (§2023:8.8.1.1) about a statement whose broken rule is
    /// §2023:14.9.39.3 SR8 (the two OO reds that dropped this cluster from train 40).</para>
    /// <para>⛔ ONLY over Format 1. Every other row's receiving brace is category-specific, so its own sender
    /// rule is already the one that speaks, and only a receiving list carrying real category evidence is
    /// narrowed: an all-unclassified list still reaches the binder that reports the undefined NAME (R30), never
    /// a rule about a category nobody could read.</para></summary>
    public SetFormat? SelectForTo(IReadOnlyList<SetOperandKind> kinds, SetSender sender, out bool exact)
    {
        var format = Select(kinds, SetDirections.To, out exact);
        if (format != SetFormat.F1 || !sender.IsIdentifierOperand) return format;
        bool anyEvidence = false;
        foreach (var k in kinds) anyEvidence |= k != SetOperandKind.Unclassified;
        if (!anyEvidence) return format;
        // The sender is classified only here — one extra probe per `SET … TO <identifier>` whose receiving
        // list is Format 1's, and none at all for the carrier and register formats.
        uint senderBit = 1u << (int)KindOfSender(sender);
        foreach (var row in Formats)
            if ((row.Dir & SetDirections.To) != 0 && (row.SendsMask & senderBit) != 0)
            {
                exact = false;
                return row.Format;
            }
        return format;
    }

    /// <summary>⛔ THE RECEIVING OPERANDS OF A SET, AS THE PROGRAMMER WROTE THEM — the ONE place a SET
    /// diagnostic spells its receiver list (the sweep that finished the elision family).
    /// <para>Every receiving brace in §2023:14.9.39.2 is written <c>{ … } …</c>, so every SET diagnostic about a
    /// receiver is about a LIST, and nine call sites had each written their own
    /// <c>string.Join(' ', refs.Select(r =&gt; $"'{r.GetText()}'"))</c>. The duplication was not the harm: the
    /// harm was that five OTHER messages, holding the same list, opened <c>SET … TO</c> with a U+2026 instead,
    /// and the diagnostic renderer transliterates U+2026 to ASCII — so the user read <c>SET . TO SELF</c>, a
    /// statement nobody wrote. With one helper the naming is what a new arm reaches for, which is what makes
    /// the next SET diagnostic name its receivers without anyone remembering to.</para></summary>
    public static string Written(IReadOnlyList<Core.DataReferenceContext> receivers) =>
        string.Join(' ', receivers.Select(r => $"'{WrittenSource.Of(r)}'"));

    /// <summary>COBOL2112 — the residual arm §2023:14.9.39.2 needs and did not have: NO printed general format's
    /// receiving brace admits these operands, so the statement is refused rather than executed as Format 1/2
    /// arithmetic (<c>SET WS-N UP BY 4</c> over <c>PIC 9(4)</c> ran, and answered 5).</summary>
    /// <param name="amount">The sending/amount operand AS WRITTEN. ⛔ Never a U+2026 ellipsis: the diagnostic
    /// renderer transliterates it to ASCII, and the user then reads a statement nobody wrote.</param>
    public void ReportNoFormat(IReadOnlyList<Core.DataReferenceContext> receivers,
                              IReadOnlyList<SetOperandKind> kinds, SetDirections dir, string amount)
    {
        using var atReceiver = ctx.Edition.At(receivers[0]);
        string written = Written(receivers);
        string what = string.Join("; ", receivers
            .Select((r, i) => $"'{WrittenSource.Of(r)}' is {Describe(kinds[i])}")
            .Distinct());
        // Only the formats the compiled edition prints are named: a row introduced later is absent.
        string braces = string.Join("; ", Formats
            .Where(f => (f.Dir & dir) != 0 && InEdition(f)).Select(BraceOf));
        ctx.Edition.Error(DiagnosticCatalog.SetNoFormatAdmitsReceiver,
            $"SET {written} {(dir == SetDirections.UpDown ? "UP/DOWN BY" : "TO")} {amount}: no SET general format "
            + $"admits this receiving operand list — {what}, and {braces} ({FormatsClause})");
    }

    /// <summary>COBOL2112 over the operands a SELECTED format does not admit — the arm for the formats whose
    /// own binder screens only what it can resolve (Format 2's index-names). The carrier formats report their own SR through their own binder instead, which is why this is
    /// not called for them.</summary>
    /// <returns>True when a receiver was reported (the FIRST the brace does not admit); false when the brace admits
    /// them all and nothing was reported.</returns>
    public bool ReportNotAdmitted(IReadOnlyList<Core.DataReferenceContext> receivers,
                                  IReadOnlyList<SetOperandKind> kinds, SetFormat format)
    {
        var row = Formats.First(f => f.Format == format);
        for (int i = 0; i < receivers.Count; i++)
        {
            if (kinds[i] == SetOperandKind.Unclassified || row.Admits.Contains(kinds[i])) continue;
            using var atReceiver = ctx.Edition.At(receivers[i]);
            ctx.Edition.Error(DiagnosticCatalog.SetNoFormatAdmitsReceiver,
                $"SET '{WrittenSource.Of(receivers[i])}': {BraceOf(row)}, and '{WrittenSource.Of(receivers[i])}' is "
                + $"{Describe(kinds[i])} ({RuleOf(row)})");
            return true;
        }
        return false;
    }

    /// <summary>A receiving list that is not the SOLE receiver of a format whose printed receiving operand carries NO
    /// ellipsis — Format 14's <c>data-name-2</c> and Format 16's <c>data-name-3</c> are each ONE operand (§2023:14.9.39.2) —
    /// so the statement is not of that format, and the format's own rule about the operand (SR29, SR33) is broken by none of
    /// the other receivers: <c>SET N C TO IX</c> is an index assignment, in which N may stand.
    /// <para>⛔ THE OPERAND AT FAULT IS THE ONE THAT NEEDS THE FORMAT. A CAPACITY register "shall not be referenced as a
    /// receiving item, except as the operand of a variable-table format SET statement" (§2023:13.18.38.3 SR32), so each register
    /// of the list is refused by that rule (COBOL6001), at the register. A dynamic-length item has no such rule of its own; the
    /// list is refused by its count (COBOL2112).</para>
    /// <para>⛔ ORDER-FREE. The selection chose this format as the NEAREST row for any list that holds one of its operands,
    /// in any position; the verdict never depends on where they stand.</para></summary>
    public void ReportNotSoleReceiver(IReadOnlyList<Core.DataReferenceContext> receivers,
                                      IReadOnlyList<SetOperandKind> kinds, SetFormat format)
    {
        var row = Formats.First(f => f.Format == format);
        string sole = $"{BraceOf(row)} — ONE operand, written with no ellipsis, and {receivers.Count} receiving operands are "
            + $"specified ({FormatsClause})";
        if (format != SetFormat.F14)
        {
            ctx.Edition.Error(DiagnosticCatalog.SetNoFormatAdmitsReceiver, $"SET {Written(receivers)}: {sole}");
            return;
        }
        for (int i = 0; i < receivers.Count; i++)
        {
            if (kinds[i] != SetOperandKind.CapacityRegister) continue;
            using var at = ctx.Edition.At(receivers[i]);
            ctx.Edition.Error(DiagnosticCatalog.CapacityRegisterReceiving,
                $"SET '{WrittenSource.Of(receivers[i])}': the CAPACITY register shall not be a receiving operand "
                + "except in a SET statement Format 14 ("
                + ctx.Edition.Edition.CiteRuleFrom2014("§2014:13.18.38.2 SR32", "§2023:13.18.38.3 SR32") + $"), and {sole}");
        }
    }

    /// <summary>The operand's kind in the standard's own words, for a diagnostic.</summary>
    private static string Describe(SetOperandKind k) => k switch
    {
        SetOperandKind.IndexName => "an index-name",
        SetOperandKind.IndexDataItem => "an index data item",
        SetOperandKind.IntegerItem => "an integer data item",
        SetOperandKind.CapacityRegister => "a dynamic-capacity register",
        SetOperandKind.DynamicLength => "a dynamic-length elementary item",
        SetOperandKind.DataPointer => "of category data-pointer",
        SetOperandKind.ProgramPointer => "of category program-pointer",
        SetOperandKind.FunctionPointer => "of category function-pointer",
        SetOperandKind.ObjectReference => "of class object",
        SetOperandKind.MessageTag => "a message-tag data item",
        SetOperandKind.OtherDataItem => "neither an index-name nor an integer data item",
        _ => "not resolvable here",
    };
}
