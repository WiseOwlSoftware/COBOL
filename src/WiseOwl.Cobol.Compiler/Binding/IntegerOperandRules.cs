// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;     // CobolParserCore

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>The per-position exceptions to §2023:5.5 SR1)'s nonzero default, and nothing else (see
/// <c>IntegerOperandPass</c>).</summary>
internal static class IntegerOperandRules
{
    /// <summary>A classifier for the operands of one grammar rule: given the rule's context and the operand,
    /// the operand's slot.</summary>
    internal delegate IntegerSlot Classifier(ParserRuleContext owner, ParserRuleContext operand);

    private static Classifier All(IntegerSlot slot) => (_, _) => slot;
    private static readonly Classifier Nonzero = All(IntegerSlot.Default);

    /// <summary>Every grammar rule that writes <c>integerLiteral</c>, classified. A rule the table does not name takes
    /// §2023:5.5 SR1's nonzero default (<see cref="Classify"/>). Only the zero-permitted and not-governed rows and the
    /// classifier methods carry a decision; a <see cref="Nonzero"/> row records that the rule was read and found
    /// silent.</summary>
    internal static readonly IReadOnlyDictionary<Type, Classifier> Slots = new Dictionary<Type, Classifier>
    {
        // ── IDENTIFICATION / ENVIRONMENT ────────────────────────────────────────────────────────────────────
        [typeof(Core.MemorySizeClauseContext)] = Nonzero,      // OBJECT-COMPUTER MEMORY SIZE integer (1985)
        [typeof(Core.SegmentLimitClauseContext)] = Nonzero,    // SEGMENT-LIMIT IS segment-number (1985)
        [typeof(Core.FileReserveClauseContext)] = Nonzero,     // §2023:12.4.5.14 RESERVE integer-1 AREAS
        [typeof(Core.MultipleFileTapeEntryContext)] = Nonzero, // I-O-CONTROL MULTIPLE FILE … POSITION (1985)
        [typeof(Core.RerunEveryContext)] = Nonzero,            // I-O-CONTROL RERUN EVERY integer RECORDS (1985)
        [typeof(Core.SymbolicCharacterEntryContext)] = All(IntegerSlot.Not(
            "SYMBOLIC CHARACTERS integer-1 is an ORDINAL whose range, one through the size of the character set, is "
            + "§2023:12.3.7.3 SR16's own rule, reported by SpecialNamesBinder.SwitchBindSymbolic")),

        // ── Procedure division headers ──────────────────────────────────────────────────────────────────────
        [typeof(Core.SectionDefinitionContext)] = All(IntegerSlot.Not(
            "the section header's segment-number is the 1985 Segmentation module's priority-number (0 through 99), "
            + "not an integer-n; its range is that module's rule, §1985:XVI.3.2.3 SR1 (SegmentNumberScreen.Check, COBOL6819)")),
        [typeof(Core.DeclarativeSectionContext)] = All(IntegerSlot.Not(
            "the declarative section header's segment-number is the 1985 Segmentation module's priority-number, below 50 by "
            + "§1985:XVI.3.2.3 SR3 (SegmentNumberScreen.Check, COBOL6819)")),

        // ── DATA DIVISION ───────────────────────────────────────────────────────────────────────────────────
        [typeof(Core.BlockContainsClauseContext)] = BlockSize,
        [typeof(Core.RecordClauseContext)] = RecordClause,
        [typeof(Core.LinageClauseContext)] = Nonzero,          // §2023:13.18.34 integer-1
        [typeof(Core.LinageFootingPhraseContext)] = Nonzero,   // §2023:13.18.34 integer-2
        [typeof(Core.LinageLinesAtTopPhraseContext)] = All(IntegerSlot.Zero("ISO §2023:13.18.34.3 SR4")),
        [typeof(Core.LinageLinesAtBottomPhraseContext)] = All(IntegerSlot.Zero("ISO §2023:13.18.34.3 SR4")),
        [typeof(Core.DynamicLengthClauseContext)] = Nonzero,   // §2023:13.18.19 LIMIT IS integer-1
        [typeof(Core.PictureLocalePhraseContext)] = Nonzero,   // §2023:13.18.40 PICTURE … LOCALE … SIZE integer-1
        [typeof(Core.OccursClauseContext)] = OccursBound,      // integer-1 / integer-2: a literal or a constant-name (§2023:13.10.3 SR2)
        [typeof(Core.OccursStepPhraseContext)] = Nonzero,      // §2023:13.18.38 Format 3 STEP integer-3
        [typeof(Core.OccursDynamicPhraseContext)] = OccursDynamic,

        // ── Report writer ───────────────────────────────────────────────────────────────────────────────────
        [typeof(Core.ReportPageClauseContext)] = Nonzero,      // §2023:13.18.39.3 SR6: "shall be greater than zero"
        [typeof(Core.ReportPageWidthContext)] = Nonzero,       // integer-2 COLUMNS: §2023:5.5 SR1 nonzero default (SR6 lists integer-1 and 3-7)
        [typeof(Core.ReportPageSubclauseContext)] = Nonzero,   // ditto
        [typeof(Core.ReportLineOperandContext)] = ReportLine,
        [typeof(Core.ReportNextGroupClauseContext)] = Nonzero, // §2023:13.18.37 NEXT GROUP integer-1 / PLUS integer-2
        [typeof(Core.ReportColumnOperandContext)] = Nonzero,   // §2023:13.18.14 Format 1 COLUMN integer-1 / PLUS

        // ── SCREEN SECTION (Annex A.4.2) ──────────────────────────────────────────────────────────────
        // §2023:13.18.35.4 GR14 and §2023:13.18.14.4 GR18 speak of a line or column number that is zero when the statement
        // runs, the value of identifier-1; no syntax rule of format 2 permits a zero integer-1, so the §2023:5.5 default holds.
        [typeof(Core.ScreenLineClauseContext)] = Nonzero,      // §2023:13.18.35 format 2 integer-1
        [typeof(Core.ScreenColumnClauseContext)] = Nonzero,    // §2023:13.18.14 format 2 integer-1
        [typeof(Core.ScreenForegroundColorClauseContext)] = All(IntegerSlot.Zero("ISO §2023:13.18.23.3 SR2")),   // "in the range of 0 to 7"
        [typeof(Core.ScreenBackgroundColorClauseContext)] = All(IntegerSlot.Zero("ISO §2023:13.18.4.3 SR2")),    // "in the range of 0 to 7"
        [typeof(Core.ScreenPositionLegContext)] = Nonzero,     // §2023:14.9.1.2 and §2023:14.9.11.2 AT LINE integer / COLUMN integer

        [typeof(Core.ScreenCellNumberContext)] = All(IntegerSlot.Zero("the vendors' statement at a screen position")),   // docs/conformance §3.2: a line or a column of 0 is the next one

        // ── STATEMENTS ──────────────────────────────────────────────────────────────────────────────────────
        // §2023:14.9.28 PERFORM integer-1 TIMES: GR9's "equal to zero or is negative" speaks only of identifier-1's
        // run-time VALUE; no syntax rule otherwise-specifies integer-1, so the §2023:5.5 default holds.
        [typeof(Core.PerformTimesContext)] = Nonzero,
        [typeof(Core.WriteBeforeAfterContext)] = All(IntegerSlot.Zero("ISO §2023:14.9.51.3 SR15")),
        [typeof(Core.SendAdvancingPhraseContext)] = All(IntegerSlot.Zero("ISO §2002:A.2.6.2 SR6")),
        [typeof(Core.CdClauseContext)] = All(IntegerSlot.Default),   // DESTINATION TABLE OCCURS integer-1 (ISO/IEC 1989:2002 A.1.2.1)
    };

