// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;
using WiseOwl.Cobol.Runtime;

/// <summary>ONE written position — a subscript of a subscript list, or a reference modifier's leftmost position or
/// length — as the PARSE gives it. <paramref name="Tokens"/> are its terminals, for the readers
/// whose syntax rules are about the written text (§2023:14.9.37.3 SR8/SR9's index-name subscript, §2023:13.10.3 SR3's
/// literal subscripts). <paramref name="Operand"/> is the node the position binds from: the subscript item's or
/// the modifier's <c>functionArgument</c>; null for <c>ALL</c> and for a piece of a written item the tree cannot
/// give a subscript reading (<see cref="WrittenListReader.SegmentsOf"/>), which the binder refuses by name.</summary>
internal sealed record PositionSegment(List<IToken> Tokens, Core.FunctionArgumentContext? Operand);

/// <summary>Which ORDINAL-POSITION rule a rendered segment is subject to. The two positions share one token
/// renderer and one integrality rule, and differ only in the Table 13 condition a non-integer value sets:
/// §2023:8.4.2.3.4 GR1b names EC-BOUND-SUBSCRIPT for a subscript, §2023:8.4.3.3.4 GR5)c) names EC-BOUND-REF-MOD for a
/// leftmost-position/length. Carried by parameter rather than a field — the renderer is
/// re-entrant through <see cref="RefModBinder.ReadRefMod(CobolParserCore.RefModPartContext)"/>, and ambient
/// state goes stale across a re-entrant descent (the ExpressionBinder OperandContext discipline).</summary>
internal enum SegmentPosition
{
    /// <summary>A subscript (ISO §2023:8.4.2.3.2 <c>arithmetic-expression-1</c>) — EC-BOUND-SUBSCRIPT.</summary>
    Subscript,

    /// <summary>A reference-modifier leftmost-position or length (§2023:8.4.3.3.3 SR4) — EC-BOUND-REF-MOD.</summary>
    RefMod,
}

