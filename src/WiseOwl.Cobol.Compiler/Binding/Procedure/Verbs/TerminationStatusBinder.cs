// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>The termination status of STOP RUN and GOBACK: the WITH ... STATUS phrase's operand and its screens
/// (§2023:14.9.42.3 for STOP, §2023:14.9.18.3 for GOBACK) and the GOBACK RETURNING extension's implicit status. Its askers are
/// the STOP statement and the GOBACK statement; the members read only <c>ctx</c>, <c>host</c> and each other.</summary>
internal sealed class TerminationStatusBinder(BinderContext ctx, StatementBinder host)
{
    /// <summary>Decode a shared <c>statusPhrase</c> (<c>WITH? (ERROR|NORMAL) STATUS? sendingOperand?</c>,
    /// ISO §2023:14.9.42.2 / §2023:14.9.18.2) into a <see cref="TerminationStatus"/>, or null when the phrase is absent. The
    /// ERROR/NORMAL keyword is mandatory when the phrase is present; the STATUS value operand is optional.
    /// Shared by STOP RUN and GOBACK — ONE method, so the two verbs cannot acquire different rules (verified, not
    /// assumed: CallBinder's GOBACK arm is this method's only other caller).
    ///
    /// <para>⛔ THE POSITION IS NOT AN ARITHMETIC EXPRESSION, and binding it as one rejected legal COBOL.
    /// The general format §2023:14.9.42.2 writes the operand <c>{identifier-1 | literal-1}</c>, not
    /// <c>arithmetic-expression-1</c>, so §2023:8.8.1.1 never governed it — and both arms went through
    /// <c>host.Expr.BindExpr</c>. Measured on 02c72682: <c>STOP RUN WITH ERROR STATUS "ABEND"</c> AND
    /// <c>STOP RUN WITH ERROR STATUS WS-CODE</c> with <c>WS-CODE PIC X(3)</c> each drew COBOL0844 citing
    /// §2023:8.8.1.1, while THIS METHOD'S OWN DOC COMMENT already said the position takes "an integer literal or a
    /// display/national/integer data item" — the code rejected two of the three shapes its documentation
    /// promised. This is the <c>BindByValueExpr</c> / COBOL1628 shape exactly: a rule enforced at a site that
    /// could not know its own context, quoting the wrong clause at the programmer.</para>
    ///
    /// <para><b>The position's OWN rules, now enforced</b> (§2023:14.9.42.3 for STOP, the identical §2023:14.9.18.3 SR6–SR8
    /// for GOBACK), each cite.py-checked:
    /// <list type="bullet">
    ///   <item>SR2/SR6 — "Identifier-1 shall reference an integer data item or a data item with usage display or
    ///         usage national" (§2023:14.9.18.3 SR6 is the same rule word for word, over <b>identifier-2</b> — GOBACK's
    ///         identifier-1 is the RAISING object; cite.py --check fails on the identifier-1 spelling there, so do
    ///         not propagate it). Excluded: a BIT group and a usage-BIT item, an index data item, a pointer, an
    ///         object reference and a non-integer COMP/BINARY item. ADMITTED: a <c>PIC X(3)</c> DISPLAY item, a
    ///         GROUP-USAGE NATIONAL group (§2023:13.18.29.4 GR2b), an ALPHANUMERIC group (§2023:8.5.2.1 — "An alphanumeric
    ///         group item is treated as though it had a usage of display"), and a
    ///         REFERENCE-MODIFIED display/national operand (§2023:8.4.3.3.4 GR6 preserves usage) — the last three are
    ///         admitted, not over-rejected.</item>
    ///   <item>SR3/SR7 — "If literal-1 is numeric, it shall be an integer". The CONDITIONAL is what makes the
    ///         non-numeric form conforming: a rule that has to say "if it is numeric" presupposes that it may
    ///         not be.</item>
    ///   <item>SR4/SR8 — "Literal-1 shall not be a zero-length literal" (previously unenforced at both verbs).</item>
    /// </list></para>
    ///
    /// <para>GR5 leaves the VALUE constraint implementor-defined and <c>docs/CONFORMANCE.md</c> item 192 already
    /// published this compiler's determination — "the integer value of literal-1 / identifier-1 (truncated toward
    /// zero) becomes the exit code; a non-integer display/national operand is interpreted numerically" — so the
    /// mapping here is not a new decision, it is the published one finally implemented. The renderer already had
    /// it: <c>NumericRenderer.ReadOf</c> decodes an alphanumeric/national place through
    /// <c>CobolNum.FromAlphanumeric</c>, and <c>Visit(BoundStringLiteral)</c> does the same for a literal.</para></summary>
    internal TerminationStatus? BindTerminationStatus(Core.StatusPhraseContext? sp)
    {
        if (sp is null) return null;
        return new TerminationStatus(sp.ERROR() is not null, StatusOperand(sp));
    }