    /// <summary>§2023:13.18.10: nothing permits a zero, and SR1 orders the pair (<c>FileSectionBinder.BindBlockContainsClause</c>). One operand 0 is
    /// the extension <see cref="ExtensionIds.BlockContainsZero"/>, no size at all.</summary>
    private static IntegerSlot BlockSize(ParserRuleContext owner, ParserRuleContext op) =>
        IsBlockChosenBySystem((Core.BlockContainsClauseContext)owner)
            ? IntegerSlot.Not("BLOCK CONTAINS 0 is the extension that leaves the block to the operating environment, no integer-n")
            : IntegerSlot.Default;

    /// <summary>Is <paramref name="clause"/> <c>BLOCK CONTAINS 0</c>, which leaves the size of a block to the operating environment (IBM Enterprise COBOL,
    /// GnuCOBOL)? The literal alone says it, never a constant-name of the value zero, and never one end of a range.</summary>
    internal static bool IsBlockChosenBySystem(Core.BlockContainsClauseContext clause) =>
        clause.integerOperand() is [{ } only] && only.integerLiteral() is { } literal && literal.GetText().All(static c => c == '0');

    /// <summary>§2023:13.18.43.2's three formats: Format 1 <c>RECORD CONTAINS integer-1</c>; Format 2 <c>RECORD IS
    /// VARYING … [FROM integer-2] [TO integer-3]</c>; Format 3 <c>RECORD CONTAINS integer-4 TO integer-5</c>.
    /// Integer-2 (SR7) and integer-4 (SR8) "shall be greater than or equal to zero".</summary>
    private static IntegerSlot RecordClause(ParserRuleContext owner, ParserRuleContext op)
    {
        var rc = (Core.RecordClauseContext)owner;
        if (PrecededBy(owner, OperandOf(op), Core.TO)) return IntegerSlot.Default;   // integer-3 / integer-5
        // §2002:13.16.41.2 SR6 and SR7 are the first rules to permit zero; §1985:VII.3.8.3 has neither.
        if (rc.VARYING() is not null) return IntegerSlot.ZeroFrom(2002, "ISO §2023:13.18.43.3 SR7"); // integer-2
        return rc.TO() is not null ? IntegerSlot.ZeroFrom(2002, "ISO §2023:13.18.43.3 SR8")         // integer-4
            : IntegerSlot.Default;                                                                  // integer-1
    }

