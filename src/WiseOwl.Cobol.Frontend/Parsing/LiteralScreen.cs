// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Frontend.Common;              // CobolLiteral — the ONE literal codec and its shape rules; ExpansionToken — the one token-to-cursor rule, the expansion region included
using WiseOwl.Cobol.Editions;             // Constructs, ConstructRegistry — the literal-format edition gates
using WiseOwl.Cobol.Editions.Diagnostics; // DiagnosticCatalog
using WiseOwl.Cobol.Frontend.Expressions; // ArithmeticFormationRules — the ONE §2023:8.3.3.3.2 rule-2 contiguity test

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// THE ONE PLACE A LITERAL'S OWN SYNTAX RULES ARE ASKED — the §2023:8.3.3 rules that are a property of
/// the literal as WRITTEN, whatever position it is written in:
/// <list type="bullet">
/// <item>the LENGTH rule — §2023:8.3.3.2.3 SR1 (alphanumeric, both formats), §2023:8.3.3.4.3 SR1 (boolean, both formats),
/// §2023:8.3.3.5.3 SR1 (national, both formats): at most 8,191 character positions of the literal's class, 160 below COBOL-2014
/// (<see cref="CobolLiteral.LengthViolation"/> → <c>COBOL0814</c>; the bound is the edition's, <see cref="CobolLiteral.MaxPositions"/>);</item>
/// <item>the hexadecimal GROUPING rule — §2023:8.3.3.2.3 SR6 (<c>X"…"</c>, pairs) and §2023:8.3.3.5.3 SR5 (<c>NX"…"</c>, groups
/// of four); a <c>BX"…"</c> literal has none (<see cref="CobolLiteral.HexGroupViolation"/> →
/// <c>COBOL1635</c>);</item>
/// <item>the content REPERTOIRE rule of the prefixed formats — §2023:8.3.3.2.3 SR5 (<c>X"…"</c>) and §2023:8.3.3.5.3 SR4
/// (<c>NX"…"</c>) hexadecimal digits, §2023:8.3.3.4.3 SR3 (<c>BX"…"</c>) a hexadecimal digit, §2023:8.3.3.4.3 SR2
/// (<c>B"…"</c>) '0' or '1' (<see cref="CobolLiteral.RepertoireViolation"/> → <c>COBOL2630</c>). The lexer delimits
/// a prefixed literal whatever its content, so this screen is the only place the rule is asked.</item>
/// <item>the SIGN rule — §2023:8.3.3.3.2 SR2, a numeric literal's sign is its leftmost character — over the two grammar
/// rules that parse a sign as a separate token (<c>signedNumericLiteral</c>, <c>signedIntegerLiteral</c>): a sign
/// separated from its digits is refused (<c>COBOL2155</c>). Not a token rule, but a rule of the
/// literal as written, so it rides the same walk and every future signed slot is screened with no arm.</item>
/// <item>the DIGIT CAPACITY of a fixed-point numeric literal — §2023:8.3.3.3.2, the implementor "shall allow for
/// fixed-point numeric literals of 1 through 31 digits in length", the edition's <see cref="EditionInfo.MaxDigits"/>
/// (<see cref="EditionInfo.DigitCapacityExcess"/> → <c>COBOL0801</c> / <c>COBOL0802</c>), asked of the
/// literal NODE (<see cref="NumericLiteralOf"/>) because a comma-decimal literal is several tokens.</item>
/// <item>the CLOSING DELIMITER — a literal its line ends inside, not continued (§2023:6.3.5 SR1), §2023:6.4.2;
/// <see cref="ReportUnterminated(IEnumerable{IToken}, Action{IToken, DiagnosticDescriptor, string})"/> →
/// <c>COBOL5563</c>). Asked of the TOKENS before the parse rather than by this walk, for the reason given
/// there.</item>
/// </list>
/// </summary>
/// <remarks>
/// <para>⛔ WHY A TOKEN WALK AND NOT A CHECK IN EACH CONSUMER. A rule kept in whichever funnel consumes the literal would miss cases: the length cap in the binder's national and
/// boolean PROCEDURE-operand arms would leave an alphanumeric literal, and every VALUE, level-88, CONSTANT and ALL
/// literal of any class, unchecked, and the grouping rule in the version pass's <c>nonNumericLiteral</c> and <c>ALL</c>
/// visitors would miss a concatenation operand — a <c>concatOperand</c>, not a <c>nonNumericLiteral</c> — and the
/// keyword-omitted intrinsic argument, re-parsed from text the version pass never walks, so a malformed <c>X"4"</c> would
/// decode to the empty string in silence. A
/// literal is ONE TOKEN whichever rule consumes it, so the check sits on the token: every literal the lexer
/// produced is screened here exactly once, and a new grammar position that admits a literal needs no arm.</para>
/// <para>⛔ TWO LEXINGS, ONE BODY. A compiler-directive operand (<c>&gt;&gt;DEFINE X AS …</c>,
/// <c>&gt;&gt;IF</c>, <c>&gt;&gt;EVALUATE</c>, <c>&gt;&gt;WHEN</c>, <c>&gt;&gt;DISPLAY</c>) is lexed APART from the unit
/// (<see cref="DirectiveExpressionFragment"/>), so the unit-tree walk never reaches its literals. The screen therefore
/// lives HERE, in the frontend, below both lanes — the compiler's <c>CompilationGroupBinder</c> calls <see cref="Run"/> on the
/// unit's tree, the conditional-compilation stage on each directive fragment's tree — the same arrangement as
/// <see cref="WiseOwl.Cobol.Frontend.Expressions.BooleanOperatorGate"/>, and for the same reason. The
/// directive lane reported these literals as the evaluator's COBOL1619 only along the path it evaluated, so an
/// omitted branch, a short-circuited operand and the edition gates of the literal's format escaped; one walk of every
/// parsed fragment closes all three.</para>
/// <para>⚠ A SUBSCRIPT LIST AND A KEYWORD-OMITTED ARGUMENT LIST ARE PART OF THIS TREE. The tokens
/// between a reference's parentheses are the ordinary literal tokens, parsed in place, so they are screened here like
/// any other — and a subscript the binder materializes into a temporary is bound from this same tree's node,
/// so no second tree of it exists. <c>LiteralScreenDriftTests</c> derives <see cref="LiteralTokens.Types"/> from the lexer grammar
/// (every token whose body is a literal fragment), so a new literal token cannot escape the screen.</para>
/// <para>The syntax rules are edition-invariant: they carry no edition qualifier in the text the repository holds, and
/// the checks they replace ran at every <c>--std</c>. The one edition question asked here is which literal FORMATS the
/// targeted edition HAS (<see cref="GateFormat"/>, and <see cref="GateFloatingPoint"/> for the numeric one) — the same property of the token as written, so the same walk. The
/// compiler runs it as a sibling of <c>ExpressionFormationPass</c> on the same "orthogonal axis ⇒ separate pass"
/// footing (<c>CompilationGroupBinder</c>), and — unlike a visitor that follows the diagnostic cursor — it is a plain walk, so
/// no visitor override that declines to descend can hide a literal from it.</para>
/// </remarks>
public static class LiteralScreen
{
    /// <summary>Screen every literal token of <paramref name="tree"/> against the targeted <paramref name="edition"/>,
    /// reporting to <paramref name="sink"/> at the token's own position (the sink's cursor; a sink that keeps none
    /// carries its own fixed position, like the directive stage's). True when no literal broke one of its own
    /// §2023:8.3.3 rules or the sign rule — a literal that did has no value, and a caller that would evaluate the tree
    /// must not (the format-edition gates report too but leave the literal's value intact, so they do not count).
    /// A literal the client wrote into an expansion's text (<paramref name="clientWritten"/>) is not screened again: the written
    /// tree's screen has it.
    /// <paramref name="gateFormats"/> asks the edition question (<see cref="GateFormat"/>) too — false for a directive
    /// in an omitted branch at COBOL-85, which has no compiler directives to judge there. The digit capacity of a numeric literal
    /// (<see cref="ScreenDigitCapacity"/>) is an implementor-limit question, asked where <paramref name="limitDigits"/> says so: §2023:8.3.3.3.2
    /// makes 31 digits a minimum an implementor shall allow, not a syntax rule, and an omitted branch, which is held to the syntax of
    /// §2023:7.2.1, is not compiled.</summary>
    public static bool Run(IParseTree tree, EditionInfo edition, IDiagnosticSink sink, bool gateFormats, ClientWrittenTokens? clientWritten = null,
        bool limitDigits = true)
    {
        clientWritten ??= ClientWrittenTokens.FlaggedOnly;
        bool clean = true;
        var pending = new Stack<IParseTree>();
        pending.Push(tree);
        while (pending.Count > 0)
        {
            var node = pending.Pop();
            if (node is ITerminalNode t)
            {
                if (clientWritten.Contains(t.Symbol)) continue;   // the client's own literal, screened once in the written tree
                if (LiteralTokens.Types.Contains(t.Symbol.Type)) clean &= Screen(t, edition, sink, gateFormats);
                else if (gateFormats && LiteralTokens.FloatingPointTypes.Contains(t.Symbol.Type))
                    GateFloatingPoint(t, edition, sink);
                continue;
            }
            if (SignedSlot(node) is ({ } sign, { } first)) clean &= ScreenSign(node, sign, first, edition, sink);
            if (limitDigits && node is ParserRuleContext rule && NumericLiteralOf(rule) is { } numeric && !clientWritten.Contains(rule.Start))
                clean &= ScreenDigitCapacity(rule, numeric, edition, sink);
            for (int i = node.ChildCount - 1; i >= 0; i--) pending.Push(node.GetChild(i));
        }
        return clean;
    }

