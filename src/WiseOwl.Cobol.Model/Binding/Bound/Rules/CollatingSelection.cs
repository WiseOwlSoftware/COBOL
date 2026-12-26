// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>The classifiers for <see cref="CollatingClass"/>, asked once so no consumer re-decides them.
/// <para>⛔ THERE ARE TWO QUESTIONS HERE AND THEY ARE NOT THE SAME QUESTION. <see cref="Of(PicCategory?)"/> answers
/// the ONE-OPERAND question — "what class is this SORT/MERGE KEY, and which of §2023:14.9.40.4 GR5 / §2023:14.9.24.4 GR5's
/// two separately-determined sequences does it take?", where a key of class numeric takes NEITHER.
/// <see cref="ForComparison"/> answers the TWO-OPERAND question — "which of §2023:8.8.4.2's per-class comparison rules
/// does this relation select?", where §2023:8.8.4.2.5 makes a numeric integer operand compared with an ALPHANUMERIC
/// operand an alphanumeric comparison that §2023:8.8.4.2.7 collates. Folding the comparison question onto the SORT-key
/// classifier dropped the program collating sequence from every <c>numeric-item &lt; SPACE</c> relation and turned
/// NIST NC215A's SEQ-TEST-GF-6/-7 from PASS to FAIL*.</para></summary>
public static class CollatingSelection
{
    /// <summary>⛔ THE ONE data-CATEGORY reading of a bound relation operand — literals carry their own tag
    /// (<see cref="Bound.BoundStringLiteral.Category"/>); a reference-modified field is the unique item of its
    /// inner's class view (alphanumeric for the classic categories, ISO §2023:8.4.3.3.4 GR6 — but national/boolean ref-mod
    /// stays national/boolean, GR1/GR5a); a plain field asks <c>DataItem.OperandPic</c>, never raw <c>Pic</c>, so a
    /// bit / national GROUP answers as the elementary item §2023:13.18.29.4 GR1b/GR2b makes it; null only for the
    /// genuinely context-dependent shapes (a figurative, whose category §2023:8.3.3.6.4 GR1 takes from its context;
    /// an error operand).
    /// <para>It is named here rather than in the renderer because the BINDER asks it too: §2023:14.9.13.3 SR3 admits a
    /// range's <c>IN alphabet-name-1</c> phrase only "when the literals or identifiers specified in the THROUGH
    /// phrase are of class alphabetic, alphanumeric, or national", and chooses the alphabet's own class from the
    /// same reading. Two copies of a category reader is precisely the shape that handed a GROUP-USAGE NATIONAL
    /// operand the alphanumeric weight table twice already.</para>
    /// <para>⛔ ONE COPY ONLY, HERE. This name is the body of the OTHER category reader
    /// (<see cref="OperandClass.OperandCategory"/>), which is total and declares itself the single definition, so a
    /// shape added there is seen here. A second switch (literal / ref-mod / field arms, plus a STRING-ONLY arm for a function
    /// result) answers null for every shape it does not carry, which <see cref="ForComparison"/> reads as the ALPHANUMERIC
    /// arm. That is harmless for a RELATION (a numeric operand against an alphanumeric one IS an alphanumeric comparison,
    /// §2023:8.8.4.2.5, and two numeric operands never reach the string branch) and NOT harmless for the question a BINDER
    /// asks of a THROUGH range, where §2023:14.7.8's GR1 / GR2 split IS the range's class: an arithmetic-expression-ended
    /// range (numeric by §2023:8.8.1.1) would answer ALPHANUMERIC, so <c>EVALUATE N WHEN A + 1 THRU B + 2 IN AL</c> would
    /// sail past SR3 and be evaluated as a STRING range.</para>
    /// <para>⛔ ONE ARM IS THIS READER'S OWN, AND IT IS THE CLASS: a comparison is collated by
    /// CLASS — §2023:8.8.4.2.9 compares "an operand of class national" under "the current national program collating
    /// sequence" — and Table 2 (§2023:8.5.2.1) puts a numeric-edited item "if usage is national" in class NATIONAL
    /// while its category stays numeric-edited, which the shared category reader keeps answering for the
    /// category-worded rules. So that one operand answers National here; before, two <c>PIC Z9 USAGE NATIONAL</c>
    /// items were compared under the ALPHANUMERIC program collating sequence.</para></summary>
    public static PicCategory? OperandCategory(Bound.BoundOperand o) =>
        OperandClass.OperandCategory(o) is var category
            && category is PicCategory.NumericEdited
            && OperandClass.ClassOf(o) is Table2Class.NumericEditedNational
            ? PicCategory.National
            : category;