    /// <summary>§2023:13.18.38 OCCURS: in <c>integer-1 TO integer-2</c> integer-1 "shall be greater than or equal to
    /// zero" (SR16); a lone bound is integer-2 and keeps the default.</summary>
    private static IntegerSlot OccursBound(ParserRuleContext owner, ParserRuleContext op) =>
        owner is Core.OccursClauseContext oc && oc.TO() is not null && oc.integerOperand(0) == OperandOf(op)
            ? IntegerSlot.Zero("ISO §2023:13.18.38.3 SR16")
            : IntegerSlot.Default;

    /// <summary>§2023:13.18.38 Format 4 (DYNAMIC): FROM integer-4 "shall be nonnegative" (SR28); TO integer-5 keeps the
    /// default.</summary>
    private static IntegerSlot OccursDynamic(ParserRuleContext owner, ParserRuleContext op) =>
        ((Core.OccursDynamicPhraseContext)owner).FROM() is not null
            ? IntegerSlot.Zero("ISO §2023:13.18.38.3 SR28")
            : IntegerSlot.Default;

    /// <summary>§2023:13.18.35 LINE: integer-1 is an absolute line number (default); integer-2, written after PLUS, is a
    /// relative one and "may be zero" (SR3).</summary>
    private static IntegerSlot ReportLine(ParserRuleContext owner, ParserRuleContext op) =>
        ((Core.ReportLineOperandContext)owner).reportRelativeSign() is not null
            ? IntegerSlot.Zero("ISO §2023:13.18.35.3 SR3")
            : IntegerSlot.Default;

    /// <summary>The grammar rules whose <c>integer-n</c> is not bound into the compiler's model as an
    /// <see cref="int"/>, because its value is meaningful at any magnitude and is carried at full width:
    /// <list type="bullet">
    /// <item>a statement's repeat count (§2023:14.9.28 PERFORM integer-1 TIMES) and line count (§2023:14.9.51 WRITE
    /// ADVANCING integer-1 LINES), carried to run time through the saturating <c>CobolNum.Position</c> (TIMES, a
    /// <see cref="long"/>) and <c>CobolNum.Position32</c> (ADVANCING, an <see cref="int"/>);</item>
    /// <item>the DYNAMIC LENGTH clause's LIMIT integer-1, read as an <see cref="Int128"/> and bounded by
    /// §2023:8.5.1.10.1 ("The maximum size of a dynamic-length elementary item is smallest of") against the implementor maximum.</item>
    /// </list>
    /// Every other rule's operand is bound through <see cref="HostValue(Core.IntegerLiteralContext)"/>. A rule added here must read its
    /// operand wide.</summary>
    internal static readonly IReadOnlySet<Type> FullValueSlots = new HashSet<Type>
    {
        typeof(Core.PerformTimesContext),
        typeof(Core.WriteBeforeAfterContext),
        typeof(Core.DynamicLengthClauseContext),
    };

