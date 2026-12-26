// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;

using WiseOwl.Cobol.Editions;
namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

/// <summary>The operand CLASSES a statement's identifier-position syntax rule can enumerate. Each member is one
/// phrase the standard writes, read through the ONE §2023:8.5.2.1 Table-2 classifier
/// (<see cref="IntrinsicArgumentRules.ClassOfItem"/>) and the ONE §2023:5.5 integer primitive
/// (<see cref="PicInfo.IsIntegerDescription"/>) — never a private category switch at the call site.</summary>
[Flags]
internal enum OperandClasses
{
    None = 0,

    /// <summary>"an integer data item" · "a data item that is an integer" · "a numeric elementary data item that
    /// is an integer": a fixed-point numeric ELEMENTARY item of scale zero (§2023:5.5 2)b)2 through
    /// <see cref="PicInfo.IsIntegerDescription"/>; a floating-point item and an index data item are excluded
    /// there, a group has no PICTURE and is excluded by its class).</summary>
    IntegerItem = 1 << 0,

    /// <summary>"a data item whose usage is index" · "a data item of class index" — §2023:8.5.2.1 Table 2's class
    /// INDEX, which is the index DATA item (never an index-name: that is not a data item at all, §2023:13.18.38.3
    /// SR7).</summary>
    IndexDataItem = 1 << 1,

    /// <summary>"a numeric elementary item" — class NUMERIC (fixed- or floating-point), elementary.</summary>
    NumericElementaryItem = 1 << 2,

    /// <summary>"an elementary numeric integer data item" whose picture character-string does not use "the symbol 'P'"
    /// (§2023:14.9.43.3 SR7, §2023:14.9.48.3 SR5 and SR6): an <see cref="IntegerItem"/> of scale exactly zero
    /// (<see cref="PicInfo.IsUnscaledInteger"/>), so a trailing-P integer, which <see cref="IntegerItem"/> admits, is not one.</summary>
    UnscaledIntegerItem = 1 << 3,

    /// <summary>§2023:8.5.2.1 Table 2's class MESSAGE-TAG.</summary>
    MessageTagItem = 1 << 4,

    /// <summary>§2023:8.5.2.1 Table 2's class OBJECT (an object reference).</summary>
    ObjectItem = 1 << 5,

    /// <summary>§2023:8.5.2.1 Table 2's class POINTER (a data-, program- or function-pointer).</summary>
    PointerItem = 1 << 6,

    /// <summary>Every §2023:8.5.2.1 Table 2 class no other member names: alphabetic, alphanumeric, boolean and national, an
    /// edited item and a group among them. A rule that closes a position by EXCLUDING classes (§2023:14.9.50.3 SR2) admits
    /// this member beside <see cref="NumericElementaryItem"/>.</summary>
    OtherClassItem = 1 << 7,
}

/// <summary>ONE statement operand position whose syntax rule closes the operand to a set of classes: the
/// statement and operand as the general format names them, the rule that closes it, the rule's own words for
/// what it admits, the admitted set, and the diagnostic the position reports under.</summary>
/// <remarks><para>⚠ <see cref="Statement"/> is spelled WITHOUT an ellipsis: the diagnostic renderer transliterates U+2026
/// to ASCII, and a message opening "SET … TO" would print a statement nobody wrote
/// (<c>SetDiagnosticNamesReceiversDriftTests</c>); the operand the program wrote is named in the message itself.</para>
/// <para>⛔ <see cref="Rule1985"/> is the rule's 1985 citation where ANSI X3.23-1985 states it: a program compiled at
/// <c>--std 85</c> reads it instead of <see cref="Rule"/>; null where the 1985 text has no such rule, and the
/// 2023 citation then stands. <see cref="Rule2002"/> and <see cref="Rule2014"/> are the same rule in those editions'
/// numbering, which every row writes (kb/Work PB6488); <see cref="Requirement2002"/> is the rule's words for what it
/// admits in 2002 and 2014 where they differ from 2023's.</para></remarks>
internal sealed record OperandPosition(
    string Statement, string Operand, string Rule, string Requirement, OperandClasses Admits,
    DiagnosticDescriptor Diagnostic, string Rule2002, string Rule2014, string? Rule1985 = null,
    string? Requirement2002 = null, string? Requirement1985 = null)
{
    /// <summary>The rule's citation in the edition in force.</summary>
    public string RuleIn(EditionInfo edition) => edition.CiteRule(Rule1985 ?? Rule, Rule, y2002: Rule2002, y2014: Rule2014);

    /// <summary>What the rule admits, in the edition in force's words.</summary>
    public string RequirementIn(EditionInfo edition) =>
        edition.Cite(Requirement1985 ?? Requirement, Requirement, y2002: Requirement2002, y2014: Requirement2002);
}