    /// <summary>The sign token and the literal's first token of a SIGNED LITERAL SLOT — the three grammar rules that
    /// admit a sign as a separate token in front of a numeric literal: <c>signedNumericLiteral : (PLUS | MINUS)?
    /// numericLiteralCore</c> (every procedure-division <c>literal</c> slot — MOVE, ADD, DISPLAY …),
    /// <c>signedIntegerLiteral : (PLUS | MINUS)? INTEGERLIT</c> (the slots the standard signs) and the
    /// sign-led alternative of <c>residueOpening</c>, the error production's literal, which opens a
    /// run and continues one (a tail item is a <c>residueOpening</c> too), so <c>FOO - 1</c> and a run
    /// opening at <c>- 1</c> are screened alike. All are superset parses: the DEFAULT-mode lexer emits MINUS INTEGERLIT for <c>-5</c>, <c>- 5</c> and a
    /// sign at the end of a line alike. (null, null) when the node is none of them or carries no sign.</summary>
    private static (IToken? Sign, IToken? First) SignedSlot(IParseTree node) => node switch
    {
        CobolParserCore.SignedNumericLiteralContext s when (s.PLUS() ?? s.MINUS()) is { } sign =>
            (sign.Symbol, s.numericLiteralCore().Start),
        CobolParserCore.SignedIntegerLiteralContext s when (s.PLUS() ?? s.MINUS()) is { } sign =>
            (sign.Symbol, s.INTEGERLIT().Symbol),
        CobolParserCore.ResidueOpeningContext s when (s.PLUS() ?? s.MINUS()) is { } sign =>
            (sign.Symbol, s.numericLiteralCore().Start),
        _ => (null, null),
    };

