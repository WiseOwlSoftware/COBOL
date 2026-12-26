// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The ISO §2023:8.5.2.1 Table 2 class of a data item and of an elementary item's description, and what a class decides of a figurative
/// constant: the half of the class rule that needs no bound operand. <c>OperandClass</c> asks it of an operand.</summary>
internal static class ItemClass
{
    /// <summary>The ISO §2023:8.5.2.1 Table-2 class of a DATA ITEM — the half of <see cref="OperandClass.ClassOfPlace"/> that does
    /// not need a <see cref="Place"/>, so a caller holding only the resolved item asks the SAME table.
    /// <para>⛔ IT IS A SPLIT, NOT A SECOND CLASSIFIER. <c>ReferenceResolver</c> resolves a
    /// subscript / reference-modification operand to a <see cref="DataItem"/> and renders its position read
    /// WITHOUT ever building a <c>Place</c> or entering the expression binder, so the §2023:8.8.1.1 screen could not
    /// reach it: <c>T(XE)</c> with <c>XE PIC X(4)</c> compiled clean and digit-decoded under STRICT. Giving that
    /// path its own category switch would have been the FIFTH place answering "is this operand class numeric";
    /// this entry is what lets it ask the first.</para></summary>
    internal static Table2Class? ClassOfItem(DataItem item)
    {
        // §2023:8.5.2.1 — an alphanumeric group item has class alphanumeric, a bit group boolean, a national group
        // national. A group has no PICTURE of its own, so it cannot fall through to the category table.
        // ⚠ A STRONGLY-TYPED group answers Alphanumeric TOO, and that is the §2023:15.3 reading, not a missing arm (refuted
        // reading): §2023:8.5.2.1 gives it the class and category of its TYPE-NAME, but §2023:15.3 AR2 says "Strongly-typed
        // group items are treated as though they were of class and category alphanumeric, unless they are prohibited as
        // arguments of a function" — this classifier answers ARGUMENT positions, where that sentence governs, and the
        // functions that do prohibit one (MAX, MIN, ORD-MAX, ORD-MIN) carry ArgPredicateKind.NotStrongGroup. Every
        // other consumer that must tell a strong group apart (STRING / UNSTRING, the MOVE table, a relation) asks
        // StrongTypeModel itself, so a new Table2Class member would change none of them and would reject
        // UPPER-CASE(G), which §2023:15.3 admits.
        if (item.IsGroup)
        {
            return item.AsIfPic?.Category switch   // D20 — a bit / national group's as-if picture
            {
                PicCategory.National => Table2Class.National,
                PicCategory.Boolean => Table2Class.Boolean,
                _ => Table2Class.Alphanumeric,
            };
        }
        return item.Pic is { } pic ? ClassOfPic(pic) : null;
    }

    /// <summary>The ISO §2023:8.5.2.1 Table-2 class of an ELEMENTARY item's description — the half of
    /// <see cref="ClassOfItem"/> a caller holding only the <see cref="PicInfo"/> (a VALUE clause's initializer) asks,
    /// so it reads the SAME table rather than the raw category.</summary>
    internal static Table2Class? ClassOfPic(PicInfo pic)
    {
        // The USAGE-keyed arm rides BEFORE the category table (kb/Work R27): an index DATA item's PicInfo
        // carries category NUMERIC for the storage model (PicInfo.IndexItem), but §2023:8.5.2.1 Table 2 puts it in
        // class INDEX — a distinct class no §15 argument rule admits. Keying the usage first is what stops the
        // storage category from answering the CLASS question.
        if (pic is { Usage: Usage.Index }) return Table2Class.Index;
        // Class ALPHABETIC before the category table: the storage model folds PIC A
        // into PicCategory.Alphanumeric, so the category cannot answer — IsAlphabetic can, exactly as the
        // Usage.Index arm above un-folds the index item's storage category.
        if (pic.IsAlphabetic) return Table2Class.Alphabetic;
        // Table 2 splits the numeric-edited row on USAGE — class alphanumeric "if usage is display", national "if
        // usage is national" — so the category table below cannot answer it alone.
        if (pic is { AnalyzedCategory: PicCategory.NumericEdited, Usage: Usage.National })
            return Table2Class.NumericEditedNational;
        // ⛔ THE ANALYZED category, never the storage one: a recovery profile — the placeholder
        // for an entry whose PICTURE was already rejected — has NO class, so it reads "not statically decidable"
        // and every screen over this table fails OPEN instead of re-diagnosing the item as alphanumeric.
        return pic.AnalyzedCategory is { } category ? ClassOfCategory(category) : null;
    }