    /// <summary>⛔ THE §2023:14.7.8 CLASS OF A THROUGH RANGE, asked of BOTH ends at once and written down ONCE for the
    /// two clauses that print the phrase — "This specification applies to THROUGH phrases specified in the VALUE
    /// clause and the EVALUATE statement" (§2023:14.7.8 opening sentence), so one sentence governs both and one
    /// function answers for both.
    /// <para>The pair has ONE class to have: §2023:14.9.13.3 SR4 — "The two operands in a range-expression shall be of
    /// the same class and shall not be of class boolean, message-tag, object, or pointer" — and the same-class
    /// rule is §2023:13.18.63.3's in the VALUE clause, where both ends are literals of the conditional variable's own
    /// category. Asking <see cref="ForComparison"/> over both ends rather than classifying one of them is the
    /// rule: a comparison class is a property of the PAIR.</para></summary>
    public static CollatingClass ThroughRangeClass(Bound.BoundOperand low, Bound.BoundOperand high) =>
        ForComparison(OperandCategory(low), OperandCategory(high));

    /// <summary>⛔ WHICH OF §2023:14.7.8'S TWO RULES GOVERNS A THROUGH RANGE, in ONE place for every site that asks —
    /// true when the range is §2023:14.7.8 GR2's ("When the range of values is defined by alphanumeric or national
    /// literals, the range of values depends on the collating sequence used for evaluation of the range"), false
    /// when it is GR1's ("When the range of values is defined by numeric literals, the range of values
    /// includes literal-1, literal-2, and all algebraic values between literal-1 and literal-2" — algebraic, no
    /// sequence, and NO exception condition).
    /// <para>⛔ THE ANSWER IS THE RANGE'S CLASS, NOT ITS OPERANDS' WRITTEN FORM. GR2 names
    /// "literal-1"/"literal-2" because §2023:14.7.8 introduces the phrase with "A THROUGH phrase specifies a range of
    /// values, literal-1 through literal-2"; EVALUATE's range-expression has no literal-1 or literal-2 at all
    /// (§2023:14.9.13.2 prints literal-3/identifier-3/arithmetic-expression-3 THROUGH literal-4/identifier-4/
    /// arithmetic-expression-4), and §2023:14.9.13.3 SR3 — a rule about THIS phrase — says "the literals <b>or
    /// identifiers</b> specified in the THROUGH phrase are of class alphabetic, alphanumeric, or national".
    /// Reading GR2's "literals" as a restriction on the OPERAND FORM would therefore make the whole of GR2
    /// — its collating sequence, its IN alphabet-name sentence and its exception alike — inapplicable to every
    /// EVALUATE range, which is not a reading anything in the standard supports and is not the reading the
    /// alphabet arm of this compiler already takes.</para>
    /// <para>THREE CALLERS, ONE RULE: the EVALUATE range's EC gate, the level-88 VALUE range's EC gate, and
    /// <c>SpecialNamesBinder.TryResolveRangeAlphabet</c>'s §2023:14.9.13.3 SR3 / §2023:13.18.63.3 SR31 screen. Before this they
    /// were three separately-written tests and two of them disagreed — the EVALUATE gate demanded a
    /// string-LITERAL pair while the level-88 gate asked the class, so <c>88 X VALUE "M" THRU "A"</c> raised
    /// EC-RANGE-INVALID and <c>EVALUATE X WHEN WS-M THRU WS-A</c> over the identical values raised nothing
    /// (measured on 861b6387).</para></summary>
    public static bool IsCollatedThroughRange(CollatingClass rangeClass) =>
        rangeClass is CollatingClass.Alphanumeric or CollatingClass.National;

    /// <summary>The SORT/MERGE KEY class of an operand described by <paramref name="operandPic"/> — which shall be
    /// the item's OPERAND picture (<c>DataItem.OperandPic</c>: its own PICTURE for an elementary item, the
    /// §2023:13.18.29.4 GR1b/GR2b as-if PICTURE for a bit / national group), never <c>Pic</c> guarded by
    /// <c>IsGroup</c>. A null picture is an ordinary (alphanumeric) group — §2023:8.8.4.2.1 "For comparison, an
    /// alphanumeric group item shall be treated as an elementary alphanumeric data item".</summary>
    public static CollatingClass Of(PicInfo? operandPic) => Of(operandPic?.Category);

