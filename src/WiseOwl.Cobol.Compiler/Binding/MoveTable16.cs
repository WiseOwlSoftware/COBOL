// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>One operand's position in ISO §2023:14.9.25.3 Table 16 — the axes the table actually keys on, which are
/// finer than <see cref="PicCategory"/>. Alphabetic and alphanumeric-edited are separate ROWS/COLUMNS there but
/// share <see cref="PicCategory.Alphanumeric"/> here, and the numeric row splits on integer-vs-noninteger.</summary>
/// <param name="Category">The §2023:8.5.2.1 category.</param>
/// <param name="IsAlphabetic">PIC A — Table 16's Alphabetic row/column.</param>
/// <param name="IsEdited">Carries an edit mask — the Alphanumeric-edited and National-edited ROWS, which Table 16
/// prints separately from their plain categories. Both COLUMNS pair the edited form with the plain one
/// ("Alphanumeric-edited, Alphanumeric" and "National, National-edited"), which is why only the ROWS read this.</param>
/// <param name="IsNonInteger">A numeric operand with digits right of the decimal point — Table 16 splits the
/// numeric ROW into Integer and Noninteger and they differ in three columns.</param>
/// <param name="IsRefused">The operand is an item whose description was already refused (<see cref="PicInfo.IsRecovery"/>),
/// or a literal its edition gate refused (<see cref="BoundStringLiteral.IsRefused"/>): its <paramref name="Category"/> is not
/// a category the program's edition gives it, so it is no heading of the table and no MOVE involving it is refused by
/// Table 16 (kb/Work PB7360, PB7431).</param>
public readonly record struct Table16Operand(
    PicCategory Category, bool IsAlphabetic = false, bool IsEdited = false, bool IsNonInteger = false, bool IsRefused = false,
    bool IsIndex = false)
{
    /// <summary>⛔ THE ONE MAPPING of these axes to the table's printed headings (<see cref="Table16Category"/>), which
    /// the ONE table reads (<see cref="MoveValidity.Table16Refusal"/>, in the runtime because §2023:9.3.6 match rule 7 asks
    /// it at run time too). The alphabetic rider wins over an edit mask (a PIC A item is Table 16's
    /// Alphabetic row and column whatever else it carries); a group, every class SR1 governs (class index is one, <see cref="IsIndex"/>, whatever storage category its item has) and a refused description (<see cref="IsRefused"/>) are no heading.</summary>
    public Table16Category Heading => IsRefused || IsIndex ? Table16Category.None : Category switch
    {
        PicCategory.Alphanumeric => IsAlphabetic ? Table16Category.Alphabetic
            : IsEdited ? Table16Category.AlphanumericEdited : Table16Category.Alphanumeric,
        PicCategory.National => IsEdited ? Table16Category.NationalEdited : Table16Category.National,
        PicCategory.Numeric => IsNonInteger ? Table16Category.NumericNoninteger : Table16Category.NumericInteger,
        PicCategory.NumericEdited => Table16Category.NumericEdited,
        PicCategory.Boolean => Table16Category.Boolean,
        _ => Table16Category.None,
    };

    /// <summary>The Table-16 position of a described item — its OWN picture, or a bit / national group's as-if
    /// picture (§2023:13.18.29.4 GR1b/GR2b: a national group is Table 16's NATIONAL row, never the GR4 group
    /// exemption); an alphanumeric group is the GR4 conversion-free copy.</summary>
    public static Table16Operand Of(DataItem item) =>
        item.OperandPic is not { } p ? new Table16Operand(PicCategory.Group) : Of(p);

    /// <summary>The Table-16 position of a PICTURE — the one reading of its axes, for an item (<see cref="Of(DataItem)"/>)
    /// and for the entry whose description exists only as an analysed PICTURE (a report group entry's subject,
    /// <c>MoveTable16.NumericSenderRefusal</c>).</summary>
    public static Table16Operand Of(PicInfo p) =>
        new(p.Category, p.IsAlphabetic, p.EditMask is not null || p.LocaleEdit is not null,
            p.Category is PicCategory.Numeric && (p.IsFloat || p.Scale > 0), IsRefused: p.IsRecovery, IsIndex: p.Usage is Usage.Index);

    /// <summary>The Table-16 position of a PLACE — the entry every MOVE/INVOKE crossing must use, because a
    /// REFERENCE-MODIFIED view carries only PART of the inner item's finer flags: §2023:8.4.3.3.4
    /// GR6 gives the unique data item "the same class, category, and usage as that defined for identifier-1"
    /// EXCEPT the exhaustive lettered rewrites — alphanumeric-edited → alphanumeric, national-edited → national,
    /// numeric / numeric-edited → alphanumeric or national — so a view is NEVER edited and NEVER numeric (
    /// <c>MOVE AE-ITEM(1:2) TO a-boolean</c> is alphanumeric → boolean "Yes", refused), but it IS
    /// still ALPHABETIC over a PIC A item and BOOLEAN over a boolean one (kb/Work PB73: GR2's
    /// "as if redefined … alphanumeric" governs the ref-mod OPERATION, not the result — the 85 lineage kept the
    /// two rules apart — so <c>MOVE A-ITEM(1:2) TO a-boolean</c> and <c>MOVE B4(1:1) TO PIC 9</c> are the "No"
    /// cells their unsliced twins are). The CATEGORY routes through the ONE GR6 reader
    /// (<see cref="RefModPlace.CategoryOf"/>) and the alphabetic rider reads the inner PICTURE; a ref-mod view
    /// over a GROUP is an ELEMENTARY alphanumeric item (GR6's lead sentence), never Group-exempt.</summary>
    public static Table16Operand Of(Place p) => p switch
    {
        RefModPlace rm => new Table16Operand(rm.Category, IsAlphabetic: rm.Inner.Item.Pic is { IsAlphabetic: true }),
        _ => Of(p.Item),
    };

    /// <summary>The <c>--permissive</c> reading of a position (kb/Work PB73): the leniencies GnuCOBOL and this
    /// compiler's earlier releases extended — a NUMERIC-typed function treated as the Integer row (its literal
    /// text moves to a character receiver) and a reference-modified view read as plain alphanumeric (an alphabetic
    /// slice loses its row). Never the strict axis; the caller warns when only this reading admits the move.</summary>
    public static Table16Operand Lenient(Table16Operand op, bool isFunction, bool isRefModView) =>
        op with
        {
            IsNonInteger = op.IsNonInteger && !isFunction,
            IsAlphabetic = op.IsAlphabetic && !isRefModView,
        };
}