/// <summary>⛔ THE REGISTER OF CLASS-CLOSED IDENTIFIER POSITIONS. Every statement
/// operand whose syntax rule reads "identifier-n shall reference a data item of class …" is a row HERE and is
/// screened by <see cref="OperandClassScreen"/>, never by a hand-written test at its binder.
/// <para>Why a register and not one <c>if</c> per position: the failure is always the SAME absence — a
/// binder that binds the position with a bare <c>FieldOperand</c> / <c>Refs.Resolve</c> and asks nothing. A position that is a row has its rule written once, its diagnostic chosen once and
/// its drift test (<c>OperandClassScreenDriftTests</c>) run against every class shape automatically; a new
/// class-closed position is one row and one call.</para>
/// <para>What is NOT a row: a position whose rule is not a class closure over an IDENTIFIER — the
/// arithmetic-expression positions (§2023:8.8.1.1, <c>OperandContextRules</c>), the arithmetic resultants
/// (<c>ArithmeticReceiverBinder.ScreenResultant</c>, whose numeric-edited axis §2023:8.8.1.1 does not have), the PERFORM … TIMES
/// count and the STOP/GOBACK status operand (each admits a LITERAL or a function as well, so it is screened on
/// the bound shape by its own binder). DESIGN-binder-bound-tree.md §3.6 lists every position of both kinds.</para></summary>
internal static class OperandPositions
{
    /// <summary>ISO §2023:14.9.17.3 SR1 — GO TO … DEPENDING ON identifier-1.</summary>
    public static readonly OperandPosition GoToDependingSelector = new(
        "GO TO DEPENDING ON", "identifier-1", "§2023:14.9.17.3 SR1",
        "a numeric elementary data item that is an integer",
        OperandClasses.IntegerItem, DiagnosticCatalog.GoToDependingSelectorClass, Rule2002: "§2002:14.8.16.2 SR1", Rule2014: "§2014:14.9.16.2 SR1",
        Rule1985: "§1985:VI.6.15.3 SR1");

    /// <summary>ISO §2023:14.9.37.3 SR5 first sentence — SEARCH … VARYING identifier-2. The rule's second
    /// sentence is a subscript prohibition, not a class, and is asked by <c>SearchBinder</c> under the same
    /// diagnostic.</summary>
    public static readonly OperandPosition SearchVaryingIdentifier = new(
        "SEARCH VARYING", "identifier-2", "§2023:14.9.37.3 SR5",
        "a data item whose usage is index or a data item that is an integer",
        OperandClasses.IntegerItem | OperandClasses.IndexDataItem, DiagnosticCatalog.SearchVaryingOperand,
        Rule2002: "§2002:14.8.34.2 SR3", Rule2014: "§2014:14.9.34.2 SR3",
        Rule1985: "§1985:VI.6.22.3 SR2");

    /// <summary>ISO §2023:14.9.39.3 SR1 — the SET Format-1 receiving identifier-1. An index-name-1
    /// receiver is the brace's OTHER alternative and is not screened here.</summary>
    public static readonly OperandPosition SetIndexAssignmentReceiver = new(
        "SET TO (Format 1, index-assignment)", "identifier-1", "§2023:14.9.39.3 SR1",
        "a data item of class index or an integer data item",
        OperandClasses.IntegerItem | OperandClasses.IndexDataItem, DiagnosticCatalog.SetIndexAssignmentOperand,
        Rule2002: "§2002:14.8.35.2 SR1", Rule2014: "§2014:14.9.35.2 SR1",
        Rule1985: "§1985:VI.6.23.3 SR2", Requirement1985: "an index data item or an integer data item");

