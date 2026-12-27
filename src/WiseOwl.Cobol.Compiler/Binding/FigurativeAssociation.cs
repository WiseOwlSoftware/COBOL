// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime.Values;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ISO §2023:8.3.3.6.3 SR3 (<i>"If the length of literal-1 is greater than one, it is not permitted to be associated
/// with a numeric or numeric-edited item"</i>) in one place, for every association a program can write. §2023:8.3.3.6.4 GR2's NOTE 1 names the associations: "the figurative constant is moved to it, compared with it, or
/// paired with it in a binary operation". The askers are therefore every asker of the MOVE rules, through
/// <see cref="GateSr5"/> (the written MOVE, every implicit FROM/INTO move, INITIALIZE REPLACING's hypothetical MOVE and a
/// BY CONTENT argument into a numeric-edited formal) and the one relation checkpoint (<c>RelationConditionRules.CheckRelationalOperands</c>, which IF, EVALUATE
/// pairings and ranges, PERFORM UNTIL and SEARCH WHEN all pass through). The third association, a binary
/// operation, cannot reach a numeric item: the boolean-expression binder refuses every non-boolean operand first
/// (COBOL1511).
/// <para>The VALUE clause is an association too: its subject is "the associated data item" of §2023:8.3.3.6.4 GR2 (§2002:8.3.1.2.5.3 GR2 b),
/// and §2002:13.16.61.2 SR8's NOTE speaks of "a literal associated with an alphanumeric-edited, numeric-edited, or
/// national-edited item". <c>ValueLiteralScreen.ValidateValueCategory</c>, which the literals of every VALUE format pass, asks
/// this rule for a numeric-edited subject; a numeric subject takes no ALL literal of any length (§2023:13.18.63.3 SR2,
/// COBOL1657).</para>
///
/// <para>This is not §2023:14.9.25.3 SR5. SR5's exception ("an ALL "literal" figurative constant (containing only
/// digits) … to an integer numeric item") carries no length qualifier, so <c>ALL "57"</c> is inside what SR5
/// permits; what bars it is this rule, which is not a MOVE rule at all and reaches a comparison exactly as it
/// reaches a move. The multi-character case is not carried by SR5's 2023 removal row, which would accept it at
/// 85/2002/2014 and name the wrong rule at 2023, and would screen no comparison at any
/// edition.</para>
///
/// <para>The edition edge, quoted: the association is an obsolete element of
/// ANSI X3.23-1985 (§1985:IV.4.2.2.2.3 SRL3.2, "an obsolete feature in Standard COBOL") and §2002:F.1 item 1 deletes
/// it with the rest of that list, as it does DATA RECORDS, VALUE OF and ALTER;
/// §2002:8.3.1.2.5.2 SR3 and §2014:8.3.1.2.5.2 SR3 print the 2023 rule word for word, so 2002, 2014 and 2023 agree; CCVS-85 carries the
/// '74 tests of the shape (NC105A MOVE-TEST-176..178) only as "DELETED BY FCCTS", consistent with the
/// designation, not a proof of it. Hence the registry row
/// <c>all-literal-multichar-numeric-removed-2002</c>: accepted at 85 with the §2023:8.3.3.6.4 GR2 repeat-and-truncate
/// value, COBOL0902 at 2002 and later (a warning under <c>--permissive</c>, the value preserved). The rejected
/// reading (an error at every edition, from the 2023 text alone) would reject a program the 1985 standard
/// admits.</para>
/// </summary>
public static class FigurativeAssociation
{
    /// <summary>True when <paramref name="operand"/> is the Format-6 <c>ALL literal-1</c> figurative with a
    /// literal-1 longer than one character: the sender shape SR3 names. (Format 7, <c>ALL symbolic-character</c>,
    /// is one character by definition and SR3 is a Format-6 rule.)</summary>
    public static bool IsMultiCharacterAll(BoundOperand operand) =>
        operand is BoundAllLiteral { Literal.Length: > 1 };

    /// <summary>Asks SR3 of one association: a multi-character ALL literal against a data item of category
    /// numeric or numeric-edited. Reports through the construct registry and returns true when SR3 decides the
    /// association (so the caller asks no other rule of the same pair, SR5 in the MOVE pass); false when SR3
    /// does not reach it.</summary>
    public static bool GateSr3(EditionInfo edition, IDiagnosticSink sink, BoundOperand figurative,
        PicCategory? associatedCategory, string where)
    {
        int length = figurative is BoundAllLiteral all ? all.Literal.Length : 0;
        return GateSr3(edition, sink, length, associatedCategory, where);
    }