    /// <summary>The text of the FIXED-POINT numeric literal <paramref name="node"/> is, or null when it is none: the
    /// grammar node <c>numericLiteralCore</c>, the one rule of every numeric LITERAL slot (a VALUE, a level-88 value, a
    /// CONSTANT, a MOVE source, an operand, …) and the node of a comma-decimal literal, which lexes as three tokens, so a
    /// literal is one count however many tokens it was. A floating-point literal is not the capacity's subject
    /// (§2023:8.3.3.3.3 has its own exponent range, asked by the binder). Neither is a bare INTEGERLIT token, which a
    /// digits-only user-defined word (a paragraph-name, a level-number) is too, nor the <c>integer-n</c> slots
    /// (<c>integerLiteral</c>, <c>signedIntegerLiteral</c>): <c>DYNAMIC LENGTH LIMIT IS</c> over the implementor maximum
    /// is legal and reported (COBOL2027, <c>DynamicLengthTests</c>), whatever the digits it is written in.</summary>
    private static string? NumericLiteralOf(ParserRuleContext node) =>
        node is CobolParserCore.NumericLiteralCoreContext core && core.FLOATLIT() is null && core.COMMA_FLOATLIT() is null
            ? core.GetText() : null;

    /// <summary>⛔ THE DIGIT CAPACITY OF A FIXED-POINT NUMERIC LITERAL, asked of the literal as written, whatever position
    /// it stands in: §2023:8.3.3.3.2, "The implementor shall allow for fixed-point numeric literals of 1
    /// through 31 digits in length", which this compiler makes its limit, 18 digits at COBOL-85 (<see cref="EditionInfo.MaxDigits"/>).
    /// It was asked per position, by the procedure-division expression binder alone, so a VALUE, level-88, CONSTANT or
    /// FD VALUE OF literal went unasked. The count is the digits written, leading zeros included, the way the PICTURE
    /// rule counts digit positions.</summary>
    private static bool ScreenDigitCapacity(ParserRuleContext node, string text, EditionInfo edition, IDiagnosticSink sink)
    {
        int digits = NumericLiteral.WrittenDigits(text);
        if (edition.DigitCapacityExcess(digits) is not { } excess) return true;
        using var _ = sink.At(ExpansionToken.CursorOf(node.Start));
        string written = WrittenSource.Of(node);
        Error(sink, excess, excess == DiagnosticCatalog.DigitCapacityOver31
            ? $"the numeric literal '{written}' has {digits} digits; " + edition.Cite(
                "COBOL-85 requires an implementor to allow numeric literals of 1 through 18 digits, and this compiler allows no more "
                + "(§1985:IV.4.2.2.2.2)",
                "this compiler limits a fixed-point numeric literal to the 31 digits §2023:8.3.3.3.2 requires an implementor to allow",
                y2002: "this compiler limits a fixed-point numeric literal to the 31 digits §2002:8.3.1.2.2.1 requires an implementor to allow",
                y2014: "this compiler limits a fixed-point numeric literal to the 31 digits §2014:8.3.1.2.2.1 requires an implementor to allow")
            : $"the numeric literal '{written}' has {digits} digits; COBOL-85 limits fixed-point items and literals to 18 "
              + $"digits — 19–31 digits require --std 2002 or later (targeting COBOL-{edition.Year})"
              + edition.Cite("; the implementor must allow for numeric literals of 1 through 18 digits, and this compiler allows no more (§1985:IV.4.2.2.2.2)", "", y2002: "", y2014: ""));
        return false;
    }