/// <summary>WHICH §2023:14.9.25.3 syntax rule refused a sender/receiver pair — the part of a refusal a caller frames
/// (its diagnostic code); the rule text itself is <see cref="MoveRefusal.Reason"/>.</summary>
public enum MoveRule
{
    /// <summary>SR2 — a strongly-typed group receiver takes only a same-type group.</summary>
    StrongGroup,
    /// <summary>SR6 / SR7 / SR8 — the source-shape rules (ZERO to alphabetic, non-boolean figurative to boolean,
    /// the fixed-width binary family to a non-numeric receiver).</summary>
    SourceShape,
    /// <summary>SR9 — a variable-length group moves only to or from a compatible group (§2023:8.5.1.12).</summary>
    VariableLength,
    /// <summary>SR10 — Table 16 itself, "for all other cases not described in Syntax rules 8 and 9".</summary>
    Table16,
}

/// <summary>One refusal of the §2023:14.9.25.3 validity question: the rule and its reason text.</summary>
public readonly record struct MoveRefusal(MoveRule Rule, string Reason);

/// <summary>
/// ⭐ ISO §2023:14.9.25.3's MOVE-validity question (SR2, SR6–SR9 and SR10's <b>Table 16 — Validity of types of MOVE
/// statements</b>), in ONE place: the chain here, the table and SR8's test in the runtime's <see cref="MoveValidity"/>,
/// which the universal dispatch asks at run time too.
/// </summary>
/// <remarks>
/// <para>
/// The table is not only MOVE's. §2023:14.8.2.3.3 rule 2d makes it the conformance rule for a BY CONTENT / BY VALUE
/// argument whose formal is not numeric, not an index item and not ANY LENGTH — "the conformance rules are the
/// same as for a MOVE statement with the argument as the sending operand and the corresponding formal parameter
/// as the receiving operand". So the INVOKE argument screen asks Table 16 the same question MOVE does, and
/// asking it in two places is how the two answers drift.
/// </para>
/// <para>
/// ⛔ THEY HAD ALREADY DRIFTED, WHICH IS WHY THIS EXISTS. <c>MoveBinder</c> implemented the
/// table; the INVOKE BY CONTENT screen (then <c>OoBinder.OoContentMismatch</c>) fell back to §2023:14.8.2.3.2 STRICT IDENTITY — the BY <b>REFERENCE</b>
/// rule — for boolean, national and numeric-edited formals. Identity is a much narrower test than Table 16, so
/// three pairings the standard admits were refused: boolean→national, alphanumeric→boolean and
/// national→boolean, each reported as a "category mismatch" naming a rule that does not govern the crossing.
/// </para>
/// <para>
/// ⛔ AND THE SOURCE-SHAPE RULES MOVED IN, BECAUSE A SECOND STATEMENT ASKS THEM. The remark that
/// stood here said §2023:14.9.25.3 SR6/SR7/SR8 "key on the bound operand's SHAPE, not on a Table-16 position, and
/// MoveBinder keeps them" — true of the axis, false of the OWNERSHIP: §2023:14.9.20.3 SR4 says an INITIALIZE REPLACING
/// pair is legal only if "a MOVE statement with identifier-2 or literal-1 as the sending item and an item of the
/// specified category as the receiving operand shall be valid", which is the WHOLE validity question, not the
/// table alone. So <see cref="ShapeRefusal(BoundOperand, Table16Operand)"/> answers the three
/// receiver-position-keyed source-shape rules and <see cref="SenderClassRefusal"/> answers SR1's sending half,
/// and MOVE and INITIALIZE ask the same code.
/// Each caller keeps only its own FRAMING (its diagnostic code and the statement text it quotes back).
/// </para>
/// <para>
/// ⛔ AND A THIRD STATEMENT ASKS THE WHOLE QUESTION, WHICH IS WHY SR9 IS HERE TOO AND WHY THERE IS A COMPOSITE
/// ENTRY. §2023:14.7.6 GR2 — "In a MOVE statement, at least one of the data items is an elementary
/// data item and the resulting move is valid according to the rules for the MOVE statement" — makes MOVE / ADD /
/// SUBTRACT CORRESPONDING's pairing decision the MOVE statement's own validity question, over two DATA ITEMS and
/// no bound operands. <see cref="DataItemRefusal"/> is that question in SR order; <see cref="VariableLengthRefusal"/>
/// is SR9's relation, which <c>MoveBinder.MoveCategoryLegality</c> frames as COBOL1931 for the MOVE the
/// program wrote. Rule 2 asked only Table 16, so SR8 and SR9 — the two rules SR10 explicitly defers to —
/// were unasked under CORRESPONDING: a BINARY-LONG namesake paired with a PIC X(5) one, and a variable-length-group
/// namesake paired with an elementary one and reached the run time.
/// </para>
/// <para>
/// ⚠ WHAT STAYS OUTSIDE: §2023:14.9.25.3 SR5's figurative→numeric prohibition for HIGH-VALUE, LOW-VALUE, QUOTE and the
/// ALL literal, whose three edition rows (permitted through 2014, removed at 2023, and the surviving
/// digit-only-ALL-to-integer exception) live in ONE place, <c>FigurativeAssociation.GateSr5</c> — an edition-gated
/// policy, not a flat refusal, so it is not expressible as a <see langword="string"/>? here. It has three askers:
/// <c>VersionConformancePass.GateMove</c> (every bound MOVE, per receiver), <c>VersionConformancePass.GateInitialize</c>
/// (INITIALIZE REPLACING's hypothetical MOVE, per category) and
/// <c>ParameterConformance.GateFigurativeEdition</c> (a figurative argument BY CONTENT into the formal parameter
/// §2023:14.8.2.3.3 rule 2 d) gives the MOVE rules). SR5's SPACE arm is NOT outside: SPACE into a numeric or numeric-edited item is
/// prohibited at every edition, so it is a flat refusal and <see cref="MoveValidity.FigurativeRefusal"/>
/// answers it beside SR6 and SR7.
/// </para>
/// </remarks>
public static class MoveTable16
{
    // ⛔ THE PARTIAL READERS ARE PRIVATE. ShapeRefusal, VariableLengthRefusal and
    // StrongGroupRefusal answer ONE rule each, and an asker outside this class that composed them by hand
    // could ask SR8 and SR10 but never SR9, or Table 16 alone. An asker reaches them only through Validity /
    // DataItemRefusal, so the next MOVE rule added to the chain reaches every asker without an edit, and a hand
    // composition is a COMPILE error rather than a review finding. Table 16 itself is the runtime's
    // MoveValidity.Table16Refusal (§2023:9.3.6 match rule 7 asks it at run time too, so the ONE table lives where both phases reach it); it is public for the
    // askers whose sender has no data item and no shape.