    /// <summary>The same question for an ALL literal that is not a bound operand: the VALUE clause's, which the VALUE screen
    /// holds as text.</summary>
    /// <param name="edition">The edition in force, whose text has the rule or not.</param>
    /// <param name="sink">Where the finding is reported.</param>
    /// <param name="literalLength">The length of literal-1 in characters (zero when the operand is no ALL literal).</param>
    /// <param name="associatedCategory">The category of the data item the literal is associated with, null when there is
    /// none.</param>
    /// <param name="where">The statement or clause as the message names it.</param>
    public static bool GateSr3(EditionInfo edition, IDiagnosticSink sink, int literalLength,
        PicCategory? associatedCategory, string where)
    {
        if (literalLength <= 1
            || associatedCategory is not (PicCategory.Numeric or PicCategory.NumericEdited)) return false;
        ConstructRegistry.Check(edition, sink, Constructs.AllLiteralMulticharNumericRemoved2002,
            where);
        return true;
    }

    /// <summary>The source spelling §2023:14.9.25.3 SR5's closed list names ("SPACE, QUOTE, HIGH-VALUE, LOW-VALUE, ALL
    /// "literal", or ALL symbolic-character") for the members whose prohibition is an edition row, or null. SPACE is on
    /// SR5's list but not here: its prohibition holds at every edition and is the flat refusal
    /// <c>MoveValidity.FigurativeRefusal</c>.</summary>
    public static string? Sr5FigurativeText(BoundOperand source) => source switch
    {
        BoundFigurative { Kind: 'Q' } => "QUOTE",
        BoundFigurative { Kind: 'H' } => "HIGH-VALUE",
        BoundFigurative { Kind: 'L' } => "LOW-VALUE",
        BoundAllLiteral a => $"ALL \"{a.Literal}\"",
        _ => null,
    };

    /// <summary>What SR5 reads of a receiving data item: its category (numeric or numeric-edited) and whether it is an
    /// integer numeric item (the digit-only-ALL exception's receiver).</summary>
    public readonly record struct Sr5Receiver(PicCategory Category, bool Integer);

    /// <summary>Whether §2023:14.9.25.3 SR5 reaches <paramref name="item"/> as a receiver, and how: an elementary numeric or
    /// numeric-edited item. A group receiver is a conversion-free character copy, a non-numeric receiver is no SR5 case,
    /// and class index is SR1's, errored in the binder. Null when SR5 does not reach it. (A reference-modified receiver
    /// is a unique elementary ALPHANUMERIC item, §2023:8.4.3.3.4 GR5, so the caller that holds a place sets it aside.)</summary>
    public static Sr5Receiver? Sr5ReceiverOf(DataItem item)
    {
        if (item.IsGroup || item.Pic is not { } pic) return null;
        if (pic.Category is not (PicCategory.Numeric or PicCategory.NumericEdited)) return null;
        if (pic.Usage is Usage.Index) return null;
        return new Sr5Receiver(pic.Category, pic is { Category: PicCategory.Numeric, IsFloat: false, Scale: <= 0 });
    }