/// <summary>
/// ⛔ <b>THE ORDINAL-POSITION BINDER</b> (DESIGN-architecture-review §8.3 (4)): one written position, a subscript
/// (§2023:8.4.2.3.2 <c>arithmetic-expression-1</c> or <c>index-name-1 [{+|-} integer-1]</c>) or a reference modifier's
/// leftmost position or length (§2023:8.4.3.3.3 SR4: both "shall be arithmetic expressions"), bound to its typed
/// <see cref="Position"/>. The two positions share one operand form and one integrality rule and differ only in the
/// exception condition a non-integer value sets (<see cref="SegmentPosition"/>), so both binders call this one:
/// <see cref="SubscriptBinder"/> for a subscript list, <see cref="RefModBinder"/> for a reference modifier.
/// <para>A position the direct walk cannot read (a function activation, a division, a scaled operand inside a compound) is
/// MATERIALIZED through the statement site (<see cref="IStatementSite.MaterializeSegment"/>, the D18 route)
/// into the one expression binder, so no position reaches code generation as C# text. Whether an item is
/// read directly is decided from its COBOL description alone (<see cref="HasDirectRead"/>); the carrier
/// the code generator then reads it through is the backend's own business.</para>
/// </summary>
internal sealed class PositionBinder(ReferenceResolver refs, DataBinder data)
{
    /// <summary>Bind one subscript / ref-mod position to its typed <see cref="Position"/>, or
    /// <see langword="null"/> if neither the direct walk nor the D18 materialization route can bind it (so the
    /// caller fails loud). The direct walk reads the PARSE NODE through the arithmetic grammar and keeps the shapes
    /// that map to an ordinal term by term — integer literals, the figurative ZERO (the integer 0), data-name / index-name references, <c>+ - *</c>,
    /// unary minus and written parentheses, i.e. the relative-subscript and simple-index forms. <b>EVERYTHING ELSE
    /// routes through <see cref="MaterializePosition"/></b>, which binds the same node through the ONE expression
    /// binder; the walk is an optimization over that route, never the arbiter of what is legal in the position.
    /// <para>⚠ THE WALK MUST NOT DECIDE LEGALITY BY OMISSION. A name the walk reads directly never reaches the binder, so
    /// nothing would apply §2023:8.8.1.1 to it and <c>T(XE)</c> with <c>XE PIC X(4)</c> would compile clean under STRICT.
    /// <see cref="ScreenPositionOperandClass"/> therefore asks the same classifier the binder would have asked, so the direct
    /// walk and the D18 route reach the same verdict rather than two different ones.</para>
    /// <para>⛔ THE WALK'S SCREENS ARE DEFERRED TO ITS COMMIT POINT. Its exits to D18 are
    /// ORDER-DEPENDENT — a later operand with no direct form (<c>**</c>), an unresolvable name, or a scaled operand in
    /// a compound abandons the walk AFTER an earlier name was already screened, and the D18 route then screens the
    /// same operand again through the expression binder. Measured: <c>MOVE E(XE ** 2) TO R</c> with <c>XE PIC X(4)</c>
    /// emitted COBOL0844 TWICE. So the screens are QUEUED and flushed only when the walk returns a position; every
    /// D18 reroute discards the queue, which makes the deduplication a property of the control flow.</para></summary>
    /// <param name="indexNames">§2023:8.4.2.3.3 SR4's collector — see
    /// <see cref="ResolveSubscriptName"/>.</param>
    /// <param name="deferred">Whether a null answer is a DEFERRAL, not a refusal: an operand of the position is itself a deferred shape
    /// (the statement site answered <see cref="SegmentValue.Unbuilt"/>), and the reference it is written in is deferred with it.</param>
    internal Position? BindPosition(PositionSegment seg, SegmentPosition position, out bool deferred, List<IndexUse>? indexNames = null)
    {
        deferred = false;
        var tokens = seg.Tokens;
        if (seg.Operand?.arithmeticExpression() is not { } expr)
            return MaterializePosition(seg, position, out deferred);
        // A QUOTIENT-bearing position routes to D18 UNCONDITIONALLY — the direct form would be C#
        // integer division over long reads, truncating where §2023:8.4.2.3.4 GR1b evaluates the exact result of the whole
        // expression and requires EC-BOUND-SUBSCRIPT on a non-integer (`E((W-A + W-B) / 2)` with the sum 7 silently
        // selected occurrence 3).
        if (tokens.Any(t => t.Type is Core.SLASH)) return MaterializePosition(seg, position, out deferred);
        // ⛔ A COMPOUND position (one carrying an arithmetic operator) whose operands include a SCALED item cannot be
        // read operand by operand, because §2023:8.4.2.3.4 GR1b tests the integrality of THE RESULT of the whole
        // expression, not of each operand: `W-E(W-P + W-Q)` with W-P = W-Q = 1.5 has the integral result 3.0 and is
        // a legal subscript, while de-scaling each operand first yields 1 + 1 = 2 AND raises the condition twice on
        // source that never violated it. Such a position routes to D18, which evaluates the expression at full
        // precision into the §2023:15.4 temp and applies the integrality rule exactly once — to the result. A SINGLE
        // scaled operand needs no such detour: it IS the result, so the direct read is equivalent and cheaper.
        bool compound = tokens.Any(t => t.Type is Core.PLUS or Core.MINUS or Core.STAR or Core.SLASH or Core.POWER);
        List<PendingScreen>? pending = null;
        bool functionChecked = false;
        if (Additive(expr.additiveExpression()) is not { } bound) return MaterializePosition(seg, position, out deferred);
        // ⛔ AN EXPRESSION THAT CAN PASS THE HOST'S long IS NOT A DIRECT SHAPE: §2023:8.4.2.3.4 GR1b takes the
        // subscript from "the evaluation of arithmetic-expression-1", and the typed walk renders + - * as C# long
        // arithmetic, so `A * B - C * D` over PIC 9(21) operands wrapped and selected another element. Decided at
        // compile time from the operands' digit bounds (Position.ExceedsLongArithmetic); the narrow common case
        // keeps the fast path, the rest is bound through the ONE expression binder, like every other shape the walk
        // cannot render.
        if (bound.ExceedsLongArithmetic) return MaterializePosition(seg, position, out deferred);
        if (pending is not null && !refs.Probing)   // R30 purity: a probe never diagnoses
            foreach (var ps in pending)
            {
                using var atOperand = data.Edition.At(ps.Written);
                if (ps.AllZero)
                    FigurativeAssociation.GateAllZeroAsArithmeticOperand(data.Edition.Edition, data.Edition.Sink, ps.Name, where: "");
                else if (ps.LinkageRef is { } linkageRef) refs.Names.ScreenLinkageReference(linkageRef, ps.Item!);
                else if (ps.Item is { } it) ScreenPositionOperandClass(it, ps.Name, position);
                else IndexNameInPositionError(ps.Name, position);
            }
        return bound;

        Position? Additive(Core.AdditiveExpressionContext a)
        {
            var mults = a.multiplicativeExpression();
            var ops = a.addOp();
            if (Multiplicative(mults[0]) is not { } acc) return null;
            for (int i = 0; i < ops.Length; i++)
            {
                if (Multiplicative(mults[i + 1]) is not { } right) return null;
                acc = new PositionBinary(acc, ops[i].MINUS() is null ? PositionOperator.Add : PositionOperator.Subtract, right);
            }
            return acc;
        }

        Position? Multiplicative(Core.MultiplicativeExpressionContext m)
        {
            var powers = m.powerExpression();
            if (Power(powers[0]) is not { } acc) return null;
            for (int i = 1; i < powers.Length; i++)
            {
                if (Power(powers[i]) is not { } right) return null;   // `/` never reaches here (above)
                acc = new PositionBinary(acc, PositionOperator.Multiply, right);
            }
            return acc;
        }

        // `**` has no direct form: the first operand is read, then the operator abandons the walk.
        Position? Power(Core.PowerExpressionContext p) =>
            Unary(p.unaryExpression(0)) is { } first && p.POWER().Length == 0 ? first : null;

        Position? Unary(Core.UnaryExpressionContext u)
        {
            if (u.addOp() is { } sign)
                return Unary(u.unaryExpression()) is { } operand
                    ? sign.MINUS() is null ? operand : new PositionNegate(operand) : null;
            return Primary(u.primaryExpression());
        }

        Position? Primary(Core.PrimaryExpressionContext p)
        {
            // GROUPING-PAREN-ONLY: primaryExpression's LPAREN is a written grouping parenthesis; a subscript list's
            // REF_ parens and a function's FNARG_ parens belong to dataReference / functionCall, which route to D18.
            if (p.LPAREN() is not null)
                return Additive(p.arithmeticExpression().additiveExpression()) is { } inner ? new PositionGroup(inner) : null;
            if (p.numericLiteral() is { } lit) return IntegerLiteral(lit);
            // ⛔ The figurative ZERO beside a ref-mod colon, an operator or a lone grouping pair (ZeroTokenRewriter) is the
            // INTEGER 0 (§2023:8.8.1.1 "the figurative constant ZERO"; §2023:8.3.3.6.4 GR4 — the zero format is the value 0 in a
            // numeric context), so it is a literal like `0` and meets every literal-only screen as one:
            // routed through D18 it became a §2023:15.4 temp read, and `T(ZERO:2)` over PIC X(4) escaped the §2023:8.4.3.3.4 GR5b
            // range screen that `T(0:2)` meets. ALL before it is §2023:8.3.3.6.2 Format 1's optional word, whose
            // §2023:8.3.3.6.3 SR1a edition edge is queued with the other screens (an abandoned walk must not report twice).
            if (p.ZERO_ARITH() is { } zero)
            {
                if (p.ALL() is not null)
                    (pending ??= []).Add(new PendingScreen(null, "ALL " + WiseOwl.Cobol.Frontend.Parsing.ZeroTokenRewriter.WrittenWord(zero.Symbol), p, AllZero: true));
                return new PositionConstant(0);
            }
            if (p.dataReference() is not { } dref || !WrittenListReader.IsNameToken(dref.Start)) return null;
            // A FUNCTION-BEARING position cannot be read term by term (the head word is a function name, not a
            // data-name), so the WHOLE position routes to D18. Asked once, at the first name, over the whole position.
            if (!functionChecked)
            {
                functionChecked = true;
                if (IsFunctionBearing(tokens)) return null;
            }
            // A reference carrying its own subscripts, reference modifier or object qualifier is not a bare name (a list
            // the declarations gave to the next subscript is none of its own: ReadWritten skips it).
            var written = ReferenceResolver.ReadWritten(dref);
            if (written.SubscriptGroup is not null || written.IsReferenceModified) return null;
            if (written.PropertyObject is not null) return null;
            // ⛔ AN UNRESOLVABLE NAME ROUTES TO D18 — IT IS NOT A VERDICT: the expression binder
            // reports a genuinely undefined name at the operand itself.
            if (ResolveSubscriptName(dref, written.Name, position,
                    ref pending, out bool scaled, (dref.Start, indexNames)) is not { } read)
                return null;
            // A scaled operand inside a compound position — evaluate the whole expression instead (above).
            return scaled && compound ? null : read;
        }
    }