    /// <summary>The SENDER's position in the §2023:14.9.25.3 Table 16 category matrix (built in ONE
    /// place, and a FIELD builds through <c>Table16Operand.Of(Place)</c> so a ref-mod view takes §2023:8.4.3.3.4
    /// GR2/GR6's rewrites — category via the one GR6 reader, and the finer alphabetic/edited/noninteger flags
    /// erased, because the unique data item a view creates is plain class-and-category alphanumeric). An
    /// INTRINSIC sender reports the §2023:15.18.4 RV3 ALPHABETIC rider alongside its result category — the finer row
    /// Table 16 keys on and <c>PicCategory</c> deliberately cannot express (the PIC A fold).
    /// <para>It is a NAMED reader rather than an inline switch, and it sits HERE rather than in <c>MoveBinder</c>, because
    /// §2023:14.9.20.3 SR4 makes INITIALIZE REPLACING's identifier-2 / literal-1 the sending item of the same hypothetical
    /// MOVE. ⛔ It is a Table 16 POSITION, not a category: its <see cref="PicCategory.Group"/> is the
    /// §2023:14.9.25.4 GR4 group move, which no rule names as a category, so a rule worded by CATEGORY (the FROM-phrase
    /// function-class rules, §2023:14.9.32.3 SR2 · §2023:14.9.51.3 SR4 · §2023:14.9.35.3 SR9) asks
    /// <see cref="IntrinsicResultType.OperandCategory"/>, which gives an alphanumeric group §2023:8.5.2.1's alphanumeric
    ///.</para></summary>
    public static Table16Operand SenderPosition(BoundOperand source) => source switch
    {
        BoundStringLiteral sl => new Table16Operand(sl.Category, IsRefused: sl.IsRefused),
        BoundAllLiteral al => new Table16Operand(al.Category, IsRefused: al.IsRefused),
        BoundFieldOperand f when f.Place.DenotedItem is not null && f.Place.Item.OperandPic is null =>
            new Table16Operand(PicCategory.Group),   // GR4 — an ALPHANUMERIC group moves without conversion (D20)
        BoundFieldOperand f => Table16Operand.Of(f.Place),
        // A FOLDED function value (HIGHEST-ALGEBRAIC of PIC ZZ9 folds to 999) is the function, not a literal: its row is
        // its §2023:15.2 TYPE, asked of the ONE integer classifier exactly as the unfolded call below asks it, never its text's form.
        BoundNumericLiteral { FunctionValue: true } =>
            new Table16Operand(PicCategory.Numeric, IsNonInteger: !IntrinsicResultType.IsIntegerOperand(source)),
        BoundNumericLiteral nl => new Table16Operand(PicCategory.Numeric, IsNonInteger: nl.Text.Contains('.')),
        // An INTRINSIC sender's Table-16 row is its §2023:15.2 TYPE (kb/Work PB73): an
        // INTEGER function ("no digits to the right of the decimal point", §2023:15.2 GR5 — resolved per call by
        // the ONE IntrinsicResultType reader, so MAX over integers is integer) is the Integer row; a NUMERIC
        // function (item 4) is the NONINTEGER row whatever a particular reference's value — §2023:8.4.3.2.3 SR11's
        // principle for the integer-operand positions applies to the table's split too. --permissive
        // admits every function as integer (IsNonInteger: false), with a warning at the caller.
        BoundComputedOperand { Expr: BoundIntrinsicCall ic } =>
            new Table16Operand(ic.ResultCategory, ic.ResultIsAlphabetic,
                IsNonInteger: ic.ResultCategory is PicCategory.Numeric && !IntrinsicResultType.IsIntegerOperand(source)),
        BoundComputedOperand { Expr: BoundHeldValue held } computed => SenderPosition(computed with { Expr = held.Source }),
        BoundComputedOperand => new Table16Operand(PicCategory.Numeric),
        _ => new Table16Operand(PicCategory.Group),   // figuratives (ShapeRefusal's own arms) / errors — category-exempt
    };