    /// <summary>ISO §2023:14.9.28.3 SR2 first sentence over the varied identifier of the VARYING / AFTER phrase — "Each
    /// identifier shall reference a numeric elementary item described in the data division" (a <c>PIC X</c> induction
    /// variable would compile and throw at run time).</summary>
    public static readonly OperandPosition PerformVaryingIdentifier = new(
        "PERFORM VARYING / AFTER", "the varied identifier", "§2023:14.9.28.3 SR2",
        "a numeric elementary item described in the data division",
        OperandClasses.NumericElementaryItem, DiagnosticCatalog.PerformVaryingOperandRule, Rule2002: "§2002:14.8.27.2 SR2", Rule2014: "§2014:14.9.27.2 SR2",
        Rule1985: "§1985:VI.6.21.3 SR4");

    /// <summary>ISO §2023:14.9.28.3 SR5a — the varied identifier when an index-name is in the FROM phrase.</summary>
    public static readonly OperandPosition PerformVaryingIdentifierFromIndex = new(
        "PERFORM VARYING / AFTER with an index-name FROM", "the varied identifier", "§2023:14.9.28.3 SR5a",
        "an integer data item",
        OperandClasses.IntegerItem, DiagnosticCatalog.PerformVaryingOperandRule, Rule2002: "§2002:14.8.27.2 SR6a", Rule2014: "§2014:14.9.27.2 SR6a",
        Rule1985: "§1985:VI.6.21.3 SR8a");

    /// <summary>ISO §2023:14.9.51.3 SR14 — WRITE … ADVANCING identifier-2. The brace's OTHER
    /// alternative, integer-1 (SR15 — "positive or zero"), is a literal and is screened beside this row by
    /// <c>SequentialIoBinder.BindAdvancing</c> under the same diagnostic.</summary>
    public static readonly OperandPosition WriteAdvancingIdentifier = new(
        "WRITE ADVANCING", "identifier-2", "§2023:14.9.51.3 SR14",
        "an integer data item",
        OperandClasses.IntegerItem, DiagnosticCatalog.WriteAdvancingOperand, Rule2002: "§2002:14.8.47.2 SR14", Rule2014: "§2014:14.9.47.2 SR14",
        Rule1985: "§1985:VII.4.7.3 SR4");

    /// <summary>ISO §2023:14.9.43.3 SR7 — STRING … WITH POINTER identifier-4. The rule's size half ("of sufficient size to contain a value equal
    /// to 1 plus the size of the data item referenced by identifier-3") is not a class and is asked beside this row by
    /// <c>StringUnstringBinder.PointerTooSmall</c> under the same diagnostic.</summary>
    public static readonly OperandPosition StringPointer = new(
        "STRING WITH POINTER", "identifier-4", "§2023:14.9.43.3 SR7",
        "an elementary numeric integer data item without the symbol P",
        OperandClasses.UnscaledIntegerItem, DiagnosticCatalog.StringUnstringOperandRule, Rule2002: "§2002:14.8.39.2 SR6", Rule2014: "§2014:14.9.39.2 SR7",
        Rule1985: "§1985:VI.6.25.3 SR5");

    /// <summary>ISO §2023:14.9.48.3 SR6 — UNSTRING … WITH POINTER identifier-7. Its size half is asked beside
    /// this row, as STRING's is.</summary>
    public static readonly OperandPosition UnstringPointer = new(
        "UNSTRING WITH POINTER", "identifier-7", "§2023:14.9.48.3 SR6",
        "an elementary numeric integer data item without the symbol P",
        OperandClasses.UnscaledIntegerItem, DiagnosticCatalog.StringUnstringOperandRule, Rule2002: "§2002:14.8.44.2 SR6", Rule2014: "§2014:14.9.44.2 SR6",
        Rule1985: "§1985:VI.6.27.3 SR5");