    /// <summary>⛔ <c>GOBACK RETURNING x</c> in a program whose PROCEDURE DIVISION header names NO RETURNING item:
    /// the accepted extension (<c>goback-returning</c>; GnuCOBOL and Micro Focus) then has no
    /// activation-result item to move into (ISO §2023:14.9.18.4 GR2 is conditioned on the HEADER'S RETURNING phrase), and
    /// its vendor meaning is the main-program exit status — GnuCOBOL moves <c>x</c> to RETURN-CODE, which the
    /// process reports. The same value is exactly what GR10 hands the operating system for a status phrase's
    /// identifier-2, so the source becomes an implicit <c>WITH NORMAL STATUS x</c>: the SAME termination-status node
    /// and rendering (<c>NumericRenderer.ExitStatus</c>, DOC-A.1-192's mapping) that <see cref="BindTerminationStatus"/>
    /// yields. A called program has no result to hand over and a status is inert there (GR2), so the emit's
    /// <c>!__asCalled</c> guard makes it a no-op, as for the written phrase.
    /// <para>⛔ THE OPERAND IS SCREENED AS THE MOVE SENDER IT IS, NOT AS A STATUS-PHRASE OPERAND.
    /// The user wrote no status phrase, so §2023:14.9.18.3 SR6's "integer data item or … usage display or usage national"
    /// is no rule of this statement (it governs identifier-2 of the WITH … STATUS phrase; the first cut applied it
    /// here and refused a COMP-3 item with decimals under a clause the program does not contain), and the SAME
    /// operand is accepted when the header names a RETURNING item, where the extension is "move x to that item"
    /// (<see cref="ImplicitMovePhrase.GobackReturning"/>). The operand is therefore asked what that MOVE would ask
    /// of it, through the SAME entry the written MOVE's screens use: <see cref="MoveBinder.ScreenImplicitMoveToPosition"/>
    /// over the exit status's position, an elementary integer — §2023:14.9.25.3 SR1 (an index, message-tag, object or
    /// pointer operand is COBOL0809) and the whole validity chain, SR2 and SR6–SR10, whose Table 16 refuses a
    /// boolean sender to a numeric receiver as COBOL0819 exactly as the header arm does,
    /// never a hand-composed subset of that question. Any other operand
    /// renders through <c>NumericRenderer.ExitStatus</c>, so a scaled or floating one is accepted as GnuCOBOL
    /// accepts it. §2023:14.9.18.4 GR10 only says the contents are passed to the operating system, with constraints
    /// the implementor defines; the truncation toward zero is that determination, docs/CONFORMANCE.md item 192,
    /// not an ISO rule.</para></summary>
    internal TerminationStatus ReturningAsStatus(Place source)
    {
        // The source is a resolved PLACE, so an index-name (a computed operand, refused by ResolveSending) never
        // reaches here; an index DATA item, a pointer and an object reference are refused by SR1's class screen.
        var operand = new BoundFieldOperand(source);
        host.Move.ScreenImplicitMoveToPosition(operand, new Table16Operand(PicCategory.Numeric),
            "the program's exit status", ImplicitMovePhrase.GobackReturning);
        return new TerminationStatus(false, operand);
    }