    /// <summary>§2023:8.3.3.3.2 SR2 over a signed literal slot (generalizing 's one screened slot):
    /// the sign is the literal's leftmost character only when it ABUTS the digits — the ONE contiguity test,
    /// <see cref="ArithmeticFormationRules.SignAbuts"/>. A separated sign makes two things of one: <c>MOVE - 5 TO A</c>
    /// is refused, where <c>-5</c> is the literal. (<c>IF A = - 5</c> never reaches here: a relation operand is an
    /// arithmetic expression, whose unary-operator alternative the parser takes first.)</summary>
    private static bool ScreenSign(IParseTree node, IToken sign, IToken first, EditionInfo edition, IDiagnosticSink sink)
    {
        if (ArithmeticFormationRules.SignAbuts(sign, first)) return true;
        using var _ = sink.At(ExpansionToken.CursorOf(sign));
        string written = WrittenSource.Of((ParserRuleContext)node);
        Error(sink, DiagnosticCatalog.SignedLiteralSignNotAdjacent, $"the numeric literal `{written}` has its sign "
            + $"separated from its digits — {ArithmeticFormationRules.SignRuleQuote(edition)}, and a space or line break is a "
            + $"separator ({edition.CiteRule("§1985:IV.4.2.1 SR1", "§2023:8.3.5",
                y2002: "§2002:8.3.2",
                y2014: "§2014:8.3.2")}). Write `{sign.Text}{first.Text}` if the sign belongs to the literal.");
        return false;
    }

    /// <summary>The edition gates of the literal's FORMAT, then the first of the three rules the literal violates, in
    /// <see cref="CobolLiteral.SyntaxViolation"/>'s one order, reported at the token under the rule's own descriptor.</summary>
    private static bool Screen(ITerminalNode t, EditionInfo edition, IDiagnosticSink sink, bool gateFormats)
    {
        string raw = t.GetText();
        using var _ = sink.At(ExpansionToken.CursorOf(t.Symbol));
        // A literal whose FORMAT the edition lacks is refused by its gate, and that is the one report: the content rules below
        // are the format's own (a national literal's repertoire, a hexadecimal literal's digits), which an edition without the
        // format does not state, so a second report would cite a later edition's rule.
        // The literal still has a value only when its content keeps the rules (the caller asks; nothing more is reported).
        if (gateFormats && !GateFormat(raw, edition, sink)) return CobolLiteral.SyntaxViolation(raw, edition.Year) is null;
        if (CobolLiteral.SyntaxViolation(raw, edition.Year) is not { } v) return true;
        Error(sink, DescriptorOf(v.Rule), $"the literal {CobolLiteral.Abbreviated(raw)} {v.Message}");
        return false;
    }

    /// <summary>The descriptor each §2023:8.3.3 rule of a literal's content is reported under — the one mapping, for a literal
    /// token and for a literal text-word of text manipulation.</summary>
    private static DiagnosticDescriptor DescriptorOf(LiteralRule rule) => rule switch
    {
        LiteralRule.Repertoire => DiagnosticCatalog.LiteralContentRepertoire,
        LiteralRule.HexGrouping => DiagnosticCatalog.HexLiteralDigitGrouping,
        _ => DiagnosticCatalog.LiteralTooLong,
    };

    /// <summary>Whether ONE literal text-word read by text manipulation is syntactically correct — closed
    /// (<see cref="ReportUnterminated(string, EditionInfo, Action{DiagnosticDescriptor, string})"/>), then of a format the edition has
    /// (<see cref="GateFormat"/>, the gate a token is asked: a literal of a later edition is no literal of this one, kb/Work PB8238; not
    /// at COBOL-85, which has no rule of the initial text), then the first content rule it breaks, in
    /// <see cref="CobolLiteral.SyntaxViolation"/>'s one order and under the descriptors the token screen uses.
    /// Asked of the literals in the false path of an IF or EVALUATE directive, which the lexer never reads: "alphanumeric,
    /// boolean, and national literals" shall be "syntactically correct in the initial source text and library text"
    /// (§2002:7.1; §2014:7.2; §2023:7.2.1). <paramref name="report"/> receives the code, its severity, the message and the flag
    /// of a gate; true when the literal is correct. A literal of pseudo-text (<paramref name="pseudoText"/>) is held to the length of a
    /// text-word, which its statement checks, and not to a literal's (§2002:7.1.2.2 SR11; §2014:7.2.2.2 SR11; §2023:7.2.3.3 SR9).</summary>
    public static bool ReportIncorrect(string literal, EditionInfo edition, Action<string, DiagnosticSeverity, string, EditionFlag?> report,
        bool pseudoText = false)
    {
        if (!ReportUnterminated(literal, edition, (descriptor, message) => report(descriptor.Code, descriptor.Severity, message, null))) return false;
        var gate = new GateReport(report);
        if ((edition.HasCompilerDirectives && !GateFormat(literal, edition, gate)) || gate.Reported) return false;
        if (CobolLiteral.SyntaxViolation(literal, edition.Year) is not { } v || (pseudoText && v.Rule == LiteralRule.Length)) return true;
        report(DescriptorOf(v.Rule).Code, DescriptorOf(v.Rule).Severity, $"the literal {CobolLiteral.Abbreviated(literal)} {v.Message}", null);
        return false;
    }

    /// <summary>Hands the format gate's report to a caller that places it itself.</summary>
    private sealed class GateReport(Action<string, DiagnosticSeverity, string, EditionFlag?> report) : IDiagnosticSink
    {
        public bool Reported { get; private set; }

        public void Report(in EditionDiagnostic diagnostic)
        {
            Reported = true;
            report(diagnostic.Code, diagnostic.Severity, diagnostic.Message, diagnostic.Flag);
        }
    }

    /// <summary>⛔ THE FLOATING-POINT NUMERIC LITERAL — ISO §2023:8.3.3.3.3 SR1, "formed from two fixed-point numeric literals
    /// separated by the letter 'E'", a COBOL-2002 introduction (<see cref="Constructs.FloatingPointLiteral2002"/>; VCR
    /// row 7.37): asked of the TOKEN (<see cref="LiteralTokens.FloatingPointTypes"/>), position-blind, so a
    /// COMPUTE operand, a MOVE source, a VALUE, a relation operand, a FUNCTION argument, a subscript and a CALL argument
    /// are one question with one answer and the next grammar position that admits a numeric literal needs no arm. The
    /// edge is QUOTED: §1985:IV.4.2.2.2.2 forms a numeric literal from digits, a sign and a decimal point
    /// alone, and §2002:8.3.1.2.2.2 adds the floating-point form. A numeric
    /// literal has none of the delimited literals' own syntax rules (<see cref="CobolLiteral.SyntaxViolation"/>), so
    /// this is the format gate alone and the literal's value is left intact.</summary>
    private static void GateFloatingPoint(ITerminalNode t, EditionInfo edition, IDiagnosticSink sink)
    {
        using var _ = sink.At(ExpansionToken.CursorOf(t.Symbol));
        ConstructRegistry.Check(edition, sink, Constructs.FloatingPointLiteral2002,
            $"the floating-point numeric literal {t.GetText()}");
    }

    /// <summary>⛔ THE LITERAL ITS LINE ENDS INSIDE — every token of <paramref name="tokens"/> that is a
    /// delimited literal with no closing delimiter (<see cref="CobolLiteral.IsUnterminated"/>), reported once each to
    /// <paramref name="report"/> under COBOL5563. True when there is none. ISO §2023:6.3.5 SR1 and §2023:6.4.2 let a literal stay open
    /// at the end of a line only when a continuation line continues it, and the reference-format stage has joined every
    /// one that was; the lexer makes the rest the literal's own token (CobolLexer.g4 STR_BODY).
    /// <para>⚠ ASKED OF THE TOKENS, BEFORE THE PARSE, AND NOT BY <see cref="Run"/>: an unterminated literal is often why
    /// the parse fails, and a unit whose parse fails is never bound, so the bind-time walk would not see the one literal
    /// that explains the failure. <c>Frontend</c> asks it of the unit's token stream beside the other post-lex rules
    /// (<c>SeparatorRule</c>, <c>PictureSeparatorPeriodRule</c>), and the conditional-compilation stage of each directive
    /// fragment's tree (<see cref="ReportUnterminated(IParseTree, EditionInfo, Action{ScreenViolation})"/>), whose
    /// lexing is apart from the unit's. <see cref="CobolLiteral.SyntaxViolation"/> never sees one: an open literal is no
    /// well-formed literal, so it has no content for the §2023:8.3.3 rules to judge and no format to gate.</para>
    /// <para>A token on the <c>ABSENT_DEBUG_LINE</c> channel belongs to a debugging line that is a comment,
    /// and one of an embedded precompiler block's text is another language, so neither is a
    /// literal (<see cref="ProgramText"/>).</para></summary>
    public static bool ReportUnterminated(IEnumerable<IToken> tokens, EditionInfo edition, Action<ScreenViolation> report)
    {
        bool clean = true;
        foreach (var t in tokens)
        {
            if (!ProgramText.Holds(t) || !LiteralTokens.Types.Contains(t.Type)
                || !CobolLiteral.IsUnterminated(t.Text)) continue;
            report(new(t, DiagnosticCatalog.LiteralUnterminated, UnterminatedMessage(t.Text, edition)));
            clean = false;
        }
        return clean;
    }

    /// <summary>The same question of ONE literal text-word of a COPY or REPLACE statement: the
    /// text-manipulation stage reads those statements before the lexer runs, and its scanner makes an open literal run
    /// to the end of its line exactly as the lexer does. <paramref name="report"/> is called once, under COBOL5563, when
    /// <paramref name="literal"/> is open; true when it is closed.</summary>
    public static bool ReportUnterminated(string literal, EditionInfo edition, Action<DiagnosticDescriptor, string> report)
    {
        if (!CobolLiteral.IsUnterminated(literal)) return true;
        report(DiagnosticCatalog.LiteralUnterminated, UnterminatedMessage(literal, edition));
        return false;
    }

    /// <summary>The COBOL5563 message for <paramref name="literal"/>, a literal its line ends inside — the one wording,
    /// for a literal token and for a literal text-word of a COPY or REPLACE statement.</summary>
    private static string UnterminatedMessage(string literal, EditionInfo edition)
    {
        // The opening delimiter is the first quotation symbol: a prefix letter is never one.
        string closing = literal[literal.IndexOfAny(Quotes)] == '"' ? "quotation mark (\")" : "apostrophe (')";
        // Shown without the spaces it runs on to its line's end (a fixed-form line's program-text area is space-filled).
        return $"the literal {CobolLiteral.Abbreviated(literal.TrimEnd(' '))} is not closed — its line ends before the closing "
               + $"{closing}, and no continuation line continues it. "
               + edition.Cite(
                   "§1985:IV.7.2.2: \"if the continued line contains a nonnumeric literal without closing quotation mark, the "
                   + "first nonblank character in area B of the continuation line must be a quotation mark\"",
                   UnterminatedRule("ISO §2023:6.4.2", "§2023:6.3.5 1)"),
                   y2002: UnterminatedRule("ISO §2002:6.3.1 p2", "§2002:6.2.4 SR1"),
                   y2014: UnterminatedRule("ISO §2014:6.4.1", "§2014:6.3.4 item 1"));
    }

    /// <summary>The free-form continuation rule and the fixed-form rule that also admits a hyphen, in one edition's
    /// numbering; the words are the same in 2002, 2014 and 2023.</summary>
    private static string UnterminatedRule(string freeForm, string fixedForm) =>
        $"{freeForm}: \"When such a literal is incomplete at the end of a line, the incomplete portion of the literal shall be "
        + $"terminated by a floating continuation indicator\" (in fixed form, {fixedForm} also admits a hyphen in the indicator "
        + "area of the next line)";

    /// <summary><see cref="ReportUnterminated(IEnumerable{IToken}, EditionInfo, Action{ScreenViolation})"/> over
    /// every token of a parsed compiler-directive fragment — the tokens the fragment's own lexing produced.</summary>
    public static bool ReportUnterminated(IParseTree tree, EditionInfo edition, Action<ScreenViolation> report) =>
        ReportUnterminated(Tokens(tree), edition, report);

    private static readonly char[] Quotes = ['"', '\''];

    /// <summary>The tokens of <paramref name="tree"/>'s terminal nodes, in source order.</summary>
    private static IEnumerable<IToken> Tokens(IParseTree tree)
    {
        var pending = new Stack<IParseTree>();
        pending.Push(tree);
        while (pending.Count > 0)
        {
            var node = pending.Pop();
            if (node is ITerminalNode t) { yield return t.Symbol; continue; }
            for (int i = node.ChildCount - 1; i >= 0; i--) pending.Push(node.GetChild(i));
        }
    }

    /// <summary>Report an ERROR under <paramref name="descriptor"/>'s code through the layer-neutral sink — the
    /// structured form of the compiler's <c>EditionContext.Error(descriptor, message)</c>, which renders it the same.</summary>
    private static void Error(IDiagnosticSink sink, DiagnosticDescriptor descriptor, string message) =>
        sink.Report(new EditionDiagnostic(descriptor.Code, DiagnosticSeverity.Error, descriptor.Id, message, "", ""));

    /// <summary>⛔ THE LITERAL FORMATS A LATER EDITION INTRODUCED — asked of the token, position-blind, because a format is
    /// a property of the literal as WRITTEN whatever consumes it:
    /// <list type="bullet">
    /// <item>the NATIONAL literal (§2023:8.3.3.5, <c>N"…"</c> and <c>NX"…"</c>) and the BOOLEAN literal (§2023:8.3.3.4,
    /// <c>B"…"</c> and <c>BX"…"</c>), COBOL-2002 introductions: a COBOL-85 literal is "nonnumeric or numeric"
    /// (§1985:IV.4.2.2.2). Each has its own row (<see cref="Constructs.NationalLiteral2002"/>,
    /// <see cref="Constructs.BooleanLiteral2002"/>), apart from its data class's, so the diagnostic names the literal the program
    /// wrote and not PICTURE N / USAGE NATIONAL or PICTURE 1 / USAGE BIT data it may not use. The gate is not the version
    /// pass's, scoped to a procedure-division statement on the reasoning that a data-division literal seeds an item whose
    /// category <c>VersionConformancePass.GateData</c> gates: a literal stands in positions that seed no item, so
    /// <c>VALUE OF ID IS N"AB"</c> in an FD, a level-88 or VALUE literal of an alphanumeric item and a SPECIAL-NAMES literal
    /// would compile at --std 85 with no edition diagnostic. A national item's own national VALUE literal
    /// draws two reports, the item's and the literal's, each at its own position and each naming its own construct;</item>
    /// <item>the HEXADECIMAL ALPHANUMERIC literal <c>X"…"</c> — §2023:8.3.3.2.2 format 2, a COBOL-2002 introduction
    /// (<see cref="Constructs.HexAlphanumericLiteral2002"/>; VCR row 7.29). Its national and boolean
    /// twins <c>NX"…"</c> / <c>BX"…"</c> are gated by their classes, above;</item>
    /// <item>the ZERO-LENGTH literal — §2023:8.3.3.1, "If the opening and closing delimiters are contiguous, the length of
    /// the literal is zero, and it is known as a zero-length literal", in every one of its spellings
    /// (<see cref="CobolLiteral.IsZeroLength"/>), a COBOL-2014 introduction (<see cref="Constructs.ZeroLengthLiteral2014"/>;
    /// VCR row 7.30);</item>
    /// <item>the APOSTROPHE as the quotation symbol — §2023:8.3.5 SR5, "Either an apostrophe or a quotation mark may be used
    /// as the quotation symbol character in opening and closing delimiters", in every prefixed and unprefixed format
    /// (<see cref="CobolLiteral.IsApostropheDelimited"/>), a COBOL-2002 introduction: §2002:F.2 item 3, "Apostrophe as
    /// quotation symbol", where §1985:IV.4.2.2.2.1 delimits a nonnumeric literal "at the beginning and at the end by the
    /// separator quotation mark" (<see cref="Constructs.ApostropheQuotationSymbol2002"/>; VCR row 7.72).</item>
    /// </list>
    /// The hexadecimal and zero-length edges are DERIVED, the derivation being the VCR row's; the national, boolean and
    /// apostrophe edges are QUOTED from the texts they cite.</summary>
    /// <returns>False when the edition lacks the literal's FORMAT (national, boolean, hexadecimal): the gate has refused it, and
    /// the format's content rules are not asked. The zero-length and apostrophe gates refuse a spelling of a format the edition
    /// has, whose content rules still apply.</returns>
    private static bool GateFormat(string raw, EditionInfo edition, IDiagnosticSink sink)
    {
        string? format = FormatConstructOf(raw);
        if (format is not null)
            ConstructRegistry.Check(edition, sink, format, CobolLiteral.ClassOf(raw) switch
            {
                LiteralClass.National => $"the national literal {CobolLiteral.Abbreviated(raw)}",
                LiteralClass.Boolean => $"the boolean literal {CobolLiteral.Abbreviated(raw)}",
                _ => $"the hexadecimal alphanumeric literal {CobolLiteral.Abbreviated(raw)}",
            });
        if (CobolLiteral.IsZeroLength(raw))
            ConstructRegistry.Check(edition, sink, Constructs.ZeroLengthLiteral2014,
                $"the zero-length literal {raw}");
        if (CobolLiteral.IsApostropheDelimited(raw))
            ConstructRegistry.Check(edition, sink, Constructs.ApostropheQuotationSymbol2002,
                $"the apostrophe-delimited literal {CobolLiteral.Abbreviated(raw)}");
        return EditionHasFormat(raw, edition);
    }

    /// <summary>The construct of the literal's FORMAT when it is one an edition may lack (national, boolean, hexadecimal
    /// alphanumeric), else null.</summary>
    private static string? FormatConstructOf(string raw) => CobolLiteral.ClassOf(raw) switch
    {
        LiteralClass.Alphanumeric when CobolLiteral.IsHexadecimalFormat(raw) => Constructs.HexAlphanumericLiteral2002,
        { } cls => FormatConstructOf(cls),
        null => null,
    };

    /// <summary>The construct of every literal of class <paramref name="cls"/> when an edition may lack the class (national
    /// and boolean literals, in either format), else null.</summary>
    private static string? FormatConstructOf(LiteralClass cls) => cls switch
    {
        LiteralClass.National => Constructs.NationalLiteral2002,
        LiteralClass.Boolean => Constructs.BooleanLiteral2002,
        _ => null,
    };

    /// <summary>⛔ Does <paramref name="edition"/> have the FORMAT of the literal <paramref name="raw"/> (or of literal-1 of the
    /// figurative <c>ALL literal</c> a VALUE operand text may be)? A literal whose format it lacks is refused once, by
    /// <see cref="GateFormat"/>, and has no class a rule may judge: a rule written about literals of that format (a VALUE
    /// clause's "a national literal may seed only ...") is a later edition's rule there, which a consumer does not ask
    /// (kb/Work PB7431).</summary>
    public static bool EditionHasFormat(string raw, EditionInfo edition) =>
        EditionHas(FormatConstructOf(CobolLiteral.AllLiteralRaw(raw) ?? raw), edition);

    /// <summary>⛔ Does <paramref name="edition"/> have literals of class <paramref name="cls"/> at all? The class twin of
    /// <see cref="EditionHasFormat"/>, for a reader that holds a literal's class and not its text (a bound literal operand):
    /// below COBOL-2002 a national or boolean literal is refused once, by <see cref="GateFormat"/>, and has no class a rule
    /// may judge (kb/Work PB7431).</summary>
    public static bool EditionHasClass(LiteralClass cls, EditionInfo edition) => EditionHas(FormatConstructOf(cls), edition);

    private static bool EditionHas(string? format, EditionInfo edition) =>
        format is null
        || ConstructRegistry.VerdictAt(edition, format) is not { Availability: ConstructAvailability.NotYetIntroduced };
}