    /// <summary>⛔ THE CHARACTER CONTEXT OF A CLASS, written once: the category whose characters,
    /// coded character set and program collating sequence a figurative constant reads against an operand of
    /// class <paramref name="cls"/>. §2023:8.3.3.6.4 GR1 makes a figurative "a national character value" in "a context
    /// requiring national characters" and an alphanumeric one otherwise; §2023:14.9.25.4 Table 17 spells that out for
    /// the MOVE statement by the receiving operand — national for categories national, national-edited and
    /// numeric-edited "if usage is national", which is exactly Table 2's class national (§2023:8.5.2.1) — and gives
    /// SPACE and ZERO a boolean category against a boolean receiver (GR4's boolean zero, determination D-B2's
    /// boolean space). So the answer is the CLASS projected through <see cref="TableTwoClass"/>: National,
    /// Boolean, or Alphanumeric for every other class and for an operand with no decidable class. It is never
    /// the raw PICTURE category, which is how a <c>PIC ZZ9 USAGE NATIONAL</c> receiver took the ALPHANUMERIC
    /// program collating sequence's HIGH-VALUE and LOW-VALUE.</summary>
    public static PicCategory CharacterContext(Table2Class? cls) => cls is { } c
        ? TableTwoClass(c) switch
        {
            Table2Class.National => PicCategory.National,
            Table2Class.Boolean => PicCategory.Boolean,
            _ => PicCategory.Alphanumeric,
        }
        : PicCategory.Alphanumeric;

    /// <summary>The character a figurative of a kind NO collating sequence changes fills a receiver of character context <paramref name="context"/> with
    /// (§2023:14.9.25.4 Table 17; §2023:8.3.3.6.4 GR4 ZERO, GR5 SPACE, GR8 QUOTE): ZERO is '0', QUOTE is '"', SPACE is ' ' and, against a BOOLEAN receiver, '0'
    /// (DETERMINATION D-B2, <see cref="FigurativeConstants.FillChar"/>'s remarks); null for HIGH-VALUE and LOW-VALUE, which a sequence decides, and
    /// the NULL kinds the caller has already mapped. <see cref="FigurativeConstants.FillChar"/> reads this, so the rule is written once.</summary>
    public static char? ConstantFill(char kind, PicCategory? context) => kind switch
    {
        'Z' => '0',
        'S' when context is PicCategory.Boolean => '0',
        'S' => ' ',
        'Q' => '"',
        'H' or 'L' => null,
        _ => ' ',
    };

    /// <summary>ISO §2023:8.5.2.1 Table 2, read as written.</summary>
    internal static Table2Class? ClassOfCategory(PicCategory category) => category switch
    {
        PicCategory.Alphanumeric => Table2Class.Alphanumeric,
        // ⛔ NumericEdited sits under ALPHANUMERIC in Table 2 when its usage is display — which is why it is not
        // a legal argument to a rule demanding CLASS NUMERIC (ABS). It is reported as its own REFINED member so
        // that a CATEGORY-worded rule can still see the category Table 2 folds away (§2023:15.68.3 AR1, "shall be of
        // category alphanumeric or national"); every CLASS-worded rule reads it through TableTwoClass.
        // ⚠ A numeric-edited item does NOT de-edit into a rule demanding §2023:15.3's INTEGER TYPE: the owner decision
        // refutes that reading, and the member's own doc comment says so.
        PicCategory.NumericEdited => Table2Class.NumericEditedDeEditing,
        PicCategory.National => Table2Class.National,
        PicCategory.Numeric => Table2Class.Numeric,
        PicCategory.Boolean => Table2Class.Boolean,
        PicCategory.ObjectReference => Table2Class.Object,
        // ISO §2023:8.5.2.1 Table 2 collapses all THREE pointer categories — data-pointer, function-pointer and
        // program-pointer — into class Pointer, and all three are now declarable, so all three are named
        // here. USAGE FUNCTION-POINTER is a real declaration, not a staged-loud refusal, and the
        // justification "documented non-support, COBOL1564, Annex A.3" is false in every
        // clause — A.3 does not contain function-pointer, A.4's entire SET inventory is three items and
        // contains neither format 8 nor format 15, and docs/CONFORMANCE.md §4 carries no such item.
        PicCategory.Pointer or PicCategory.ProgramPointer or PicCategory.FunctionPointer => Table2Class.Pointer,
        PicCategory.MessageTag => Table2Class.MessageTag,    // Table 2's class message-tag (§2023:13.18.60.4 GR9)
        _ => null,                                         // Group is handled by the caller
    };