    /// <summary>ISO §2023:14.9.48.3 SR5 over identifier-6 — UNSTRING … COUNT IN.</summary>
    public static readonly OperandPosition UnstringCountIn = new(
        "UNSTRING COUNT IN", "identifier-6", "§2023:14.9.48.3 SR5",
        "an integer data item without the symbol P",
        OperandClasses.UnscaledIntegerItem, DiagnosticCatalog.StringUnstringOperandRule, Rule2002: "§2002:14.8.44.2 SR5", Rule2014: "§2014:14.9.44.2 SR5",
        Rule1985: "§1985:VI.6.27.3 SR4");

    /// <summary>ISO §2023:14.9.48.3 SR5 over identifier-8 — UNSTRING … TALLYING IN.</summary>
    public static readonly OperandPosition UnstringTallying = new(
        "UNSTRING TALLYING IN", "identifier-8", "§2023:14.9.48.3 SR5",
        "an integer data item without the symbol P",
        OperandClasses.UnscaledIntegerItem, DiagnosticCatalog.StringUnstringOperandRule, Rule2002: "§2002:14.8.44.2 SR5", Rule2014: "§2014:14.9.44.2 SR5",
        Rule1985: "§1985:VI.6.27.3 SR4");

    /// <summary>ISO §2023:14.9.50.3 SR2 — VALIDATE identifier-1, a closure written as the classes it EXCLUDES
    /// ("shall not reference a data item of class index, message-tag, object, or pointer"), so the row admits every other
    /// class. VALIDATE is a COBOL-2002 statement, and 1985 has no rule to cite.</summary>
    public static readonly OperandPosition ValidateIdentifier = new(
        "VALIDATE", "identifier-1", "§2023:14.9.50.3 SR2",
        "a data item of a class other than index, message-tag, object, or pointer",
        OperandClasses.NumericElementaryItem | OperandClasses.OtherClassItem, DiagnosticCatalog.ValidateOperandClass,
        Rule2002: "§2002:14.8.46.2 SR2", Rule2014: "§2014:14.9.46.2 SR2",
        Requirement2002: "a data item of a class other than index, object, or pointer");

    /// <summary>Every row (the drift test holds this against the declared fields, so a row cannot be declared
    /// and forgotten here).</summary>
    public static IReadOnlyList<OperandPosition> All { get; } =
    [
        GoToDependingSelector, SearchVaryingIdentifier, SetIndexAssignmentReceiver,
        PerformVaryingIdentifier, PerformVaryingIdentifierFromIndex, WriteAdvancingIdentifier,
        StringPointer, UnstringPointer, UnstringCountIn, UnstringTallying, ValidateIdentifier,
    ];
}

/// <summary>⛔ THE ONE OPERAND-CLASS SCREEN for the positions <see cref="OperandPositions"/> registers.
/// <see cref="ClassesOf"/> answers "which of the enumerable classes is this operand in" from the §2023:8.5.2.1 Table-2
/// classifier; <see cref="Screen(EditionContext,OperandPosition,BoundOperand,string)"/> asks it for a position and
/// reports the position's own rule, in both dialect lanes — an identifier slot has no coercion to offer, and every
/// shape it refuses either threw at run time or stored a value the standard defines for no such operand.</summary>
internal static class OperandClassScreen
{
    /// <summary>The enumerable classes <paramref name="p"/> belongs to. <see cref="OperandClasses"/> with every flag
    /// set when the class is not statically decidable (a recovery profile for an entry whose PICTURE was already
    /// refused) — the screen FAILS OPEN there, as every screen over the Table-2 classifier does,
    /// rather than re-diagnosing an item the compile has already reported.</summary>
    public static OperandClasses ClassesOf(Place p)
    {
        // §2023:8.4.3.3.4 GR6c: reference modification makes a numeric item "class and category national if the usage
        // is national; otherwise … class and category alphanumeric" — never integer, numeric or index. A
        // reference-modified place is the one kind that denotes no declared item (Place.DenotedItem).
        if (p.DenotedItem is null) return OperandClasses.None;
        return IntrinsicArgumentRules.ClassOfItem(p.Item) switch
        {
            null => Undecidable,
            CobolClass.Index => OperandClasses.IndexDataItem,
            CobolClass.MessageTag => OperandClasses.MessageTagItem,
            CobolClass.Object => OperandClasses.ObjectItem,
            CobolClass.Pointer => OperandClasses.PointerItem,
            CobolClass.Numeric => OperandClasses.NumericElementaryItem
                | (p.Pic is { IsIntegerDescription: true } ? OperandClasses.IntegerItem : OperandClasses.None)
                | (p.Pic is { IsUnscaledInteger: true } ? OperandClasses.UnscaledIntegerItem : OperandClasses.None),
            _ => OperandClasses.OtherClassItem,
        };
    }