    /// <summary>The STATUS phrase's <c>{identifier-1 | literal-1}</c> operand, bound as the position's own operand
    /// and screened by the position's own syntax rules — the <c>CountOperand</c> pattern (PERFORM … TIMES), which
    /// is the model this copies rather than adding a fifth <c>OperandContext</c> member: the slot does not admit
    /// an arithmetic EXPRESSION at all, so routing it through the expression spine would repeat the very category
    /// error of rejecting a legal STATUS literal.</summary>
    private BoundOperand? StatusOperand(Core.StatusPhraseContext sp)
    {
        if (sp.sendingOperand() is not { } written) return null;   // WITH ERROR / NORMAL, no STATUS value — GR2/GR3's implementor indication
        using var statusAt = ctx.Edition.At(written);   // the operand's own position, not the statement's
        string text = WrittenSource.Of(written);
        var op = host.SendingId.Bind(written, "the STOP RUN / GOBACK status operand");
        // §2023:13.18.38.3 SR7 — the STATUS phrase is NOT one of the five contexts that may reference an
        // index-name (a subscript, PERFORM/SEARCH VARYING, SET, a relation condition).
        if (host.Expr.ScreenIndexNameOperand(op, text, "the STOP RUN / GOBACK status operand"))
            return BoundFailure.Refused<BoundOperandError>(ctx.Edition, $"index-name '{text}' in a termination-status phrase");
        return ScreenStatusOperand(op, text);
    }

    /// <summary>⛔ THE POSITION'S SCREEN, KEYED ON THE BOUND SHAPE — never on which parse arm produced it.
    /// Asking SR3/SR4 of the operand written as a literal and SR2 of the one written as an identifier
    /// would be wrong on BOTH sides of the general format: §2023:13.10.4 GR1 makes a
    /// constant-name's effect "as if literal-1 … were written where constant-name-1 is written", so
    /// <c>78 K VALUE 1.5.</c> + <c>STATUS K</c> arrives on the dataReference arm AS a numeric literal and would skip
    /// SR3 entirely (compiling clean and exiting 1); and §2023:12.3.7.4 GR11 makes a symbolic-character
    /// reference a figurative constant, likewise on the dataReference arm. One screen over the shapes the ONE
    /// §2023:8.3.3 literal→operand mapping and <c>FieldOperand</c> can produce is what keeps the next literal form
    /// from finding a hole — the identifier arm has a completeness structure (<see cref="AdmittedStatusItem"/>),
    /// and two ad-hoc <c>is</c> patterns over a six-shape literal mapping would be an asymmetry that generates
    /// defects.
    /// <para>⛔ WHAT IS *NOT* SCREENED IS THE POINT. §2023:8.3.3.6.3 SR1 admits a figurative constant "whenever
    /// 'literal' appears in a format", narrowed only (a) where "the literal is restricted to a numeric literal"
    /// — §2023:14.9.42.3 SR3's CONDITIONAL "if literal-1 is numeric" is the proof that it is not — and (b) where a
    /// syntax rule prohibits it; SR2/SR3/SR4 prohibit nothing about class. §2023:8.3.3.6.4 GR3 NOTE 2 names the STOP
    /// statement BY NAME and gives the figurative a length of one character there. So <c>STATUS SPACE</c>,
    /// <c>STATUS ALL "5"</c> and <c>STATUS B"01"</c> are CONFORMING source: the remedy is to RENDER them under
    /// the GR5 mapping docs/CONFORMANCE.md item 192 already publishes, not to add a sixth rejection arm — which
    /// would reject legal source, one literal form over. Left unrendered, each would compile clean and die at
    /// run time with NotImplementedCobolFeatureException.</para>
    /// <para>The one word the grammar carries here that is NOT a literal is <c>NULL</c>: §2023:8.3.3.6.2 lists no NULL
    /// format (it is a predefined address / object reference, §2023:8.4.3.10.1) and §2023:8.4.3.10.3 SR1 confines it to an
    /// INITIALIZE/SET sending operand, a prototype argument, and a pointer-or-object-reference relation
    /// condition — the status slot is none of those.</para></summary>
    private BoundOperand ScreenStatusOperand(BoundOperand op, string text)
    {
        switch (op)
        {
            // SR2/SR6 for a FUNCTION-IDENTIFIER, asked before the literal rules because a function folded to its value is still
            // identifier-1: the item it references is an integer one (an integer function, §2023:15.2 GR5) or of usage display or
            // national (an alphanumeric or a national function, GR1 and GR3). A numeric function that is no integer
            // function, an index function and a boolean one meet neither alternative.
            case var _ when IntrinsicArgumentRules.FunctionIsNotDisplayOrNational(op, out var category):
                if (category is PicCategory.Numeric && IntrinsicResultType.IsIntegerOperand(op)) break;
                StatusError($"the status operand '{text}' is a function-identifier of category {ItemCategory.CategoryName(category)}"
                    + (category is PicCategory.Numeric ? " whose function is not an integer function" : "")
                    + "; it shall reference an integer data item or a data item with usage display or usage national", "SR2", "SR6");
                break;
            // SR3/SR7 — a NUMERIC literal-1 shall be an integer. (A non-numeric literal-1 is unconstrained here;
            // SR4/SR8 bars only the zero-length one.)
            case BoundNumericLiteral { FunctionValue: false } num when !IsIntegerLiteralText(num.Text):
                StatusError($"the numeric status literal '{text}' shall be an integer", "SR3", "SR7");
                break;
            // SR4/SR8 — literal-1 shall not be a zero-length literal (alphanumeric, national or boolean alike).
            case BoundStringLiteral { Value.Length: 0 }:
                // COBOL-2002's STOP rules do not say it: the literal's own rule forbids a zero-length literal there.
                StatusError("the status literal shall not be a zero-length literal", "SR4", "SR8", rule2002: "§2002:8.3.1.2.1.2 SR1");
                break;
            // NULL never reaches here: the phrase is no §2023:8.4.3.10.3 SR1 context, so the ONE literal mapping refused
            // it (COBOL2576) and handed back a BoundOperandError.
            // SR2/SR6 — an integer data item, OR a data item with usage display or usage national.
            case BoundFieldOperand { Place: var place } when !AdmittedStatusItem(place):
            // …and an operand that references a temporary item without storage: an intrinsic function's value, a counter register, an
            // address-identifier.
            case BoundComputedOperand or BoundNumericLiteral { FunctionValue: true } or BoundAddressOperand when !AdmittedStatusValue(op):
                StatusError($"the status operand '{text}' shall reference an integer data item or a data "
                    + "item with usage display or usage national", "SR2", "SR6");
                break;
        }
        return op;
    }