    /// <summary>An integer literal (a sign before it is a unary operator of the expression, ISO §2023:8.3.3.3.2) as a
    /// <see cref="PositionConstant"/> — or, past the host's <c>long</c>, a <see cref="PositionWideConstant"/> that keeps
    /// the value; null for any other numeric literal (a decimal or floating-point literal — the D18
    /// route applies §2023:8.4.2.3.4 GR1b's integrality rule to it).</summary>
    private static Position? IntegerLiteral(Core.NumericLiteralContext lit)
    {
        var signed = lit.signedNumericLiteral();
        var core = signed.numericLiteralCore();
        if (core.ChildCount != 1 || core.Start.Type is not (Core.INTEGERLIT or Core.SIGNED_INTEGERLIT)) return null;
        if (HostPosition(core.Start.Text) is not { } constant) return null;
        return signed.MINUS() is null ? constant
            : constant is PositionWideConstant w ? new PositionWideConstant(-w.Value)
            : new PositionNegate(constant);
    }

    /// <summary>⛔ THE ONE integer-literal reader of a position at the position intakes' long
    /// width: a <see cref="PositionConstant"/>, or — for a literal past <c>long</c>, which saturates there and stays out
    /// of every range — a <see cref="PositionWideConstant"/> holding the literal's own value so a diagnostic can name it,
    /// saturated by sign at <see cref="Int128.MaxValue"/> past 38 digits (the standard's numeric literal
    /// maximum, and the 38-digit position temporary's capacity). Null when <paramref name="text"/> is not an integer.</summary>
    private static Position? HostPosition(string text) =>
        !WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.TryHostPosition(text, out long value, out bool saturated) ? null
        : saturated ? new PositionWideConstant(Int128.TryParse(text, System.Globalization.NumberStyles.AllowLeadingSign,
                System.Globalization.CultureInfo.InvariantCulture, out Int128 wide)
            ? wide : text[0] == '-' ? -Int128.MaxValue : Int128.MaxValue)
        : new PositionConstant(value);

    /// <summary>A screen the fast path OWES once it commits to rendering the segment — either the §2023:8.8.1.1 class
    /// screen over a resolved item (<see cref="ScreenPositionOperandClass"/>) or the §2023:13.18.38.3 SR7 index-name
    /// screen (<see cref="IndexNameInPositionError"/>, <c>Item</c> null). Queued rather than emitted so an exit
    /// to D18 later in the token loop cannot leave a diagnostic behind for the D18 route to duplicate — see
    /// <see cref="BindPosition"/>. The third kind (<paramref name="AllZero"/>, <c>Name</c> the operand as written) is the
    /// §2023:8.3.3.6.3 SR1a edition edge of a position written <c>ALL ZERO</c>. The fourth
    /// (<paramref name="LinkageRef"/>, the operand's own reference) is the §2023:13.7.3 SR4 linkage screen,
    /// which keeps <c>Item</c> the resolved item.</summary>
    private readonly record struct PendingScreen(DataItem? Item, string Name, Antlr4.Runtime.ParserRuleContext Written,
        bool AllZero = false, Core.DataReferenceContext? LinkageRef = null);

    /// <summary>True when this segment contains a FUNCTION-IDENTIFIER (ISO §2023:8.4.3.1.2 Format 1) and therefore
    /// belongs to the D18 materialization route rather than the direct position walk: either the explicit
    /// <c>FUNCTION</c> keyword, or the §2023:8.4.3.2.3 SR2 keyword-omitted form — a function-pointer data item, or a REPOSITORY-declared intrinsic or a
    /// user-function name, immediately followed by its parenthesis, that is NOT shadowed by a declared data item (any other declared item wins, exactly as in
    /// <c>IntrinsicBinder.KeywordOmittedFunction</c>; the two must not drift apart, which is why both ask the
    /// question the same way).</summary>
    private bool IsFunctionBearing(List<IToken> tokens)
    {
        for (int i = 0; i < tokens.Count; i++)
        {
            if (tokens[i].Type == Core.FUNCTION) return Activation(tokens[i]);
            if (!WrittenListReader.IsNameToken(tokens[i])) continue;
            string w = tokens[i].Text;
            // This arm detects the KEYWORD-OMITTED form `name(args)`, which by definition has no FUNCTION token
            // before the name — so its '(' is never retyped FNARG_LPAREN (the lexer's mark keys on exactly that
            // token): it is the reference paren REF_LPAREN the lexer gives every '(' after a name.
            // The explicit-keyword form is caught by the FUNCTION test above and never reaches here.
            if (i + 1 >= tokens.Count || tokens[i + 1].Type != Core.REF_LPAREN) continue;
            if (refs.Names.FunctionPointerNamed(tokens[i], report: false) is not null) return Activation(tokens[i]);
            if (data.Symbols.DeclaresDataName(w, data.ActiveScope)) continue;   // any other declared item wins
            // The REPOSITORY half is the ONE membership the declaration screen and KeywordOmittedFunction ask
            // (UserWordDeclarations.IsRepositoryIntrinsic — >>COBOL-WORDS and the edition window included).
            // An IDENTIFIER keeps its WRITTEN word (the lexer retypes only keyword-token words), so the directive is
            // applied to it once, here.
            if (data.Symbols.Prototypes.DeclaresFunctionPrototype(w)
                || data.Words.IsRepositoryIntrinsic(FunctionWord.OfWrittenWord(w, data.CobolWords)))
                return Activation(tokens[i]);
        }
        return false;

        // The function-identifier's head token IS an activation site (ISO §2023:7.3.14.4 GR4 b reads it back from
        // DataBindState.ActivationSites — the subscript has no FunctionCall parse node of its own). A clause's subscript is recorded where the
        // procedure phase reads it again (StatementBinder.BindClauseOccurrences); the data phase has no statement site and records nothing.
        bool Activation(IToken head)
        {
            if (refs.Site is not null) data.State.ActivationSites.Add(head);
            return true;
        }
    }