    /// <summary>The SOURCE-SHAPE refusals of ISO §2023:14.9.25.3 — the rules that are decided by the sending operand's
    /// SHAPE against the receiving operand's Table-16 POSITION rather than by the table's own cells: SR8 (the
    /// fixed-width binary family), SR7 (a figurative constant whose characters are not boolean characters, and
    /// the <c>ALL</c>-literal form of the same) and SR6 (the figurative constant ZERO into an alphabetic item).
    /// Null when none of them refuses; the caller then asks <see cref="MoveValidity.Table16Refusal"/> for the table itself.
    /// <para>⛔ THE ORDER IS THE CALLER'S FORMER CONTROL FLOW, PRESERVED: SR8 short-circuits (a binary-family
    /// sender into a non-numeric receiver is answered by SR8, and §2023:14.9.25.3 SR10 applies only "for all other
    /// cases not described in Syntax rules 8 and 9"), and an SR7/SR6 refusal likewise pre-empts the table,
    /// whose figurative row is category-exempt by construction.</para>
    /// <para>⛔ SR6 IS NEW HERE AND WAS UNIMPLEMENTED ON BOTH PATHS: <c>MOVE ZERO TO a-PIC-A</c>
    /// stored <c>0000</c> and <c>INITIALIZE g REPLACING ALPHABETIC DATA BY ZERO</c> stored the same, because a
    /// figurative's Table-16 position is <c>PicCategory.Group</c> — deliberately exempt, since §2023:8.3.3.6.4 GR4
    /// gives ZERO no fixed category — so the table can never be the rule that refuses it. SR6 is written
    /// precisely to cover what the table cannot.</para>
    /// <para>⛔ THE ITEM-KEYED HALF IS THE <see cref="ShapeRefusal(DataItem, Table16Operand)"/> OVERLOAD AND THIS
    /// ENTRY DELEGATES TO IT. Every rule here whose antecedent reads "if identifier-1 references
    /// a DATA ITEM described with …" needs nothing but the sending ITEM, and §2023:14.7.6 GR2's CORRESPONDING
    /// filter has only an item — no bound operand exists for a pair until after the pairing decision is made.
    /// Writing SR8's test a second time over there is duplication, so the
    /// two entries are ONE body: the item-keyed rules live in the overload, this one adds only the arms a data
    /// item can never satisfy (a figurative constant is not a data item), and the NEXT item-keyed rule reaches
    /// both askers without an edit.</para></summary>
    private static string? ShapeRefusal(BoundOperand sender, Table16Operand receiver, MoveCitations cites)
    {
        // SR8 and every other rule keyed on the sending DATA ITEM — asked through the one item-keyed entry.
        if (sender is BoundFieldOperand f && ShapeRefusal(f.Place.Item, receiver, cites) is { } itemKeyed)
            return itemKeyed;

        // ⚠ PAGE-COUNTER / LINE-COUNTER ARE NOT SR8's SENDERS, BY DESIGN. SR8 keys on "a data
        // item described with usage binary-char, -short, -long or -double" — a USAGE clause a program wrote. A report counter
        // is a register (a BoundComputedOperand, never a BoundFieldOperand) whose §2023:8.4.3.15.4 GR1 description names
        // "unsigned integer data items of class and category numeric" and NO usage: the unsigned 32-bit shape
        // (PicInfo.ReportCounterItem) is the implementor's latitude, not a usage clause, so only Table 16's numeric-integer
        // row judges the move and MOVE PAGE-COUNTER TO an alphanumeric item is legal. The usage-keyed rules that speak of
        // "described implicitly or explicitly" (STRING §2023:14.9.43.3 SR1, §2023:8.8.4.2.5) DO read the implicit usage.

        // §2023:14.9.25.3 SR6 / SR7 — the figurative-constant rules, written ONCE in the runtime (MoveValidity.FigurativeRefusal)
        // because the activation relations ask them too, of a figurative argument BY CONTENT.
        // ⚠ `ALL ZERO` IS the figurative constant ZERO and IS refused by SR6: §2023:8.3.3.6.2 Format 1 prints ALL as an
        // OPTIONAL (un-underlined) word of the zero format, so it binds to the same 'Z' kind. What SR6 does NOT
        // reach is `ALL "0"` — Format 6's ALL-literal, a different figurative constant, which Table 16 places in
        // the Alphanumeric row that the Alphabetic column admits.
        // ⚠ A REFERENCE-MODIFIED PIC A RECEIVER IS ALPHABETIC HERE AND IS REFUSED ON BOTH AXES, INCLUDING
        // --permissive. Table16Operand.Of(Place) keeps the alphabetic rider over a ref-mod view (kb/Work PB73's
        // adjudication of §2023:8.4.3.3.4 GR6), and the caller's --permissive lever is defined against TABLE 16's
        // reading of such a view, not against SR6 — which the standard states unconditionally, with no reference
        // to the table. Asked and answered rather than left to be rediscovered.
        // §2023:14.9.25.3 SR5's SPACE arm rides the same reader: it is prohibited at every edition, so it
        // is a flat refusal here and not one of FigurativeAssociation.GateSr5's edition rows.
        return sender is BoundFigurative or BoundAllLiteral
            ? MoveValidity.FigurativeRefusal(FigurativeSenderOf(sender), receiver.Heading, cites)
            : null;
    }

    /// <summary>Which figurative sender ISO §2023:14.9.25.3's figurative rules tell apart: SPACE (SR5's arm that holds at
    /// every edition), ZERO (SR6; boolean zeros in a boolean context, §2023:8.3.3.6.4 GR4), and SR7's
    /// exemption for an ALL literal every one of whose characters is '0' or '1'. The ONE reading of it, which an
    /// activation argument's description carries too (<c>ActivationDescriptions.OfValue</c>). An
    /// operand that is no figurative constant reads as <see cref="FigurativeSender.Other"/>.</summary>
    public static FigurativeSender FigurativeSenderOf(BoundOperand figurative) => figurative switch
    {
        BoundFigurative { Kind: 'Z' } => FigurativeSender.Zero,
        BoundFigurative { Kind: 'S' } => FigurativeSender.Space,
        BoundAllLiteral { Literal: { Length: > 0 } chars } when chars.All(c => c is '0' or '1') =>
            FigurativeSender.BooleanCharacters,
        _ => FigurativeSender.Other,
    };

    /// <summary>The ITEM-KEYED source-shape refusals of ISO §2023:14.9.25.3 — the rules whose antecedent is
    /// <i>"if identifier-1 references a data item described with …"</i>, so the sending DATA ITEM is the whole
    /// of their input. Today that is SR8 alone: <i>"If identifier-1 references a data item described with usage
    /// binary-char, binary-short, binary-long, or binary-double, identifier-2 shall reference a numeric or
    /// numeric-edited item."</i> §2023:14.9.25.3 SR10 defers to it explicitly — <i>"for all other cases not described
    /// in Syntax rules 8 and 9"</i> — so it is asked BEFORE <see cref="MoveValidity.Table16Refusal"/>, never instead of it.
    /// <para>⛔ THIS IS THE HOME, AND THE <see cref="ShapeRefusal(BoundOperand, Table16Operand)"/> ENTRY CALLS IT.
    /// Two askers reach it: <c>MoveBinder</c> / <c>InitializeBinder</c> through the bound-operand
    /// entry, and <c>CorrespondingBinder</c>'s §2023:14.7.6 rule-2 filter through <see cref="DataItemRefusal"/>, which
    /// has data items and no bound operands at all. A new item-keyed rule goes HERE and both get it; putting one
    /// in the bound-operand entry instead is the two-arm split that made <c>MOVE CORRESPONDING</c> pair a
    /// <c>BINARY-LONG</c> sender with a <c>PIC X(5)</c> receiver while the written MOVE of the same two items was
    /// refused COBOL0819.</para>
    /// <para>⚠ A GROUP RECEIVER IS REFUSED, and that is the rule's letter: SR8 requires identifier-2 to
    /// reference "a numeric or numeric-edited item", and a group item is neither. The §2023:14.9.25.4 GR4 group
    /// exemption is Table 16's, not SR8's — SR10 is the rule that routes to the table, and SR10 does not reach
    /// a case SR8 describes.</para></summary>
    private static string? ShapeRefusal(DataItem sender, Table16Operand receiver, MoveCitations cites) =>
        MoveValidity.BinaryWidthRefusal(IsBinaryWidth(sender), receiver.Heading, cites);