    /// <summary>True when <paramref name="operand"/> takes the host limit (<see cref="TakesHostLimit"/>) and its value exceeds
    /// <see cref="HostIntegers.HostLimit"/>: the one question <c>IntegerOperandPass</c> asks before any binder reads the value.</summary>
    internal static bool BeyondHostLimit(Core.IntegerLiteralContext operand) =>
        TakesHostLimit(operand)
        && HostIntegers.TryHostValue(operand.Digits(), out _, out bool saturated) && saturated;

    /// <summary>Whether <c>IntegerOperandPass</c> refused the VALUE of the written literal <paramref name="operand"/>: zero where the position
    /// is nonzero, or beyond the host limit. Such an operand has no value for a later rule of its clause to judge.</summary>
    internal static bool ValueRefused(Core.IntegerLiteralContext operand, int dialectLevel) =>
        BeyondHostLimit(operand)
        || operand.Digits().AsSpan().Trim('0').IsEmpty && Classify(operand, dialectLevel).Kind == IntegerSlotKind.NonZero;

    /// <summary>Whether the host limit is asked of <paramref name="operand"/>, the written literal or the integer constant-name that stands
    /// for it (ISO §2023:13.10.3 SR2). It is not in one of the <see cref="FullValueSlots"/>, which are read wide, nor in a slot whose range
    /// is a rule of its own (<see cref="IntegerSlotKind.NotGoverned"/>: a SYMBOLIC CHARACTERS ordinal, a segment-number): that rule
    /// refuses every value past its range, one past the host limit among them.</summary>
    internal static bool TakesHostLimit(ParserRuleContext operand) =>
        OwnerOf(operand) is not { } owner
        || !FullValueSlots.Contains(owner.GetType())
           && !(Slots.TryGetValue(owner.GetType(), out var classify) && classify(owner, operand).Kind == IntegerSlotKind.NotGoverned);

    /// <summary>The <c>integerOperand</c> node an operand sits in: the operand itself when it is one, its parent
    /// when it is the <c>integerLiteral</c> arm of one, and the operand unchanged when the clause writes a bare
    /// <c>integerLiteral</c>.</summary>
    internal static ParserRuleContext OperandOf(ParserRuleContext operand) =>
        operand is Core.IntegerLiteralContext && operand.Parent is Core.IntegerOperandContext wrapper ? wrapper : operand;

    /// <summary>The grammar rule that owns an <c>integer-n</c> operand: the clause whose general format prints it,
    /// which is what <see cref="Slots"/> classifies. An <c>integerOperand</c> is only the shared carrier of "a literal or
    /// a constant-name" (§2023:13.10.3 SR2) and never a clause of its own, so it is looked through.</summary>
    internal static ParserRuleContext? OwnerOf(ParserRuleContext operand) => OperandOf(operand).Parent as ParserRuleContext;

    /// <summary>The one reader of an <c>integer-n</c> the binder keeps in its model. A value
    /// beyond <see cref="HostIntegers.HostLimit"/> has already been reported by <c>IntegerOperandPass</c> (it runs
    /// pre-bind), so this returns <see cref="HostIntegers.HostLimit"/> for it (a value past every range rule the binder then
    /// screens) rather than throwing: an <c>int.Parse</c> here would take the whole compiler down with an
    /// unhandled <see cref="OverflowException"/> on <c>PAGE LIMIT 77777777777</c>, <c>COLUMN 77777777777</c>
    /// and <c>LINAGE 77777777777</c>.</summary>
    internal static int HostValue(Core.IntegerLiteralContext operand) => HostValue(operand.Digits());

    /// <summary>The one reader of a SPECIAL-NAMES ordinal too (ISO §2023:12.3.7.3 SR14 b1/c1, SR16 e/f, SR17 b2/c2):
    /// an unsigned integer literal naming a 1-based position in a character set is read through this, whether
    /// it is written as an <c>integerLiteral</c> (SYMBOLIC CHARACTERS integer-1) or as a numeric literal of an ALPHABET
    /// or CLASS literal phrase (whose digits <c>SpecialNamesBinder.IntegerLiteralDigits</c> extracts). The value saturates at
    /// <see cref="HostIntegers.HostLimit"/>, which no character set reaches (UCS-4, the largest, has 0x110000 − 0x800), so a
    /// saturated ordinal is out of range exactly when the literal is and the clause's range rule (never a "not an
    /// integer" answer) reports it. A second, private saturating reader for the literal phrases would be two decoders
    /// for one rule.</summary>
    /// <param name="integerText">The literal's text: decimal digits, optionally signed.</param>
    internal static int HostValue(string integerText) =>
        HostIntegers.TryHostValue(integerText, out int v) ? v : HostIntegers.HostLimit;