    /// <summary>
    /// ISO §2023:8.5.2.1 Table 2's CLASS column, read over THIS LATTICE'S REFINED MEMBERS — the ONE answer to
    /// "what class is this operand, for a rule that says CLASS".
    /// </summary>
    /// <remarks>
    /// <para>
    /// ⛔ <see cref="Table2Class"/> IS NOT THE CLASS COLUMN. One of its members is FINER than the class it
    /// belongs to, kept apart on purpose so a CATEGORY-worded rule can see the category Table 2 folds away:
    /// <see cref="Table2Class.NumericEditedDeEditing"/> is category numeric-edited, whose CLASS is alphanumeric.
    /// §2023:8.4.3.3.4 GR6c says it in words — "the categories numeric and numeric-edited are considered class and
    /// category national if the usage is national; otherwise they are considered class and category
    /// alphanumeric" — and §2023:8.5.2.1's own closing sentence is why the distinction has to exist at all: "Use of
    /// the name of a data class or data category in the rules of COBOL refers to the category unless class is
    /// specifically indicated." §2023:15.68.3 is the proof that BOTH readings are needed of the same operand: r1 is
    /// category-worded ("shall be of category alphanumeric or national") and r2 is class-worded ("shall be of
    /// the same class as argument-1").
    /// <para>⚠ <see cref="Table2Class.Alphabetic"/> is NOT such a member and must not be folded here — Table 2
    /// gives category alphabetic its own CLASS row. Cross rules merge it with alphanumeric by a rule-level
    /// exception they each state (see <see cref="IntrinsicArgumentRules.CrossBlock"/>), which is a different fact.</para>
    /// </para>
    /// <para>
    /// ⛔ IT IS A PROJECTION AND NOT A FOLD, and that distinction is the point.
    /// A hand-written ONE-CASE fold (Alphabetic → Alphanumeric) in <see cref="IntrinsicArgumentRules.CrossViolation"/> would
    /// reject <c>FUNCTION FIND-STRING(&lt;PIC ZZ9 item&gt; "5")</c> — legal under §2023:15.37.3
    /// r2, which admits "a data item or literal of either class alphabetic or alphanumeric" — as COBOL1627 with a
    /// message that NAMES the operand's class "alphanumeric (numeric-edited)" in the same
    /// sentence in which it refuses it for not being alphanumeric. TEN catalogued functions would inherit it, because
    /// every cross rule intersects these same candidate sets. A class the lattice refines is un-refined ONCE,
    /// here, never remembered at each screen.
    /// </para>
    /// <para>
    /// The national half of GR6 c) is <see cref="Table2Class.NumericEditedNational"/> (a <c>PIC ZZ9 USAGE NATIONAL</c>
    /// item, witnessed by <c>conformance:cases/13.18.63-VALUE/pb876_national_value_no_editing_bwz_inert</c>);
    /// this projection un-refines it to <see cref="Table2Class.National"/> exactly as it un-refines its display twin.
    /// </para>
    /// </remarks>
    public static Table2Class TableTwoClass(Table2Class c) => c switch
    {
        Table2Class.NumericEditedDeEditing => Table2Class.Alphanumeric,
        Table2Class.NumericEditedNational => Table2Class.National,
        _ => c,
    };
}