    /// <summary>Every member: the answer for an operand whose class is not statically decidable, which every row admits.
    /// A rule that pairs the operand's class with something else (SET's §2023:14.9.39.3 SR3 and SR4) asks
    /// <see cref="IsDecidable"/> first, since "every class" would otherwise read as "class index".</summary>
    private const OperandClasses Undecidable = OperandClasses.IntegerItem | OperandClasses.IndexDataItem
        | OperandClasses.NumericElementaryItem | OperandClasses.UnscaledIntegerItem | OperandClasses.MessageTagItem
        | OperandClasses.ObjectItem | OperandClasses.PointerItem | OperandClasses.OtherClassItem;

    /// <summary>True when <paramref name="p"/> is in one of <paramref name="classes"/>: the question a rule that is not a row
    /// asks of the same classifier (the elements of a VALIDATE operand, §2023:14.9.50.4 GR2; a SEND operand that is "an
    /// integer data item").</summary>
    public static bool IsIn(Place p, OperandClasses classes) => (ClassesOf(p) & classes) != 0;

    /// <summary>False when the class of <paramref name="p"/> is not statically decidable (a recovery profile, whose
    /// description was refused at its entry): no rule about its class is asked of it.</summary>
    public static bool IsDecidable(Place p) => ClassesOf(p) != Undecidable;

    /// <summary>True when <paramref name="p"/> is in a class <paramref name="pos"/> admits.</summary>
    public static bool Admits(OperandPosition pos, Place p) => IsIn(p, pos.Admits);

    /// <summary>Screen a data-item operand at <paramref name="pos"/>; false (after reporting) when refused.</summary>
    public static bool Screen(EditionContext edition, OperandPosition pos, Place p, string text)
    {
        using var _ = edition.On(p);
        if (Admits(pos, p)) return true;
        Report(edition, pos, text, Describe(p, edition.Edition));
        return false;
    }

    /// <summary>Screen a BOUND operand at <paramref name="pos"/>. Every row is an IDENTIFIER position that closes
    /// the operand to data items, so a literal a constant-name substitutes (§2023:13.10.4 GR1) or a figurative constant
    /// is refused by the same rule; a <see cref="BoundOperandError"/> was reported where it was made and is not
    /// reported again.
    /// <para>A FUNCTION-IDENTIFIER is an identifier (§2023:8.4.3.1.2 Format 1), and §2023:8.4.3.2.4 GR1 says it "references a
    /// temporary data item" — an elementary item of the function's category — so it is classed by its RESULT
    /// (<see cref="FunctionResultClasses"/>), never refused as "not a data item" (an integer
    /// function is accepted at GO TO … DEPENDING). A user-defined function's or an inline method invocation's
    /// temporary arrives as a <see cref="BoundFieldOperand"/> over its returning item and takes the data-item
    /// arm. A RECEIVING row never sees one: §2023:8.4.3.2.3 SR1 keeps a function-identifier out of a receiving
    /// operand, and those slots do not parse one.</para></summary>
    public static bool Screen(EditionContext edition, OperandPosition pos, BoundOperand op, string text)
    {
        using var _ = edition.On(op);
        switch (op)
        {
            case BoundOperandError or BoundComputedOperand { Expr: BoundExprError }: return false;   // refused where it was bound
            case BoundFieldOperand { Place: var p }: return Screen(edition, pos, p, text);
            case BoundComputedOperand { Expr: BoundIndexRef }:   // an index-name is no data item (§2023:13.18.38.3 SR7), so no identifier
                Report(edition, pos, text, "an index-name, which is not a data item");
                return false;
            case BoundComputedOperand or BoundNumericLiteral { FunctionValue: true }:
                if ((FunctionResultClasses(op) & pos.Admits) != 0) return true;
                Report(edition, pos, text, DescribeFunctionResult(op, edition.Edition));
                return false;
            default:
                Report(edition, pos, text, "not a data item");
                return false;
        }
    }