    /// <summary>The SORT/MERGE KEY class keyed directly on a category. ⛔ NOT the comparison-class rule: a relation
    /// condition has TWO operands and its rule is chosen from BOTH — call <see cref="ForComparison"/> there.
    /// §2023:14.9.40.4 GR5 / §2023:14.9.24.4 GR5 name a sequence for keys of class alphabetic/alphanumeric and for keys of
    /// class national only, so a numeric key answers <see cref="CollatingClass.Numeric"/> = no sequence.</summary>
    public static CollatingClass Of(PicCategory? category) => category switch
    {
        PicCategory.National => CollatingClass.National,
        PicCategory.Boolean => CollatingClass.Boolean,
        PicCategory.Numeric => CollatingClass.Numeric,
        _ => CollatingClass.Alphanumeric,
    };

    /// <summary>⛔ THE COMPARISON-CLASS RULE, written down ONCE: which of ISO §2023:8.8.4.2's per-class comparison
    /// clauses a relation condition selects, given the categories of BOTH operands (null = an ordinary alphanumeric
    /// group or a category-less operand). Every relation-condition surface — the direct relation, the figurative
    /// relation, the level-88 membership test and the EVALUATE THRU range — asks THIS, so none of them can decide
    /// half a comparison from one operand.
    /// <para>Both arguments shall be OPERAND categories (<c>DataItem.OperandPic</c>'s, so a bit / national GROUP
    /// answers as the elementary item §2023:13.18.29.4 GR1b/GR2b makes it); a figurative constant has no category of its
    /// own and takes its context's (§2023:8.3.3.6.4 GR1).</para>
    /// <para>The categories §2023:8.8.4.2.14/.15/.16 govern — message-tag, object and pointer — never reach here: those
    /// relations are reference-IDENTITY comparisons with no sequence of any kind, and the relation renderer returns
    /// them before any category is classified (pinned by <c>CollatingComparisonClassDriftTests</c>).</para></summary>
    /// <param name="left">The subject operand's category (§2023:8.8.4.2.1 — "The first operand is called the subject").</param>
    /// <param name="right">The object operand's category. The rule is symmetric; both orders answer alike.</param>
    public static CollatingClass ForComparison(PicCategory? left, PicCategory? right)
    {
        // §2023:8.8.4.2.8 — a boolean comparison is "a comparison of their boolean value, regardless of their usage":
        // NO sequence, and the shorter operand is boolean-zero extended. §2023:8.8.4.2.1 GR4 defines the comparison
        // only for TWO class-boolean operands and a class mix is bind-rejected (COBOL0844), so either side
        // answering boolean settles it. First, because an alphanumeric weight table that reorders '0' and '1'
        // would otherwise invert a boolean test over the D-B1 character substrate.
        if (left is PicCategory.Boolean || right is PicCategory.Boolean) return CollatingClass.Boolean;
        // §2023:8.8.4.2.9 — a national comparison is made "with respect to the collating sequence of characters
        // specified for the current national program collating sequence". BOTH mixed forms land here: §2023:8.8.4.2.6
        // converts a class-alphanumeric operand to national and then compares "by the rules for comparison of two
        // operands of class national", and §2023:8.8.4.2.5 moves a numeric integer operand to an item "of the same
        // class and usage as the alphanumeric or national operand". So one national operand makes the comparison
        // national (§2023:8.8.4.2.1 items 5, 6 and 7).
        if (left is PicCategory.National || right is PicCategory.National) return CollatingClass.National;
        // §2023:8.8.4.2.4 — ONLY when BOTH operands are class numeric is the comparison algebraic ("a comparison is
        // made with respect to the algebraic value of the operands regardless of the manner in which their usage
        // is described") and therefore sequence-free. ⛔ ONE numeric operand does NOT make a numeric comparison:
        // that is §2023:8.8.4.2.5's case and it falls through to the alphanumeric arm below.
        if (left is PicCategory.Numeric && right is PicCategory.Numeric) return CollatingClass.Numeric;
        // §2023:8.8.4.2.7 — everything else is an alphanumeric comparison, "made with respect to the collating sequence
        // of characters specified for the current alphanumeric program collating sequence": two alphanumeric
        // operands (§2023:8.8.4.2.1 GR3), the §2023:8.8.4.2.1 normalizations (an alphanumeric GROUP and a class
        // alphabetic operand are "treated as" elementary alphanumeric — a null category is that group), the edited
        // categories (§2023:8.8.4.2.1 NOTE — "All comparisons involving numeric-edited data items are alphanumeric or
        // national comparisons"), and §2023:8.8.4.2.5's numeric integer against an alphanumeric operand, which is
        // "treated as though it were moved … to an elementary data item … of the same class and usage as the
        // alphanumeric … operand" and then compared "by the rules for comparison of that alphanumeric … item".
        return CollatingClass.Alphanumeric;
    }
}