    /// <summary>§2023:14.9.25.3 SR5's four edition rows, in one place, for one (SR5-listed sender, numeric or
    /// numeric-edited receiver) pair, asked by every asker of the MOVE rules: the written MOVE
    /// and every implicit FROM/INTO move (<c>VersionConformancePass.GateMove</c>), INITIALIZE REPLACING's hypothetical MOVE
    /// (<c>VersionConformancePass.GateInitialize</c>, §2023:14.9.20.3 SR4), and a figurative argument BY CONTENT into the
    /// formal parameter §2023:14.8.2.3.3 rule 2 d) gives the MOVE rules (<c>ParameterConformance.GateFigurativeEdition</c>, CALL,
    /// INVOKE and a user-defined function alike). A fourth asker calls this body; the rows are never spelled elsewhere.
    /// <para>Which rule decides the pair is <see cref="MoveValidity.NumericRuleOf"/>'s answer, which the check of an argument at run time reads too. A row says what
    /// the edition and <c>--permissive</c> make of that rule.</para>
    /// <para>§2023:8.3.3.6.3 SR3 is asked first, and it is not a §2023:14.9.25.3 SR5 row: a multi-character
    /// <c>ALL literal</c> associated with a numeric or numeric-edited item is SR3's, whose edition edge (removed
    /// 2002) is not §2023:14.9.25.3 SR5's (removed 2023), §2023:14.9.25.3 SR5's digit-only exception has no length qualifier, so <c>ALL "57"</c>
    /// was never SR5's to refuse. When SR3 decides the pair no SR5 row is asked of it.</para></summary>
    /// <param name="edition">The edition in force, whose row decides the pair.</param>
    /// <param name="sink">Where the finding is reported.</param>
    /// <param name="source">The sending operand.</param>
    /// <param name="receiverCategory">Numeric or numeric-edited.</param>
    /// <param name="integerReceiver">The receiver is an integer numeric item: the digit-only ALL exception's.</param>
    /// <param name="where">How the diagnostic names the statement the programmer wrote.</param>
    public static void GateSr5(EditionInfo edition, IDiagnosticSink sink, BoundOperand source,
        PicCategory receiverCategory, bool integerReceiver, string where)
    {
        var receiver = receiverCategory is PicCategory.NumericEdited ? Table16Category.NumericEdited
            : integerReceiver ? Table16Category.NumericInteger : Table16Category.NumericNoninteger;
        switch (MoveValidity.NumericRuleOf(MoveTable16.FigurativeSenderOf(source), receiver))
        {
            case NumericFigurativeRule.MultiCharacterAll:
                GateSr3(edition, sink, source, receiverCategory, where);
                break;
            case NumericFigurativeRule.DigitsToInteger:
                // SR5's surviving exception: valid everywhere, obsolete at 2023 (0903; SR5 NOTE / Annex F.2).
                ConstructRegistry.Check(edition, sink, Constructs.MoveAllDigitIntegerObsolete2023, where);
                break;
            case NumericFigurativeRule.Alphanumeric:
                // The archaic and obsolete lists of 2002 and 2014 name numeric items alone (§2002:G.1 item 2; §2014:F.1 item 2, F.2 item 3);
                // 2023 prohibits the move to a numeric-edited item with the rest (§2023:14.9.25.3 SR5; §2023:E.2 item 1), so its row has the
                // removal edge and no earlier flag. QUOTE to a numeric item is obsolete in 2014 (Annex E.2 item 21) and removed in 2023; every other
                // shape (HIGH-VALUE, LOW-VALUE, an ALL literal) is removed in 2023 (Annex E.2 item 1).
                ConstructRegistry.Check(edition, sink, receiverCategory is PicCategory.NumericEdited ? Constructs.MoveFigurativeNumericEditedRemoved2023
                    : source is BoundFigurative { Kind: 'Q' } ? Constructs.MoveQuoteNumericObsolete2014
                    : Constructs.MoveAlphanumericFigurativeRemoved2023, where);
                break;
            case NumericFigurativeRule.Space or NumericFigurativeRule.None:
                break;   // SPACE is refused at every edition (MoveValidity.FigurativeRefusal), and ZERO is a numeric value here
        }
    }

    /// <summary>The one gate for §2023:8.3.3.6.3 SR1a's all half: "If the literal is restricted to a
    /// numeric literal, the only figurative constant permitted is ZERO (ZEROS, ZEROES) without the ALL phrase."
    /// The caller has established both facts, the position is numeric-restricted (the VALUE clause of a numeric
    /// subject, §2023:13.18.63.3 SR2; an arithmetic-expression operand, §2023:8.8.1.1) and the operand is ZERO written WITH
    /// the word ALL, and this reports it through the construct registry. The EDITION edge, quoted (VCR Table 7 row 7.28): accepted at 85, where ALL before a figurative word is redundant (§1985:IV.4.2.2.2.3 SRL3.3)
    /// and CCVS-85 writes <c>VALUE ALL ZEROS</c> on <c>PIC 999</c> (NC201A); COBOL0902 at 2002 and later (§2002:8.3.1.2.5.2 SR1a: "without the ALL phrase"), a
    /// warning under <c>--permissive</c>. Where it is admitted the operand is the figurative ZERO: the caller
    /// keeps the value zero either way, because a refused compile reaches no output.</summary>
    public static void GateAllZeroAsNumeric(EditionInfo edition, IDiagnosticSink sink, string where) =>
        ConstructRegistry.Check(edition, sink, Constructs.FigurativeAllZeroNumericRemoved2002, where);

    /// <summary>The gate as an arithmetic operand asks it (ISO §2023:8.8.1.1: "the figurative constant ZERO (ZEROS,
    /// ZEROES)"): the one wording of the diagnostic, so the expression binder's operand reading and the reference
    /// resolver's direct position walk (a subscript or reference-modifier bound written <c>ALL ZERO</c>) cannot word it two ways.</summary>
    /// <param name="edition">The edition in force.</param>
    /// <param name="sink">Where the finding is reported.</param>
    /// <param name="spelling">The operand as written (<c>ALL ZEROS</c>).</param>
    /// <param name="where">The position clause suffix, or empty.</param>
    public static void GateAllZeroAsArithmeticOperand(EditionInfo edition, IDiagnosticSink sink, string spelling,
        string where) =>
        GateAllZeroAsNumeric(edition, sink, $"figurative constant '{spelling}' as an arithmetic operand{where}");
}