    /// <summary>The one sentence of COBOL2427: the pre-bind screen of a written
    /// <c>integer-n</c> and every binder site that meets the same over-limit integer by another road (an integer
    /// constant-name substituted for integer-n, a reference-modification literal of a data-division clause
    /// operand) report it in the same words, quoting the integer as the source wrote it.</summary>
    /// <param name="where">The construct, as the site names it.</param>
    /// <param name="subject">What the integer is, e.g. <c>the integer operand 77777777777</c>.</param>
    /// <param name="edition">The edition in force: §1985:I.1.7 states the same allowance for COBOL-85.</param>
    internal static DiagnosticMessage BeyondLimit(string where, string subject, EditionInfo edition) =>
        DiagnosticArms.IntegerOperandBeyondLimit.ExceedsImplementationLimitIntegerNSizes.With(where, subject, $"{HostIntegers.HostLimit:N0}");

    /// <summary>The slot of <paramref name="operand"/>, from the grammar rule that spells it. A rule the table
    /// does not name takes §2023:5.5 SR1's default: the drift test keeps that from being silent.</summary>
    internal static IntegerSlot Classify(ParserRuleContext operand, int dialectLevel) =>
        OwnerOf(operand) is { } owner && Slots.TryGetValue(owner.GetType(), out var classify)
            ? classify(owner, operand).At(dialectLevel)
            : IntegerSlot.Default;

    /// <summary>The refusal of a zero <c>integer-n</c>, citing the rule of the targeted edition: §2023:5.5 SR1) from 2002 (its
    /// rule is the one 2023 prints), §1985:III.2 below.</summary>
    internal static string ZeroMessage(string where, string subject, int dialectLevel) =>
        $"{where}: {subject} shall be nonzero — {IntegerRule(dialectLevel)}, and no rule of this format permits zero here";

    /// <summary>The refusal of a signed <c>integer-n</c>, citing the same rule of the targeted edition as
    /// <see cref="ZeroMessage"/>: no rule of any format permits the sign.</summary>
    internal static string SignMessage(string where, string subject, int dialectLevel) =>
        $"{where}: {subject} shall be unsigned — {IntegerRule(dialectLevel)}, and no rule of this format permits a sign";

    /// <summary>The rule an <c>integer-n</c> obeys, as each edition prints it: unsigned, and nonzero unless the format's own rules
    /// say otherwise. 1985 words it as a definition (§1985:III.2 p142), 2002 numbers it 5.4 and spells "non-zero".</summary>
    private static string IntegerRule(int dialectLevel) =>
        EditionInfo.Of(dialectLevel).CiteRule(
            "§1985:III.2 p142: an integer \"must be neither signed nor zero unless explicitly allowed by the rules for that format\"",
            "§2023:5.5 SR1: an integer-n \"shall be unsigned and nonzero unless otherwise specified in the associated rules\"",
            y2002: "§2002:5.4 SR1: an integer-n \"shall be unsigned and non-zero unless otherwise specified in the associated rules\"",
            y2014: "§2014:5.5 SR1: an integer-n \"shall be unsigned and nonzero unless otherwise specified in the associated rules\"");

    /// <summary>The construct named in the diagnostic: the source text of the clause or phrase that spells the
    /// operand (an OCCURS bound names its whole OCCURS clause).</summary>
    internal static string ConstructName(ParserRuleContext operand)
    {
        var owner = OwnerOf(operand);
        // A report LINE or COLUMN operand is one operand of a larger clause: name the clause.
        if (owner is Core.ReportLineOperandContext or Core.ReportColumnOperandContext)
            owner = owner.Parent as ParserRuleContext;
        if (owner is null) return "integer operand";
        string text = WrittenSource.Of(owner);
        return text.Length <= 60 ? text : text[..57] + "...";
    }

    private static bool PrecededBy(ParserRuleContext owner, IParseTree operand, int tokenType)
    {
        for (int i = 1; i < owner.ChildCount; i++)
            if (owner.GetChild(i) == operand)
                return owner.GetChild(i - 1) is ITerminalNode t && t.Symbol.Type == tokenType;
        return false;
    }
}