    /// <summary>§2023:14.9.42.3 SR2 / §2023:14.9.18.3 SR6, read as written: an INTEGER data item, or a data item whose
    /// USAGE is DISPLAY or NATIONAL. An index data item, a pointer and an object reference have their own usages
    /// and are excluded by name.
    /// <para>⛔ THE USAGE ALTERNATIVE ASKS <see cref="ItemCategory.UsageOf"/>, THE ONE §2023:8.5.2.1 USAGE READER —
    /// never <see cref="DataItem.OperandPic"/> alone, and never <c>Pic</c> guarded by <c>IsGroup</c> (the
    /// spelling D20's own doc comment forbids by name, and which this screen must not use).
    /// §2023:13.18.29.3 SR3 implies USAGE NATIONAL for the subject of a GROUP-USAGE NATIONAL entry and §2023:13.18.29.4
    /// GR2 b makes such a group "treated as though it were an elementary data item of usage national … described
    /// with PICTURE N(m)" — so it IS "a data item with usage national" and SR2 admits it; §2023:8.5.2.1 says "An
    /// alphanumeric group item is treated as though it had a usage of display", so an ALPHANUMERIC group is a
    /// data item with usage display and SR2 admits it too. Asking <c>OperandPic</c> instead answers NULL for
    /// that group, so the screen would conclude "no usage at all" and reject — with a diagnostic quoting SR6 — the
    /// very shape SR6's second alternative names. The reader settles all
    /// group kinds with no hand-list: national admitted, BIT (usage bit) not, alphanumeric admitted, and a
    /// strongly-typed or variable-length group refused because §2023:3.11 excludes it from "alphanumeric group item"
    /// and the standard gives it no usage of its own.</para>
    /// <para>⛔ A REFERENCE-MODIFIED OPERAND IS ADMITTED ON ITS SUBJECT'S USAGE. §2023:8.4.3.3.3 SR5
    /// permits reference modification "anywhere an identifier referencing a data item of class alphanumeric,
    /// boolean, or national is permitted", and §2023:8.4.3.3.4 GR6 gives the unique data item "the same class,
    /// category, and usage as that defined for identifier-1" — the three lettered exceptions rewrite class and
    /// category only, never USAGE. So SR2's SECOND alternative decides a slice, and its FIRST cannot: GR6 c has
    /// already removed category numeric (<see cref="RefModPlace.Category"/>, THE ONE GR6 reader, records that no
    /// ref-mod result is ever category NUMERIC), so a slice of <c>PIC 9(5)</c> DISPLAY is admitted as a
    /// display item and not as an integer one. A slice of a usage-BIT item stays rejected; a slice of an
    /// ALPHANUMERIC group is admitted on that group's §2023:8.5.2.1 display usage, exactly as the whole group is.
    /// The former blanket <c>p is RefModPlace</c> rejected <c>STATUS WS-CODE(1:2)</c> with a diagnostic
    /// quoting the very rule that admits it.</para></summary>
    private static bool AdmittedStatusItem(Place p)
    {
        // ⛔ THE ONE §2023:8.5.2.1 USAGE READER — null is an item the standard gives no usage, which
        // meets neither alternative; it is NOT the same answer as "has no PICTURE".
        if (ItemCategory.UsageOf(p.Item) is not { } usage) return false;
        if (usage is Usage.Index) return false;   // §2023:8.5.2.1 Table 2 — class index, not a display/national item
        if (IntrinsicArgumentRules.ClassOfPlace(p) is CobolClass.Pointer or CobolClass.Object) return false;
        // §2023:8.4.3.3.4 GR6 — a slice keeps identifier-1's USAGE and loses category numeric (GR6 c), so only SR2's
        // usage alternative can admit it.
        if (p is RefModPlace) return usage is Usage.Display or Usage.National;
        // An INTEGER data item (any usage — BINARY, PACKED, COMP-5 …) is the first alternative. A group has no
        // operand PICTURE, so it can only ever reach the usage alternative below — which is where §2023:8.5.2.1 put it.
        // An integer BY VALUE, not by spelling: a P-scaled item (PIC 99P COMP, scale below 0) holds
        // an integer, the one question NumericLanes.IsIntegerByValue asks of a fixed-point description's scale.
        if (p.Item.OperandPic is { Category: PicCategory.Numeric, IsFloat: false } integer
            && NumericLanes.IsIntegerByValue(NumericLane.Scaled, integer.Scale)) return true;
        // …or a data item WITH USAGE DISPLAY OR NATIONAL, whatever its category (this is the alternative that
        // makes `WS-CODE PIC X(3)` legal, and the one the arithmetic funnel could not express).
        return usage is Usage.Display or Usage.National;
    }