    /// <summary>⛔ THE CITATIONS OF §2023:14.9.25.3's RULES IN THE EDITION IN FORCE (kb/Work PB4950), which every asker of the chain hands
    /// to <see cref="MoveValidity"/>: the edition's own numbers from COBOL-2002 on (<see cref="ConformanceChapter.Of"/>, the one table the
    /// conformance reasons cite from too), and at COBOL-85 the three general rules of
    /// §1985:VI.6.19.4 GR3 that state what Table 16 prints — a) SPACE, an alphabetic, alphanumeric-edited item to a numeric one,
    /// b) a numeric item (ZERO included) to an alphabetic one, c) a noninteger one to an alphanumeric one. A rule 85 lacks (the boolean
    /// and national cells, SR7's boolean characters, SR8's binary usages: categories and usages COBOL-2002 introduced) stays at its 2023
    /// number and says so with the edition gate's own phrase, "(targeting COBOL-85)".</summary>
    public static MoveCitations CitationsOf(EditionInfo edition) =>
        edition.Choose(CitationsAt1985(edition), ConformanceChapter.Of(edition).Move);

    private static MoveCitations CitationsAt1985(EditionInfo edition)
    {
        string toNumeric = "§1985:VI.6.19.4 GR3a";
        string toAlphabetic = "§1985:VI.6.19.4 GR3b";
        string notIn85(string cite, string what) => $"{cite}; {what} are COBOL-2002 introductions (targeting COBOL-{edition.Year})";
        return MoveCitations.Iso2023 with
        {
            Boolean = notIn85(MoveCitations.Iso2023.Boolean, "the boolean category and boolean characters"),
            BinaryWidth = notIn85(MoveCitations.Iso2023.BinaryWidth, "the BINARY-CHAR, -SHORT, -LONG and -DOUBLE usages"),
            Table16 = notIn85(MoveCitations.Iso2023.Table16, "the national and boolean categories"),
            Space = "§1985:VI.6.19.4 GR3a",
            Zero = "§1985:VI.6.19.4 GR3b",
            ToNumeric = toNumeric,
            NumericToAlphabetic = toAlphabetic,
            Noninteger = "§1985:VI.6.19.4 GR3c",
        };
    }

    /// <summary>SR8's antecedent — "a data item described with usage binary-char, binary-short, binary-long, or
    /// binary-double" — the ONE reading of it, which the universal crossing's description carries too
    /// (<c>ActivationDescriptions</c>, <see cref="ActivationDescription.BinaryWidth"/>).</summary>
    public static bool IsBinaryWidth(DataItem item) =>
        item.Pic is { } p && UsageFamilies.IsFixedWidthBinary(p.Usage);

    /// <summary>ISO §2023:14.9.25.3 SR9 — <i>"If identifier-1 or identifier-2 references a variable-length group then
    /// these groups shall be compatible groups as specified in 8.5.1.12, Variable-length groups"</i> — as the
    /// REASON the move is invalid, or <see langword="null"/> when the rule is satisfied or not engaged. The
    /// relation itself is the ONE <see cref="VariableLengthCompatibility"/> module; this is the MOVE statement's
    /// application of it, and SR10 defers to it exactly as it defers to SR8.
    /// <para>A <see langword="null"/> operand means <i>"not a plain data item"</i> — a literal, a function
    /// result, or a reference-modified operand (§2023:8.4.3.3.4 GR6 makes it an ELEMENTARY alphanumeric item). A
    /// level-66 THROUGH alias is NOT null here: §2023:13.18.45.4 GR2 makes it an alphanumeric GROUP item, and it is
    /// passed as itself. §2023:8.5.1.12.1 states the prohibition in
    /// terms of the OTHER OPERAND — <i>"a variable-length group … may not undergo a comparison or a move
    /// operation, in either direction, explicitly or otherwise, unless the other operand is a compatible
    /// group"</i> — so such an operand is a violation, not a fall-through.</para>
    /// <para>⛔ IT IS A READER RATHER THAN A CHECK because its two askers frame it differently,
    /// the same shape <see cref="SenderClassRefusal"/> already has: <c>MoveBinder</c>
    /// <c>.MoveCategoryLegality</c> reports it as COBOL1931 about the MOVE the programmer wrote, and
    /// <see cref="DataItemRefusal"/> reads it SILENTLY, because §2023:14.7.6 GR2 makes an invalid move a pair that
    /// does not correspond rather than a diagnostic. Before this, CORRESPONDING did not ask it at all and a
    /// variable-length-group namesake paired with an elementary one, reaching the run time as a
    /// <c>NotImplementedCobolFeatureException</c> for the whole-group image the pair can never have.</para>
    /// <para>No edition gate is needed and none is written: a variable-length group can only be DECLARED from
    /// COBOL-2014 (the DYNAMIC LENGTH clause §2023:13.18.19 and OCCURS Format 4 §2023:13.18.38), so the rule is
    /// unreachable below 2014 by construction rather than by a predicate that could drift.</para></summary>
    private static string? VariableLengthRefusal(DataItem? sender, DataItem? receiver, EditionInfo edition) =>
        VariableLengthCompatibility.PairRefusal(sender, receiver, "sending", "receiving",
            "may move only to or from a compatible GROUP", edition);

    /// <summary>
    /// ⭐ <b>THE WHOLE OF ISO §2023:14.9.25.3's VALIDITY QUESTION FOR A DATA-ITEM SENDER AND A DATA-ITEM RECEIVER</b>,
    /// in SR order — the form §2023:14.7.6 GR2 asks. Null when the move is valid.
    /// <para>Rule 2 reads <i>"In a MOVE statement, at least one of the data items is an elementary data item and
    /// the resulting move is valid according to the rules for the MOVE statement"</i>, so the CORRESPONDING
    /// pairing decision IS this question, and asking it as three or four separate calls at the call site is how
    /// the next rule gets added to one asker and not the other. One entry, asked once.</para>
    /// <para>⚠ SR1's class half (<see cref="SenderClassRefusal"/>) is deliberately NOT in the chain. Its only
    /// other asker excludes those operands EARLIER and more broadly: §2023:14.7.6 GR4 — <i>"Neither data item …
    /// is of class index, message-tag, object, or pointer"</i> — drops such a child on BOTH sides before any
    /// pair is formed (<c>CorrespondingBinder.CorrEligible</c>), where SR1 as written reaches only the sender.
    /// Adding it here would put two mechanisms on one question, which is what this class exists to prevent.</para>
    /// <para>⚠ AND NEITHER IS SR5's figurative→numeric prohibition, for the reason the class header gives: its
    /// three edition rows live in <c>FigurativeAssociation.GateSr5</c>, and a figurative constant is not a data
    /// item, so no operand this entry can be given could reach it.</para>
    /// </summary>
    public static string? DataItemRefusal(DataItem sender, DataItem receiver, EditionInfo edition) =>
        Chain(sender, ShapeRefusal(sender, Table16Operand.Of(receiver), CitationsOf(edition)), Table16Operand.Of(sender),
              Table16Operand.Of(receiver), receiver, edition)?.Reason;