    /// <summary>The D18 route: materialize ANY position the direct walk cannot
    /// read into the §2023:15.4 temporary, and read the position as that temp's ordinary position read. The position's
    /// PARSE NODE — its <c>arithmeticExpression</c> — is handed to the statement site (<see cref="IStatementSite.MaterializeSegment"/>), which
    /// binds it through the ONE expression binder (the node is bound where the grammar parsed it, with no
    /// verbatim-text re-parse through an isolated fragment rule).
    /// <para>⛔ IT IS DELIBERATELY NOT GATED ON A TOKEN LIST. The ARITHMETIC-EXPRESSION GRAMMAR decides
    /// admissibility: a position that did not parse as an arithmetic expression — the word ALL outside §2023:8.4.2.3.3
    /// SR6's two contexts, a nonnumeric literal, a piece of an item the declarations cut that has no subscript
    /// reading (<see cref="WrittenListReader.SegmentsOf"/>) — is refused here by name (COBOL2363) and never reaches
    /// the statement site. That is what lets a function-identifier, <c>**</c>, a decimal literal and every
    /// future arithmetic form share ONE route with no per-token edit.</para>
    /// <para>An expression of numeric literals alone is read by <see cref="LiteralExpressionReader"/> instead when every arithmetic mode
    /// computes the same integer for it, and otherwise keeps what it is written with beside the temporary's read
    /// (<see cref="PositionLiteralExpression"/>).</para>
    /// <para>Null when there is no site (a data-division resolver, which no statement owns) or the site refuses or defers
    /// the position — in every such case the caller's loud posture stands; <paramref name="deferred"/> says that
    /// its null is a deferral, not a refusal.</para></summary>
    private Position? MaterializePosition(PositionSegment seg, SegmentPosition position, out bool deferred)
    {
        deferred = false;
        // R30 PURITY: a probe must not BIND the position — the site registers a §2023:15.4 pre-op and a
        // function-bearing position would activate TWICE (once per probe+commit). The probe's Place is discarded
        // after its Item is read, so the dummy occurrence is never emitted.
        if (refs.Probing) return new PositionConstant(1);
        // ⛔ AN EXPRESSION OF NUMERIC LITERALS ALONE HAS A VALUE NOW, and the rules of a bit data item's position ask what it is written
        // with (Position.LiteralOperands): it is read here, before the temporary, with or without a statement to hold one.
        var literals = seg.Operand?.arithmeticExpression() is { } written ? LiteralExpressionReader.Read(written, data) : null;
        if (literals is { Integer: { } integer, EveryModeAgrees: true } known)
        {
            if (refs.Site is not null)
                foreach (var name in known.ConstantNames) data.State.ResolvedOperands.RecordConstant(name);
            return new PositionLiteralExpression(new PositionConstant(integer), known.Operands, integer, known.IsPositiveInteger);
        }
        var tokens = seg.Tokens;
        if (refs.Site is not { } site || tokens.Count == 0) return null;
        // A reference the declarations cut is read without its list by every reader (ReadWritten), so a
        // position the walk cannot read binds through the expression binder like any other.
        if (seg.Operand?.arithmeticExpression() is not { } expr)
        {
            // ⛔ A POSITION THAT IS NOT AN ARITHMETIC EXPRESSION IS NOT A SUBSCRIPT. §2023:8.4.2.3.2 writes a
            // subscript as ALL, arithmetic-expression-1, or index-name-1 [{+|-} integer-1] (the last is read directly
            // and never arrives here), and §2023:8.4.3.3.3 SR4 makes both reference-modifier bounds arithmetic expressions.
            // What did not parse as one is the word ALL outside the two places §2023:8.4.2.3.3 SR6 admits it (an
            // intrinsic-function argument or a SORT table's rightmost subscript, neither of which resolves through
            // here), or not a subscript at all (`E("A")`). It is reported here as COBOL2363, so the caller never binds a
            // run-time NotImplemented that would abort the run unit.
            string text = tokens[0].InputStream is { } stream
                ? stream.GetText(new Antlr4.Runtime.Misc.Interval(tokens[0].StartIndex, tokens[^1].StopIndex))
                : string.Join(" ", tokens.Select(t => t.Text));
            data.Edition.Error(DiagnosticCatalog.NotASubscript, IllegalPositionMessage(text.Trim(), position, data.Edition.Edition));
            return null;
        }
        var value = site.MaterializeSegment(expr, position, tokens[0].Line);
        deferred = value.Unbuilt;
        if (value.Temp is not { } temp || PositionRead(temp, position) is not { } read) return null;
        return literals is { } of ? new PositionLiteralExpression(read, of.Operands, of.Integer, of.IsPositiveInteger) : read;
    }