    /// <summary>§2023:14.9.42.3 SR2 / §2023:14.9.18.3 SR6 of a temporary item that has no storage: an integer function's value or a counter
    /// register is an integer data item (the ONE integer classifier); an alphanumeric function has "an implicit usage display" and a national
    /// one "an implicit usage national" (§2023:15.2). A numeric function is neither: "A numeric function shall not be specified where an
    /// integer operand is required" (§2023:8.4.3.2.3 SR11), and §2023:15.2 gives it no usage. A boolean function's usage is bit, and an
    /// address-identifier is of class pointer.</summary>
    private static bool AdmittedStatusValue(BoundOperand value) =>
        IntrinsicResultType.IsIntegerOperand(value)
        || IntrinsicResultType.OperandCategory(value) is PicCategory.Alphanumeric or PicCategory.National;

    /// <summary>A numeric literal is an INTEGER when it carries no decimal separator and no exponent
    /// (§2023:8.3.3.3.2 / §2023:8.3.3.3 — the literal's written form decides; DECIMAL-POINT IS COMMA is normalized by
    /// <c>ExpressionBinder.CheckLiteral</c> before this, so only the dot form reaches here).</summary>
    private static bool IsIntegerLiteralText(string text) =>
        !text.Contains('.', StringComparison.Ordinal) && !text.Contains('E', StringComparison.Ordinal)
        && !text.Contains('e', StringComparison.Ordinal);

    /// <summary>Reports a refused status operand by the rule of the edition in force. The phrase is GOBACK's from COBOL-2023 on, so an
    /// earlier edition has the STOP statement's rule alone, <paramref name="rule2002"/> where COBOL-2002 states it elsewhere.</summary>
    private void StatusError(string what, string stopRule, string gobackRule, string? rule2002 = null)
    {
        string later = ctx.Edition.Edition.CiteRuleFrom2002(rule2002 ?? $"§2002:14.8.38.2 {stopRule}", $"§2023:14.9.42.3 {stopRule}", y2014: $"§2014:14.9.38.2 {stopRule}");
        ctx.Edition.Error(DiagnosticCatalog.TerminationStatusOperand,
            $"{what} ({later} for STOP RUN{ctx.Edition.Edition.Cite("", $"; §2023:14.9.18.3 {gobackRule} for GOBACK", y2002: "", y2014: "")})");
    }
}