    /// <summary>The enumerable classes of the temporary item an intrinsic function-identifier (or a counter
    /// register, "a temporary unsigned integer data item", §2023:8.4.3.15.4 GR1) references: the ONE integer classifier
    /// (§2023:15.2 type 5, <see cref="IntrinsicResultType.IsIntegerOperand(BoundOperand)"/>) and the ONE operand
    /// category reader. A temporary item is never of class index.</summary>
    private static OperandClasses FunctionResultClasses(BoundOperand op) =>
        IntrinsicResultType.IsIntegerOperand(op) ? OperandClasses.IntegerItem | OperandClasses.NumericElementaryItem
        : IntrinsicResultType.OperandCategory(op) is PicCategory.Numeric ? OperandClasses.NumericElementaryItem
        : OperandClasses.None;

    private static string DescribeFunctionResult(BoundOperand op, EditionInfo edition) =>
        IntrinsicResultType.OperandCategory(op) is PicCategory.Numeric
            ? "a numeric function-identifier, and " + edition.Cite(
                "\"A function-identifier which references an integer or numeric function may be used only in an arithmetic "
                + "expression\" (§1985:IV.4.3.8.3.3 SR4)",
                "\"A numeric function shall not be specified where an integer operand is required\" (ISO §2023:8.4.3.2.3 SR11)",
                y2002: "\"A numeric function shall not be specified where an integer operand is required\" (ISO §2002:8.4.2.2.2 SR9)",
                y2014: "\"A numeric function shall not be specified where an integer operand is required\" (ISO §2014:8.4.2.2.2 SR11)")
            : $"a function-identifier of category {(IntrinsicResultType.OperandCategory(op) is { } category ? ItemCategory.CategoryName(category) : "unknown")}";

    private static void Report(EditionContext edition, OperandPosition pos, string text, string what) =>
        edition.Error(pos.Diagnostic,
            $"{pos.Statement} {pos.Operand} '{text}' shall reference {pos.RequirementIn(edition.Edition)} ({pos.RuleIn(edition.Edition)}); "
            + $"'{text}' is {what}");

    /// <summary>What <paramref name="p"/> is, in the words of the edition in force: a reference-modified operand cites its own
    /// edition's rule (COBOL-85 has no national category, and "the categories numeric, numeric edited, and alphanumeric edited
    /// are considered class and category alphanumeric", §1985:IV.4.3.8.4.4 GR5).</summary>
    private static string Describe(Place p, EditionInfo edition)
    {
        if (p.DenotedItem is null)
            return $"reference-modified, which makes it {edition.Choose("alphanumeric", "alphanumeric or national")} "
                + $"({edition.CiteRule("§1985:IV.4.3.8.4.4 GR5", "§2023:8.4.3.3.4 GR6", y2002: "§2002:8.4.2.3.3 GR6", y2014: "§2014:8.4.2.3.3 GR6")})";
        if (p.Item.IsGroup) return "a group item";
        return IntrinsicArgumentRules.ClassOfItem(p.Item) switch
        {
            CobolClass.Index => "an index data item",
            CobolClass.Numeric when p.Pic is { IsFloat: true } => "a floating-point numeric item",
            CobolClass.Numeric when p.Pic is { IsIntegerDescription: false } => "a numeric item that is not an integer",
            CobolClass.Numeric when p.Pic is { IsUnscaledInteger: false } => "an integer data item whose picture contains the symbol P",
            CobolClass.Numeric => "an integer data item",
            { } c => $"of class {IntrinsicArgumentRules.Name(c)}",   // the ONE Table-2 class spelling
            null => "of an undecidable class",
        };
    }
}