    /// <summary>
    /// ⭐ <b>THE WHOLE OF ISO §2023:14.9.25.3's OPERAND-PAIR VALIDITY QUESTION FOR ONE RECEIVING PLACE</b> — SR2, SR6/SR7/SR8,
    /// SR9 and SR10 in SR order, for a BOUND sending operand. It is the form every asker holding an operand uses:
    /// the written MOVE (and every implicit move <c>MoveBinder.BindMoveOf</c> binds), and §2023:14.8.2.3.3 rule 2d's
    /// BY CONTENT / BY VALUE argument, whose conformance rules "are the same as for a MOVE statement with the
    /// argument as the sending operand and the corresponding formal parameter as the receiving operand" — the
    /// WHOLE question, never Table 16 alone.
    /// <para>The answer carries WHICH rule refused, because the explicit MOVE frames each rule under its own
    /// diagnostic (COBOL1533 for SR2, COBOL1931 for SR9, COBOL0819 for the others, with SR10's
    /// <c>--permissive</c> re-reading) while every other asker only needs "valid or not, and why". The RULES are
    /// written once, here; only the framing is the caller's.</para>
    /// </summary>
    public static MoveRefusal? Validity(BoundOperand sender, Place receiver, EditionInfo edition) =>
        Validity(sender, Table16Operand.Of(receiver), receiver.DescribedItem, edition);

    /// <summary>The same question against a receiving POSITION rather than a place — the form §2023:14.9.20.3 SR4 asks,
    /// whose receiving operand is "an item of the specified category": a hypothetical elementary item that has a
    /// Table-16 position and no data item (<paramref name="receiverItem"/> null, which SR9's reader reads as
    /// "not a group" — exactly what such an item is).</summary>
    public static MoveRefusal? Validity(BoundOperand sender, Table16Operand receiver, DataItem? receiverItem, EditionInfo edition) =>
        Chain(OperandItem(sender), ShapeRefusal(sender, receiver, CitationsOf(edition)), SenderPosition(sender), receiver, receiverItem, edition);

    /// <summary>ISO §2023:13.18.54.3 SR2 — "The category of the subject of the entry shall be valid as the category of a
    /// receiving operand in a MOVE statement for a sending operand of the category numeric" — as the REASON the
    /// category is refused, or null. The question is the MOVE chain's own, asked of a receiving
    /// POSITION and a sender that is only "numeric": the sum counter is no data item the programmer wrote, and its
    /// scale is the entry's own (§2023:13.18.54.4 GR1), so the sender is read as the INTEGER numeric row — the one SR2's
    /// "of the category numeric", which says nothing of a decimal point, cannot refuse more than (the NONINTEGER
    /// row adds only "No" cells, among them the alphanumeric receivers an integer sum may legally fill).
    /// ⛔ It rides <see cref="Chain"/> like every other asker, so a rule added to the chain reaches it.</summary>
    public static string? NumericSenderRefusal(Table16Operand receiver, EditionInfo edition) =>
        Chain(null, null, new Table16Operand(PicCategory.Numeric), receiver, null, edition)?.Reason;

    /// <summary>The ONE chain every composite entry runs, in SR order. SR2 first (it is a whole-group identity
    /// rule and pre-empts every per-category reading); SR8 (with SR6/SR7 for a bound operand) and SR9 next,
    /// because §2023:14.9.25.3 SR10 — Table 16 — applies only "for all other cases not described in Syntax rules 8
    /// and 9"; the table last.</summary>
    private static MoveRefusal? Chain(DataItem? senderItem, string? shape, Table16Operand senderPos,
                                      Table16Operand receiverPos, DataItem? receiverItem, EditionInfo edition) =>
        StrongGroupRefusal(senderItem, receiverItem, edition) is { } sr2 ? new MoveRefusal(MoveRule.StrongGroup, sr2)
        : shape is { } sr8 ? new MoveRefusal(MoveRule.SourceShape, sr8)
        : VariableLengthRefusal(senderItem, receiverItem, edition) is { } sr9 ? new MoveRefusal(MoveRule.VariableLength, sr9)
        : MoveValidity.Table16Refusal(senderPos.Heading, receiverPos.Heading, CitationsOf(edition)) is { } sr10
            ? new MoveRefusal(MoveRule.Table16, sr10)
        : null;

    /// <summary>ISO §2023:14.9.25.3 SR2 — <i>"If identifier-2 references a strongly-typed group item, identifier-1 shall
    /// be specified and be described as a group item of the same type"</i> — as the REASON, or null. The rule is
    /// keyed on the RECEIVING side, as the former <c>StatementValidation.CheckStrongMove</c> read it (§2023:8.5.3.3 — a
    /// strong record accepts only a same-type whole-record source; a strong-type SENDER to a non-strong receiver
    /// is admitted by Table 16), and it is now asked by every asker of the chain: a CORRESPONDING
    /// pair whose receiver is a strongly-typed group (§2023:14.7.6 GR2 needs only ONE side elementary) was admitted
    /// because the pairing filter never asked SR2.</summary>
    private static string? StrongGroupRefusal(DataItem? sender, DataItem? receiver, EditionInfo edition) =>
        receiver is not null && StrongTypeModel.IsStrongGroup(receiver)
        && (sender is null || !StrongTypeModel.SameType(sender, receiver, edition))
            ? "the sending operand shall be a group item of the same type (ISO "
                + edition.CiteFrom2002("§2002:14.8.24.2 SR2", "§2023:14.9.25.3 SR2", y2014: "§2014:14.9.24.2 SR2") + " / "
                + edition.CiteFrom2002("§2002:8.5.3.2", "§2023:8.5.3.3", y2014: "§2014:8.5.3.2") + ")"
            : null;