    /// <summary>The COBOL2363 text for a position that is not an arithmetic expression — the
    /// word ALL in a subscript names §2023:8.4.2.3.3 SR6's two contexts; anything else names the position's own rule.</summary>
    private static string IllegalPositionMessage(string segment, SegmentPosition position, EditionInfo edition) =>
        position == SegmentPosition.RefMod
            ? $"'{segment}' is written as a reference-modification bound, but a leftmost-position and a length shall "
              + $"be arithmetic expressions ({edition.CiteRuleByChain("§2023:8.4.3.3.3 SR4",
                  y2002: "§2002:8.4.2.3.2 SR4",
                  y2014: "§2014:8.4.2.3.2 SR4")})."
        : CobolNames.Same(segment, "ALL")
            ? "the subscript ALL is written where it is not permitted: "
              + edition.CiteRule(
                  "§1985:IV.4.3.8.2.3 SR7 — \"The subscript ALL may be used only\" when the subscripted identifier is used as a "
                  + "function argument. Write the occurrence you mean.",
                  AllSubscriptRule2023,
                  y2002: "§2002:8.4.1.2.2 SR6 — \"The subscript ALL may be used only\" when the subscripted identifier is an intrinsic "
                      + "function argument, or to identify the table in the table format of the SORT statement. Write the occurrence you mean.",
                  y2014: "§2014:8.4.1.2.2 SR6 — \"The subscript ALL may be used only\" when the subscripted identifier is an intrinsic "
                      + "function argument, or as the rightmost or only subscript of a table in the table format of a SORT statement. "
                      + "Write the occurrence you mean.")
        : $"'{segment}' is written as a subscript, but a subscript is "
          + edition.Cite("ALL, an integer, a data-name or an index-name, the last two optionally followed by + or - and an integer (§1985:IV.4.3.8.2.2).",
              "ALL, an arithmetic expression, or an index-name optionally followed by + or - and an integer (ISO §2023:8.4.2.3.2).",
              y2002: "ALL, an arithmetic expression, or an index-name optionally followed by + or - and an integer (ISO §2002:8.4.1.2.1).",
              y2014: "ALL, an arithmetic expression, or an index-name optionally followed by + or - and an integer (ISO §2014:8.4.1.2.1).");

    /// <summary>§2023:8.4.2.3.3 SR6 as the 2002 and later editions word the places the subscript ALL is admitted.</summary>
    private const string AllSubscriptRule2023 =
        "§2023:8.4.2.3.3 SR6 — \"The subscript ALL may be used only\" when the subscripted identifier is an intrinsic function "
        + "argument, or as the rightmost or only subscript of a table in the table format of a SORT statement. Write the occurrence you mean.";

    /// <summary>A subscript data-name → its C# read expression: an INDEXED BY index-name (a <c>long</c> field), or
    /// a (possibly OF/IN-qualified, ISO §2023:8.4.2.3.2) numeric data item read; <see langword="null"/> if unresolvable.
    /// A data-item read is wrapped in <c>CobolPosition&lt;use&gt;.Read(…)</c> — overload resolution converts a STRING-stored
    /// occurrence number (a leaf the post-bind whole-group analysis flags <see cref="DataItem.StoreAsImage"/>, a
    /// decision NOT yet made when this bind-time text is produced) exactly as a native <c>long</c>.</summary>
    /// <param name="scaled">Set when the resolved operand carries a nonzero PICTURE scale, so the caller can send a
    /// COMPOUND segment to the D18 materializer instead (the §2023:8.4.2.3.4 GR1b result-vs-operand distinction).</param>
    /// <param name="nameToken">The name's own token, and the collector it is recorded into when it resolves to an
    /// index-name IN A SUBSCRIPT position: the caller is the only frame that knows WHICH table is being
    /// referenced, so §2023:8.4.2.3.3 SR4 is applied there (<see cref="ScreenIndexNameAssociation"/>). Threaded rather
    /// than kept on the resolver because the D18 materializer can re-enter this resolver for a nested
    /// reference.</param>
    private Position? ResolveSubscriptName(Core.DataReferenceContext dref, WrittenQualifiedName written, SegmentPosition position,
        ref List<PendingScreen>? pending, out bool scaled, (IToken Token, List<IndexUse>? Into) nameToken)
    {
        scaled = false;
        string name = written.Name;
        var qualifiers = written.QualifierWords;
        // An index-name is an occurrence number by construction (§2023:13.18.38) and a constant-name substitutes an
        // INTEGER literal — neither can be scaled, so both keep the fast path.
        // ⛔ BUT ONLY IN THE POSITION r7 LISTS. §2023:13.18.38.3 SR7's five contexts include "as a
        // subscript" and do NOT include a reference-modification position, and this line returned the index
        // field regardless of `position` — so `W(IX:2)` compiled clean. The R16 screen for exactly this rule
        // already existed (ExpressionBinder.ScreenIndexNameOperand); it simply was not applied here.
        // The name may be QUALIFIED (§2023:8.4.2.2.2 Format 3 / §2023:8.4.2.2.3 SR6 — `E(IX OF T)`), and a duplicated one
        // must be (SR1): the ONE resolution decides both.
        if (refs.Names.ResolveIndexName(written, nameToken.Token) is { Outcome: not IndexRefOutcome.NotAnIndexName } ix)
        {
            if (position == SegmentPosition.Subscript)
            {
                // §2023:8.4.2.3.3 SR4 — screened by the caller, which has the table
                if (ix.Decl is { } decl) nameToken.Into?.Add(new IndexUse(nameToken.Token, decl));
                return IndexCellOf(ix);
            }
            (pending ??= []).Add(new PendingScreen(null, name, dref));
            return IndexCellOf(ix);   // keep reading: a null here would re-route to D18 and screen the operand twice
        }
        // An INTEGER constant-name in a subscript position substitutes its integer literal (ISO §2023:13.10.3 SR2 /
        // §2023:13.10.4 GR1/GR3 — a subscript is a literal position, §2023:8.4.2.3.2) — its VALUE is the position, read by THE ONE
        // integer-literal reader.
        var constant = qualifiers.Count == 0
            ? data.Symbols.Identify(dref.cobolWord(), NameClasses.Constant, report: true)?.Symbol : null;
        // A constant-name written as a subscript, recorded for the post-bind reader (FLAG-85 b asks whether a
        // subscript is "other than a constant").
        if (constant is not null && refs.Site is not null) data.State.ResolvedOperands.RecordConstant(dref);
        if (constant is { Category: PicCategory.Numeric, IntegerText: { } integer })
            return HostPosition(integer);
        // A report VARYING counter in scope (§2023:13.18.64.4 GR4's NOTE: "data-name-1 [may] be used … as a subscript to a source
        // data item") is the compose-local integer the placement declares; it is no data item and has no scale.
        if (qualifiers.Count == 0 && refs.ReportSite.Varyings is not null
            && data.Symbols.Identify(dref.cobolWord(), NameClasses.VaryingCounter, report: true, reportSite: refs.ReportSite)?.Symbol
                is { } counter)
            return new PositionLocal(counter.Local, AsLong: true);
        DataItem? item = refs.Names.DataItemNamed(written);
        if (item is null) return null;
        if (refs.Site is not null) data.State.ResolvedOperands.RecordItem(dref, item);   // as Identify records it
        // ⛔ §1985:X.5.1 GR4 / §2023:13.7.3 SR4 AT A SUBSCRIPT OR REFERENCE-MODIFICATION POSITION: the name written
        // here is a reference within the procedure division, so a LINKAGE item that is no header operand (and no subordinate,
        // redefinition, renaming or BASED item of one) is refused as `DISPLAY L-ITEM` is — the SAME screen
        // (NameResolution.ScreenLinkageReference) the identification step asks, queued with the class screen so an
        // abandoned walk (the D18 route screens the operand through Identify) reports once.
        if (refs.Names.IsUnreferenceableLinkage(item)) (pending ??= []).Add(new PendingScreen(item, name, dref, LinkageRef: dref));
        // ⛔ A NO-THROUGH level-66 ALIAS IS READ AS THE ITEM IT RENAMES. §1985:VI.5.11.4 GR2 and
        // §2023:13.18.45.4 GR1: "all of the data attributes of data-name-2" become data-name-1's and its storage is data-name-2's,
        // so `66 RN RENAMES GA` (GA PIC 9) is a numeric integer item and a legal subscript. The alias owns no field: naming it
        // as a member of its record (GR.RN) was C# that does not compile. A THROUGH span has no field either; PositionRead
        // returns null for it and the segment reroutes to the D18 route, which reads it through its place.
        item = item.AttributeItem;
        if (!IntrinsicArgumentRules.IsArithmeticOperandClass(item)) (pending ??= []).Add(new PendingScreen(item, name, dref));
        scaled = item.Pic?.Scale > 0;
        return PositionRead(item, position);
    }

    /// <summary>⛔ §2023:13.18.38.3 SR7 AT THE TOKEN RENDERER'S REF-MOD BOUND — <b>ONE RULE, ONE LANE POSTURE, DECIDED
    /// BY THE SLOT KIND</b>. r7 is enforced at four sites and they do not all share one
    /// disposition; the axis that settles each one is what the slot IS, never which route reached it:
    /// <list type="bullet">
    ///   <item><b>An ARITHMETIC-expression position</b> — <c>ExpressionBinder.IndexNameExpr</c> (R29) and THIS
    ///   site. §2023:8.4.3.3.3 SR4 makes a reference-modification leftmost-position/length an arithmetic expression,
    ///   so the ref-mod bound is R29's family, not R16's. Posture: strict REJECTS with the r7 citation;
    ///   <c>--permissive</c> WARNS and computes the occurrence number (the documented GnuCOBOL coercion). The
    ///   emit floor is identical either way — this method's caller renders <c>field</c> in both lanes.</item>
    ///   <item><b>An IDENTIFIER slot</b> — <c>ExpressionBinder.ScreenIndexNameOperand</c> (R16: DISPLAY, MOVE,
    ///   STRING, the STOP RUN/GOBACK status operand) and <c>InspectBinder</c>. Posture: an unconditional Error in
    ///   BOTH lanes, and the written reason is that THERE IS NO COERCION TO OFFER — the slot needs an identifier,
    ///   and an occurrence number is not one. That is a leniency this compiler declines to invent, not an
    ///   oversight; <c>dialect_two_axes</c> constrains the leniencies you implement, it does not require one.</item>
    /// </list>
    /// Before this, the ref-mod fast path carried the R16 posture while its OWN D18 route carried R29's, so
    /// under <c>--permissive</c> <c>W(IX:2)</c> was a hard error and <c>W(IX / 1:2)</c> — the same rule, the same
    /// position — warned and compiled, keyed on nothing but whether the direct walk could read the
    /// bound.</summary>
    private void IndexNameInPositionError(string name, SegmentPosition position)
    {
        var ed = data.Edition.Edition;
        string what = $"the index-name '{name}' is not an identifier ({EditionInfo.Designated(ed.NotAnIdentifier())}) and "
            + $"{ed.ReferenceModificationContext()} — {EditionInfo.Designated(ed.ReferenceModificationBounds())} makes both bounds "
            + "arithmetic expressions";
        if (data.Edition.Permissive)
            data.Edition.Warning(DiagnosticCatalog.IndexNameContext,
                $"{what}; accepted under --permissive, computing the occurrence number");
        else
            data.Edition.Error(DiagnosticCatalog.IndexNameContext,
                $"{what}. SET a data item to the index first (SET data-item TO {name})");
    }

    /// <summary>⛔ THE §2023:8.8.1.1 CLASS SCREEN FOR THE TOKEN RENDERER'S FAST PATH — the funnel entry
    /// that never reached the funnel.
    /// <para><b>The chain, every link cite.py-checked.</b> §2023:8.4.2.3.2's subscript general format is exactly three
    /// alternatives — <c>ALL | arithmetic-expression-1 | index-name-1 [{+|-} integer-1]</c> — so a bare data-name
    /// subscript is admitted ONLY as arithmetic-expression-1; §2023:8.8.1.1 then admits "an identifier referencing a
    /// NUMERIC data item, a numeric literal, the figurative constant ZERO"; §2023:8.5.2.1 Table 2 puts category
    /// alphanumeric and alphanumeric-edited in class ALPHANUMERIC. §2023:8.4.3.3.3 SR4 ("leftmost-position and length
    /// shall be arithmetic expressions") carries the identical rule to the ref-mod bounds. So <c>T(XE)</c> and
    /// <c>W(XE:2)</c> with <c>XE PIC X(4)</c> are illegal, and <c>T(IDX)</c> with an index DATA item is illegal
    /// twice over (§2023:13.18.60.3 SR10's closed reference list has no subscript entry).</para>
    /// <para><b>Why the screen has to be HERE.</b> <see cref="ResolveSubscriptName"/> renders the position read
    /// straight from the token — <c>ExpressionBinder.OperandRef</c> never runs, because the operand never enters
    /// the expression binder at all. Measured on 02c72682: <c>E(XE)</c> compiled clean and digit-decoded "0002"
    /// to occurrence 2, and so did the COMPOUND <c>E(XE + 1)</c> — the renderer routes to the screened D18 path
    /// only for a slash, a function, an unresolvable name, a SCALED operand inside a compound, or a token with no
    /// case arm, and plain <c>+</c> over an unscaled alphanumeric name is none of those.</para>
    /// <para>⚠ THE VERDICT IS <see cref="IntrinsicArgumentRules"/>'s, deliberately: a category switch written here
    /// would have been the fifth place answering "is this operand class numeric". Routing the segment to D18
    /// instead — which would reuse OperandRef's screen with no new code — was REJECTED: it materializes a §2023:15.4
    /// temp and a PendingPreOp for every permissive alphanumeric subscript, changing permissive-lane emitted text
    /// and adding an integrality check where <c>CobolPosition.Digits(string)</c> has none. Screening in place keeps the
    /// emit floor byte-identical.</para>
    /// <para>⚠ AND THE RENDERER'S OWN INVARIANT IS RESTORED, not abandoned: <see cref="BindPosition"/> documents
    /// itself as "an optimization over that route, never the arbiter of what is legal in the position", and this
    /// defect falsified it. Asking the ONE classifier the question the binder would have asked is what makes the
    /// sentence true again — the fast path now reaches the same verdict, not a different one.</para>
    /// <para>⚠ PRECONDITION: the class question is asked in <see cref="ResolveSubscriptName"/>
    /// (<c>IntrinsicArgumentRules.IsArithmeticOperandClass</c>) and only a REJECTED item is queued, so this
    /// method composes the message and nothing else. The <c>Probing</c> purity guard lives at the queue's flush
    /// in <see cref="BindPosition"/> — ONE place, since that is also where the ordering fix lives.</para></summary>
    private void ScreenPositionOperandClass(DataItem item, string name, SegmentPosition position)
    {
        // ⛔ NO GROUP / POINTER / OBJECT-REFERENCE ARM, AND THAT IS A REACHABILITY FACT, NOT AN OMISSION.
        // This method runs only when the fast path COMMITS to rendering the segment, and
        // HasDirectRead lets it commit only for a non-float numeric item, a character-category item or a promoted
        // image. A group, a pointer and an object reference route to D18 and are screened by
        // <c>ExpressionBinder.OperandRef</c> instead — the same COBOL0844 over the same §2023:8.8.1.1, minus this
        // method's position phrase.
        // ⚠ THE INTERSECTION IS NARROWER THAN THAT LIST, and it is the second precondition that narrows it: only
        // an item <c>IntrinsicArgumentRules.IsArithmeticOperandClass</c> REJECTED is ever queued, and it accepts
        // every class NUMERIC item. So what reaches HERE is exactly: an index DATA item and the character categories
        // — alphanumeric, national, boolean, numeric-edited and their edited forms.
        var edition = data.Edition.Edition;
        string what = item.Pic is { Usage: Usage.Index }
                ? $"item '{name}', an index data item ("
                  + edition.Cite("", "class index, ISO §2023:8.5.2.1 Table 2; ", y2002: "class index, ISO §2002:8.5.2 Table 3; ",
                      y2014: "class index, ISO §2014:8.5.2 Table 3; ")
                  + edition.IndexDataItemRule() + ")"
            // The class SPELLED by the one Table-2 spelling: `ToString().ToLowerInvariant()` of the
            // enum printed a numeric-edited subscript as "class numericediteddeediting".
            : $"item '{name}' of class "
              + $"{IntrinsicArgumentRules.ClassNameOf(item)} "
              + $"({EditionInfo.Designated(edition.ClassRule())})";
        string where = position == SegmentPosition.Subscript
            ? "a subscript is " + edition.Cite("an integer data-name or literal (§1985:IV.4.3.8.2.3 SR5)",
                "arithmetic-expression-1 (ISO §2023:8.4.2.3.2)",
                y2002: "arithmetic-expression-1 (ISO §2002:8.4.1.2.1)",
                y2014: "arithmetic-expression-1 (ISO §2014:8.4.1.2.1)")
            : "a reference-modification leftmost-position/length is an arithmetic expression ("
                + edition.CiteRuleByChain("§2023:8.4.3.3.3 SR4", y2002: "§2002:8.4.2.3.2 SR4", y2014: "§2014:8.4.2.3.2 SR4") + ")";
        // The SAME dialect gate the expression-binder screen carries (dialect_two_axes — every leniency is
        // dialect-gated): --permissive keeps the CobolPosition.Digits(string) digit decode, which is the leniency
        // already implemented by that overload, and the emitted text is unchanged either way.
        if (data.Edition.Permissive)
            data.Edition.Warning(DiagnosticCatalog.ArithmeticOperandNotNumeric, $"{what} is not a numeric operand — {where}, and {EditionInfo.Designated(edition.ArithmeticCitation())} "
                + $"{edition.Admits()}; accepted under --permissive, decoding its digit characters as an "
                + "unsigned integer");
        else
            data.Edition.Error(DiagnosticCatalog.ArithmeticOperandNotNumeric, $"{what} is not a numeric operand: {where}, and {EditionInfo.Designated(edition.ArithmeticCitation())} "
                + $"{edition.Admits()}. --permissive accepts it as a digit-decoding extension");
    }

    /// <summary>⛔ THE ONE ORDINAL-POSITION READ: an already-resolved numeric item → the C#
    /// <c>long</c> expression for the POSITION it denotes, in either position kind.
    /// <para>A WiseOwl COBOL numeric item stores UNSCALED — <c>PIC 9V9 VALUE 2.0</c> is the field <c>20L</c> at scale
    /// 1 — so the item's VALUE and its STORAGE are different numbers whenever the PICTURE has a <c>V</c>. Both
    /// position clauses are about the VALUE: §2023:8.4.2.3.4 GR1b makes the subscript "the result of the evaluation of
    /// arithmetic-expression-1", and §2023:8.4.3.3.4 GR5)c) says the same for a leftmost-position/length. Reading the
    /// storage instead is what made <c>W-E(W-S)</c> with <c>W-S = 2.0</c> index occurrence 20 and return the
    /// out-of-range scratch.</para>
    /// <para>⛔ A NUMERIC item reads through its OWN PROFILE, at every scale and in both positions:
    /// <c>CobolPosition&lt;PositionUse.Subscript&gt;.Read(path, _P_n)</c> / <c>CobolPosition&lt;PositionUse.RefMod&gt;.Read(path, _P_n)</c>. The profile carries the
    /// scale (GR1b's integrality, and a trailing-P item's multiplier), the sign, and the byte form §2023:14.6.13.2 rule
    /// 2's check needs when the post-bind whole-group analysis stores the item as its character image — a position
    /// is ITEM IDENTIFICATION, which rule 1 names as checked even inside a class condition. The
    /// profile-less form this replaced decoded that image through a tolerant digit scan: EC-DATA-INCOMPATIBLE was
    /// unreachable and a signed image's sign was dropped. Only a NON-numeric operand — the two <c>--permissive</c>
    /// carriers COBOL0844 admits — keeps the bare <c>CobolPosition.Digits(path)</c> digit decode.</para>
    /// <para>The read is a typed <see cref="PositionItemRead"/>: the item, its structural path
    /// and the overload form; <c>Lowering.Roslyn.PlaceTree.PositionOf</c> reads it through the runtime's <c>CobolPosition</c>.</para></summary>
    private PositionItemRead? PositionRead(DataItem item, SegmentPosition position)
    {
        // A level-66 entry owns no field to name (a THROUGH span, or an alias the caller did not resolve): its place is composed
        // by the one item-to-place builder, which the D18 route reads.
        if (item.OwnsNoField) return null;
        bool numeric = item.Pic is { Category: PicCategory.Numeric };
        // ⛔ A DIRECT READ ONLY FOR AN ITEM WHOSE DESCRIPTION ADMITS ONE.
        if (!HasDirectRead(item, numeric)) return null;
        // An unsubscripted read: an item inside a table has no path without its subscripts (§2023:8.4.2.3.3 SR3's count).
        if (PlaceBuilder.BuildAccessPath(item, []) is not { } path) return null;
        return new PositionItemRead(path, item,
            !numeric ? PositionReadForm.Digits
            : position == SegmentPosition.Subscript ? PositionReadForm.Subscript
            : PositionReadForm.RefMod);
    }

    /// <summary>An index-name reference as a position: its declaration's cell, or — for a failed reference whose
    /// error already fails the compile — an inert occurrence number, so the bind continues without a cascade.</summary>
    private static Position IndexCellOf(IndexRef ix) =>
        ix.Decl is { } decl ? new PositionIndexCell(decl.Cell) : new PositionConstant(1);

    /// <summary>⛔ THE FAST PATH'S ADMISSION TEST: may <paramref name="item"/> be read DIRECTLY as an
    /// ordinal position (<see cref="PositionItemRead"/>), or must its position be materialized into the §2023:15.4
    /// temporary (<see cref="MaterializePosition"/>)? Decided from the item's COBOL DESCRIPTION alone, never from a backend's
    /// carrier type or a runtime overload set: the bound tree, its temporary numbering and its pre-op list are the same
    /// whatever backend lowers them (DESIGN-architecture-review §8.1; DESIGN-backend-abstraction §1.1).
    /// <para><b>The facts.</b> A direct read is a read of the item's own elementary value, so it is admitted for:</para>
    /// <list type="bullet">
    ///   <item>an item stored as its character image (the post-bind whole-group analysis's promotion; a leaf it has
    ///   promoted is read through its image whatever its usage);</item>
    ///   <item>a NUMERIC item that is not floating-point (<paramref name="numeric"/>), read through its own profile;</item>
    ///   <item>a NON-numeric item of a character category (alphanumeric, numeric-edited, national, boolean), which only
    ///   <c>--permissive</c> admits (COBOL0844) and which is read by its digit characters.</item>
    /// </list>
    /// <para>Everything else is the D18 route's: a GROUP (§2023:8.5.2.1 gives it an alphanumeric image, read through its place),
    /// a pointer, an object reference, a message tag, and a Tier-B class member (an EXTERNAL or BASED item, an ADDRESS-OF-taken
    /// record, a REDEFINES view: a window over the class backing that owns no field of its own name).
    /// ⚠ The FLOAT exclusion is a RULE: a floating-point operand can be fractional and §2023:8.4.2.3.4 GR1b sets
    /// EC-BOUND-SUBSCRIPT when the expression "does not result in an integer", a test applied to an unscaled value and its
    /// scale that a float has no equivalent of, so a float belongs on the D18 route, where the §2023:15.4 temporary applies the
    /// rule once, to the result.</para>
    /// <para>⚠ Returning FALSE is always sound and never a verdict: the segment reroutes to D18, whose loud posture on failure is
    /// the caller's. The pre-promotion answer is likewise safe in the one direction it can be wrong: promotion only ever moves
    /// a leaf TO its character image, which is admitted, so a leaf admitted here stays admitted. The code generator reads an
    /// admitted item through whatever carrier it gave the item; for the Roslyn backend <c>PlaceTree.PositionReadCarriers</c>
    /// and <c>PlaceTree.PositionDigitsCarriers</c> are the overload sets that read must find, and
    /// <c>PositionCarrierOverloadDriftTests</c> holds this test to them and them to the runtime.</para></summary>
    internal static bool HasDirectRead(DataItem item, bool numeric)
    {
        if (item.Class is { Tier: RedefinesTier.StringCanonical } || item.IsGroup) return false;
        if (item.StoreAsImage) return true;
        return item.Pic is { } pic && (numeric
            ? !pic.IsFloat
            : pic.Category is PicCategory.Alphanumeric or PicCategory.NumericEdited or PicCategory.National or PicCategory.Boolean);
    }
}