    /// <summary>The DATA ITEM an operand references for the item-keyed rules (SR2, SR9), or null when it is not a plain
    /// data item: a place's <see cref="Place.DescribedItem"/>. A reference-modified place is
    /// deliberately NOT unwrapped — §2023:8.4.3.3.4 GR6 makes its unique data item elementary alphanumeric whatever the
    /// inner item is — so it answers null for that view. ⛔ A level-66 THROUGH alias IS a data
    /// item, and a GROUP one (§2023:13.18.45.4 GR2): its place's Item is the ALIAS itself, never the record behind it,
    /// and §2023:8.5.1.12 walks the alias's own span (<c>VariableLengthCompatibility.AliasAtoms</c>) — treating it as a
    /// null operand told the user "the sending operand is not a group item" about a group item.
    /// A non-THROUGH alias forwards its attributes to the renamed item (GR1). ONE reader, kept here beside
    /// <see cref="Validity"/> so the rules and their operand vocabulary live together.</summary>
    public static DataItem? OperandItem(BoundOperand operand) => operand switch
    {
        BoundFieldOperand { Place: var p } => p.DescribedItem,
        BoundCurrentRecord { Area: var a } => a.DescribedItem,
        _ => null,
    };


    /// <summary>ISO §2023:14.9.25.3 SR1's SENDING half — "The class of identifier-1 or identifier-2 shall not be
    /// index, message-tag, object, or pointer" — as the refusal text, or null when the sender's class is
    /// admitted.
    /// <para>⛔ IT IS A READER RATHER THAN A CHECK because its two askers frame it differently: <c>MoveBinder</c>
    /// reports it as COBOL0809 about the MOVE the programmer wrote, and <c>InitializeBinder</c> reports it as
    /// §2023:14.9.20.3 SR4 about a MOVE that exists only in the rule. One rule, one classifier
    /// (<c>IntrinsicArgumentRules.ClassOf</c> — the ONE §2023:8.5.2.1 Table-2 reader), two framings.</para>
    /// <para>⛔ THE CLASS COMES FROM <c>IntrinsicArgumentRules.ClassOf</c>, NEVER FROM A RE-DERIVED USAGE TEST.
    /// The two arms this replaced each pattern-matched ONE operand shape — a field whose usage is index, and an
    /// intrinsic call whose §2023:15.2 GR6 type is index — so the THIRD shape, an index-NAME operand
    /// (<c>BoundIndexRef</c>, which the same classifier has reported as class index since kb/Work R27), was
    /// class index to every other screen in the compiler and numeric to this one.</para></summary>
    public static string? SenderClassRefusal(BoundOperand sender, EditionInfo edition, bool procedureDivisionStatement = true) =>
        Sr1ClassRefusal(edition, IntrinsicArgumentRules.ClassOf(sender),
            sender is BoundComputedOperand { Expr: BoundIntrinsicCall ic }
                ? $"{edition.CiteFrom2002("§2002:15.1 GR6", "§2023:15.2 GR6", y2014: "§2014:15.2 GR6")} — FUNCTION {ic.Sig.Name} over index arguments is an INDEX function, of the "
                  + "class and category index"
                : null,
            procedureDivisionStatement);

    /// <summary>ISO §2023:14.9.25.3 SR1's RECEIVING half — the SAME sentence, which names "identifier-1 OR
    /// identifier-2" and therefore reaches a receiving operand exactly as it reaches a sending one.
    /// <para>⛔ THIS ARM EXISTS BECAUSE THE OTHER ONE WAS THE ONLY ONE THAT WAS EVER FIXED (
    /// <c>feedback_two_arm_dispatch</c>, this repository's most reproducible defect shape). <c>MoveBinder</c>'s
    /// receiver loop asked <c>t.Item.Pic is { Usage: Usage.Index }</c> — one USAGE, hand-written, beside a
    /// sending arm that had already been routed through the class table — so <c>MOVE NULL TO P</c> over a
    /// <c>USAGE POINTER</c> item reached ROSLYN and surfaced <c>CS0029: Cannot implicitly convert type 'string'
    /// to 'WiseOwl.Cobol.Runtime.ManagedPointer'</c>, a message about generated C#, in place of a COBOL diagnostic.
    /// Both arms now read one core, so the answer cannot differ by position.</para>
    /// <para>A reference-modified receiver is classified through <c>IntrinsicArgumentRules.ClassOfPlace</c> like
    /// any other place: §2023:8.4.3.3.4 GR6's unique data item has the class its rules give it, and §2023:8.4.3.3.3 SR5
    /// admits reference modification only over class alphanumeric, boolean or national anyway, so no excluded
    /// class can arrive wearing a modifier.</para></summary>
    public static string? ReceiverClassRefusal(Place receiver, EditionInfo edition) =>
        Sr1ClassRefusal(edition, IntrinsicArgumentRules.ClassOfPlace(receiver), null, procedureDivisionStatement: true);

    /// <summary>
    /// ⭐ ISO §2023:14.9.25.3 SR1 ITSELF — <i>"The class of identifier-1 or identifier-2 shall not be index,
    /// message-tag, object, or pointer"</i> — asked of ONE operand's class, whichever position it occupies.
    /// <para>⛔ THE EXCLUDED SET IS THE RULE'S WHOLE LIST, NOT THE ONE MEMBER THAT HAPPENED TO BE REACHABLE.
    /// This test was <c>is not CobolClass.Index</c>, excused by a comment asserting that
    /// "message-tag/object/pointer classes cannot reach a bound MOVE yet (their usages are compile-gated
    /// skeletons)". <c>PicInfo</c> contradicted that premise in its own XML docs — <c>Usage.Pointer</c> "LIVE
    /// (Phase-4b increment 1)", <c>Usage.ProgramPointer</c> "LIVE (P10 Step 7)", <c>Usage.ObjectReference</c>
    /// "LIVE (the Phase-3 OO spine)" — and <c>conformance:cases/13.18.5-BASED/based_pointer</c> exercises a live USAGE POINTER
    /// end to end. MEASURED at <c>--std 2023</c> and <c>--std 2002</c>: <c>MOVE P TO Y</c> (pointer into
    /// <c>PIC X(8)</c>) printed <c>Y=[WiseOwl.Cobol]</c> — the CLR type name of the pointer carrier, deposited in a
    /// user's alphanumeric item with no diagnostic anywhere. A premise about what "cannot reach" a screen is
    /// self-invalidating: it is written while a feature is staged and never revisited when the feature lands,
    /// so the rule is written out in full instead.</para>
    /// <para>MESSAGE-TAG is a <see cref="CobolClass"/> member, so an operand of that class is refused
    /// here like the other three. <c>MoveOperandClassDriftTests</c> asserts that every usage §2023:13.18.60.3 SR4 names — which is
    /// exactly the six producing these four classes — is refused here, so a usage that gains a bound model fails the test
    /// rather than the screen silently narrowing.</para>
    /// <para>Class POINTER spans THREE categories — data-pointer, function-pointer and program-pointer
    /// (§2023:8.5.2.1 Table 2) — which is why the question is asked of the CLASS: a usage test would have missed
    /// FUNCTION-POINTER exactly as the old one missed the others.</para>
    /// </summary>
    /// <param name="cls">The operand's §2023:8.5.2.1 Table-2 class, or null when it is not statically decidable (a
    /// figurative constant whose class the context chooses) — which fails OPEN, as every class screen here does.</param>
    /// <param name="why">An operand-shape-specific reason to append, or null for the class's own.</param>
    private static string? Sr1ClassRefusal(EditionInfo edition, CobolClass? cls, string? why, bool procedureDivisionStatement) => cls switch
    {
        // COBOL-85 states the rule as its own SR4 ("An index data item must not appear as an operand of a MOVE statement",
        // §1985:VI.6.19.3 SR4) and lists the contexts of an index data item in the USAGE clause (§1985:VI.5.14.3 SR5): no
        // intrinsic function, no inline method and no INVOKE exist there (kb/Work PB4950). SR5 limits what a Procedure Division
        // STATEMENT may reference (§1985:IV.4.4.1), so a Report Section clause that executes an implicit MOVE (the SOURCE clause,
        // §1985:XIII.3.18.3 SR2) does not cite it at COBOL-85: SR4 alone refuses the sender there.
        CobolClass.Index => edition.Choose("a MOVE operand must not be an index data item (", "a MOVE operand shall not be of class index (")
            + Sr1Rule(edition)
            + IndexContextClause(why ?? IndexExplicitReferenceRule(edition, procedureDivisionStatement)) + ")",
        // The class arms name the rule of the edition in force: §2002:14.8.24.2 SR1, §2014:14.9.24.2 SR1,
        // §2023:14.9.25.3 SR1, and the pointer data items' reference rules §2002:13.16.58.2 SR8/SR7, §2014:13.18.60.2 SR9/SR8,
        // §2023:13.18.60.3 SR9/SR8. COBOL-85 has none of these classes, and only COBOL-2023 has class message-tag.
        CobolClass.Pointer => "a MOVE operand shall not be of class pointer, the class of the "
            + edition.Choose("data-pointer and program-pointer", "data-pointer, function-pointer and program-pointer", y2002: "data-pointer and program-pointer")
            + " categories (" + Sr1Rule(edition) + "; "
            + EditionInfo.Designated(edition.CiteFrom2002("§2002:13.16.58.2 SR8", "§2023:13.18.60.3 SR9", y2014: "§2014:13.18.60.2 SR9"))
            + " — a data-pointer data item \"may be referenced explicitly only in a CALL "
            + "statement, an INITIALIZE statement, an INVOKE statement, a SET statement, a relation condition, "
            + "a procedure division header, the argument list of an inline invocation of a method, as an "
            + "argument in a function-identifier, in the RETURNING phrase of an ALLOCATE statement, or in a "
            + "FREE statement\", and "
            + edition.CiteFrom2002("§2002:13.16.58.2 SR7", "§2023:13.18.60.3 SR8", y2014: "§2014:13.18.60.2 SR8")
            + " says the same of a program-pointer). Use SET to assign a pointer",
        CobolClass.MessageTag => "a MOVE operand shall not be of class message-tag — §2023:8.5.2.1 Table 2 gives usage "
            + "MESSAGE-TAG the message-tag category of class message-tag (ISO §2023:14.9.25.3 SR1; §2023:8.4.3.10.3 SR1b admits NULL "
            + "only as a sending operand of an INITIALIZE or a SET statement or in a message-tag relation condition). "
            + "Use SET to assign a message tag",
        CobolClass.Object => "a MOVE operand shall not be of class object, the class of the object-reference category of a "
            + "USAGE OBJECT REFERENCE item (" + Sr1Rule(edition) + "). Use SET to assign an object reference",
        _ => null,
    };

    /// <summary>The MOVE rule that bars class index as an operand, in the edition in force: §1985:VI.6.19.3 SR4, §2002:14.8.24.2 SR1,
    /// §2014:14.9.24.2 SR1, §2023:14.9.25.3 SR1 (each checked with <c>scripts/spec/cite.py --check</c>), so a COBOL-2002 or COBOL-2014
    /// compile is sent to its own edition's text and not to COBOL-2023's.</summary>
    private static string Sr1Rule(EditionInfo edition) =>
        edition.CiteRule("§1985:VI.6.19.3 SR4", "§2023:14.9.25.3 SR1", "§2002:14.8.24.2 SR1", "§2014:14.9.24.2 SR1");

    private static string IndexContextClause(string rule) => rule.Length == 0 ? "" : "; " + rule;

    /// <summary>The rule that closes the set of contexts an index data item may be referenced in, with the contexts that edition names:
    /// §1985:VI.5.14.3 SR5, §2002:13.16.58.2 SR9 and §2014:13.18.60.2 SR10 (an intrinsic function argument and an inline method
    /// invocation argument join the list at 2002) and §2023:13.18.60.3 SR10.</summary>
    internal static string IndexExplicitReferenceRule(EditionInfo edition, bool procedureDivisionStatement) => edition.Cite(
        procedureDivisionStatement
            ? "§1985:VI.5.14.3 SR5 — only a SEARCH or SET statement, a relation condition, the USING phrase of a "
                + "Procedure Division header or the USING phrase of a CALL statement may reference an index data item"
            : "",
        "§2023:13.18.60.3 SR10 — only a SEARCH or SET statement, a relation condition, an "
            + "intrinsic-function or inline-method argument, or a procedure-division / CALL / INVOKE "
            + "USING phrase may reference an index data item",
        "§2002:13.16.58.2 SR9 — only a SEARCH or SET statement, a relation condition, an "
            + "intrinsic-function or inline-method argument, or a procedure-division / CALL / INVOKE "
            + "USING phrase may reference an index data item",
        "§2014:13.18.60.2 SR10 — only a SEARCH or SET statement, a relation condition, an "
            + "intrinsic-function or inline-method argument, or a procedure-division / CALL / INVOKE "
            + "USING phrase may reference an index data item");
}
