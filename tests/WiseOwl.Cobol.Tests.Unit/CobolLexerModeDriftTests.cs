// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Frontend.Parsing;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// Pins WHICH PARENTHESIS TYPE each '(' gets, and what the lexer's LIST REGIONS do inside it, for the shapes where the
/// answer is load-bearing.
/// <para>The decision is frozen at lex time and cannot be repaired later: a '(' after a word that can name a data item
/// is a REFERENCE paren (<c>REF_LPAREN</c> … <c>REF_RPAREN</c>) whose content the parser reads as a subscript list, a
/// reference modifier or a keyword-omitted argument list; a '(' after <c>FUNCTION name</c> is the argument-list paren
/// (<c>FNARG_LPAREN</c>), and so is the one after the literal-1 of an inline method invocation; anything else is a grouping <c>LPAREN</c>. By owner ruling D10 no paren
/// changes the lexer MODE: the tokens inside every one are the ordinary vocabulary, and the two list regions (argument
/// and reference) differ from a group only in keeping the §2023:8.3.5 separator and the sign-adjacent literal.</para>
/// <para>⛔ WHY THIS TEST EXISTS. The PB8 fix-queue entry recorded the root cause of "reference-modifying a function
/// result is a parse error" as a LEXER defect, and called a lexer change "the riskiest category in this codebase". A
/// token dump showed that was wrong: in BOTH keyword-present shapes the ref-mod paren was never a reference paren, so
/// the whole fix was a grammar tail plus a binder rule. That conclusion is only as durable as the lexer behaviour it
/// rests on — hence this test rather than a sentence in a commit message. If someone widens <c>OnDefaultLParen</c>'s
/// reference trigger, the <c>refModPart</c> tail on <c>functionCall</c> sees a REF_LPAREN where its function's own
/// argument rules expect none, and ref-modified function results break. This fails first, and says why.</para>
/// </summary>
public sealed class CobolLexerModeDriftTests
{
    private static string[] TokenNames(string src)
    {
        var lexer = new CobolLexer(new AntlrInputStream(src));
        var stream = new CommonTokenStream(lexer);
        stream.Fill();
        return [.. stream.GetTokens()
            .Where(t => t.Type != TokenConstants.EOF && t.Type != CobolLexer.WS)
            .Select(t => CobolLexer.DefaultVocabulary.GetSymbolicName(t.Type) ?? t.Type.ToString())];
    }

    /// <summary>The paren that opens the group the (first) COLON sits in — the reference modifier's own paren.</summary>
    private static string OpenerOfColonGroup(string[] names)
    {
        int depth = 0;
        for (int i = Array.IndexOf(names, "COLON") - 1; i >= 0; i--)
        {
            if (names[i] is "RPAREN" or "FNARG_RPAREN" or "REF_RPAREN") depth++;
            else if (names[i] is "LPAREN" or "FNARG_LPAREN" or "REF_LPAREN" && depth-- == 0) return names[i];
        }
        return "";
    }

    /// <summary>A ref-mod written after a FUNCTION NAME or after a function's argument-list ')' is no reference paren,
    /// so it reaches <c>functionCall</c>'s <c>refModPart</c> tail (ISO §2023:8.4.3.3.3 SR2 — the PB8 shapes).</summary>
    [Theory]
    // After a zero-argument function's NAME: the lexer's FUNCTION suppression makes the '(' the argument-list twin.
    [InlineData("MOVE FUNCTION CURRENT-DATE (1:4) TO X", "FNARG_LPAREN")]
    // After the argument list's ')': the previous token is not a data-name, so the reference trigger never fires.
    [InlineData("MOVE FUNCTION UPPER-CASE(\"abc\") (1:2) TO T", "LPAREN")]
    // The same tail in the KEYWORD-OMITTED form — the argument group is a reference paren, the ref-mod tail is not.
    [InlineData("MOVE UPPER-CASE(\"abc\") (2:3) TO T", "LPAREN")]
    public void RefModOnAFunctionResult_OpensNoReferenceParen(string src, string opener)
    {
        string[] names = TokenNames(src);
        Assert.Equal(opener, OpenerOfColonGroup(names));
    }

    /// <summary>The counterpart that must NOT drift the other way: a ref-mod on a DATA REFERENCE, and the
    /// keyword-omitted zero-argument function whose ref-mod shares that shape, open with a REFERENCE paren — the
    /// parser's <c>refModPart</c> accepts REF_LPAREN and tells it from a subscript list by the colon.</summary>
    [Theory]
    [InlineData("MOVE WS-A (2:3) TO T")]
    [InlineData("MOVE CURRENT-DATE (1:8) TO T")]
    public void RefModOnADataName_OpensAReferenceParen(string src)
    {
        string[] names = TokenNames(src);
        Assert.Equal("REF_LPAREN", OpenerOfColonGroup(names));
        Assert.Contains("REF_RPAREN", names);
    }

    /// <summary>The RESERVED intrinsic names (§2023:8.9 ∩ §2023:8.11) written WITHOUT the FUNCTION keyword (fix-queue
    /// PB9): each carries <c>subscriptTrigger=true</c>, so with no FUNCTION token before it the lexer types the '('
    /// REF_LPAREN. That is why the <c>functionCall</c> alternative for them takes a <c>subscriptPart</c> and binds
    /// through the ONE D2 argument path (IntrinsicBinder.ArgumentsOf), instead of the <c>functionArgList</c> the
    /// FUNCTION-keyword form uses. If the trigger were ever dropped for one of these words, that alternative would
    /// silently stop matching.</summary>
    [Theory]
    [InlineData("COMPUTE N = SIGN(V)")]
    [InlineData("COMPUTE N = SUM(1 2 3)")]
    [InlineData("COMPUTE N = LENGTH(A)")]
    public void ReservedIntrinsicName_KeywordOmitted_OpensAReferenceParen(string src)
    {
        string[] names = TokenNames(src);
        Assert.Contains("REF_LPAREN", names);
        Assert.Contains("REF_RPAREN", names);
    }

    /// <summary>ISO §2023:8.3.5 1)/2) INSIDE a reference paren: the space and the comma-plus-space separate
    /// subscripts, so the lexer keeps the §2023:8.3.5 SR2 separator before a sign as LIST_SEPARATOR and retypes a sign that follows a
    /// separator and touches its digits as the literal's own sign (§2023:8.3.3.3.2) — `T (I -1)` is two subscripts — while
    /// a space-surrounded sign stays the operator (§2023:8.7.1) — `T (I - 1)` is one. Outside every list region nothing
    /// changes: the same `I -1` after COMPUTE is the subtraction it always was.</summary>
    [Theory]
    [InlineData("MOVE T (I -1) TO X", "SIGNED_INTEGERLIT")]
    [InlineData("MOVE T (I -1.5) TO X", "SIGNED_DECIMALLIT")]
    [InlineData("MOVE T (I - 1) TO X", "MINUS")]
    [InlineData("MOVE T (I+1) TO X", "PLUS")]   // I-1 would be one word (a hyphenated data-name)
    [InlineData("MOVE T (I, -J) TO X", "LIST_SEPARATOR")]
    [InlineData("MOVE T (I; -(J)) TO X", "LIST_SEPARATOR")]
    [InlineData("COMPUTE X = I -1", "MINUS")]
    [InlineData("COMPUTE X = (I -1)", "MINUS")]
    public void ReferenceParen_IsAListRegion(string src, string expected)
    {
        string[] names = TokenNames(src);
        Assert.Contains(expected, names);
        if (expected is "MINUS" or "PLUS" or "LIST_SEPARATOR") Assert.DoesNotContain(names, n => n.StartsWith("SIGNED_", StringComparison.Ordinal));
    }

    /// <summary>A LIST SEPARATOR IS THE SPACE IT STANDS FOR. §2023:8.3.5 SR2 lets the comma or semicolon followed by a space stand
    /// "anywhere the separator space is used", so the lexer skips it as it skips the space. It stays a token only before a sign that
    /// touches what follows and before a comma decimal without its integer part, which a space alone would join to the item
    /// before.</summary>
    [Theory]
    [InlineData("MOVE T (, I) TO X", "REF_LPAREN IDENTIFIER REF_RPAREN")]
    [InlineData("MOVE T (I, ) TO X", "REF_LPAREN IDENTIFIER REF_RPAREN")]
    [InlineData("MOVE T (I; ) TO X", "REF_LPAREN IDENTIFIER REF_RPAREN")]
    [InlineData("MOVE T (I +, 1) TO X", "REF_LPAREN IDENTIFIER PLUS INTEGERLIT REF_RPAREN")]
    [InlineData("MOVE T (I, + 1) TO X", "REF_LPAREN IDENTIFIER PLUS INTEGERLIT REF_RPAREN")]
    [InlineData("MOVE T (I, * 2) TO X", "REF_LPAREN IDENTIFIER STAR INTEGERLIT REF_RPAREN")]
    [InlineData("MOVE T (I **, 2) TO X", "REF_LPAREN IDENTIFIER POWER INTEGERLIT REF_RPAREN")]
    [InlineData("MOVE T (I, , J) TO X", "REF_LPAREN IDENTIFIER IDENTIFIER REF_RPAREN")]
    [InlineData("MOVE T (I, -1) TO X", "REF_LPAREN IDENTIFIER LIST_SEPARATOR SIGNED_INTEGERLIT REF_RPAREN")]
    [InlineData("MOVE T (I, (J)) TO X", "REF_LPAREN IDENTIFIER REF_LPAREN IDENTIFIER REF_RPAREN REF_RPAREN")]
    [InlineData("MOVE T (2:, 2) TO X", "REF_LPAREN INTEGERLIT COLON INTEGERLIT REF_RPAREN")]
    [InlineData("MOVE T (E OF, G) TO X", "REF_LPAREN IDENTIFIER OF IDENTIFIER REF_RPAREN")]
    [InlineData("MOVE T (E, OF G) TO X", "REF_LPAREN IDENTIFIER OF IDENTIFIER REF_RPAREN")]
    [InlineData("MOVE T (E, in G) TO X", "REF_LPAREN IDENTIFIER IN IDENTIFIER REF_RPAREN")]
    [InlineData("MOVE T (E, OFX) TO X", "REF_LPAREN IDENTIFIER IDENTIFIER REF_RPAREN")]
    [InlineData("MOVE T (E, INDEX-1) TO X", "REF_LPAREN IDENTIFIER IDENTIFIER REF_RPAREN")]
    [InlineData("COMPUTE N = FUNCTION MAX (A, B-NOT B)", "FNARG_LPAREN IDENTIFIER B_NOT IDENTIFIER FNARG_RPAREN")]
    [InlineData("COMPUTE N = FUNCTION MAX (A, -B)", "FNARG_LPAREN IDENTIFIER LIST_SEPARATOR MINUS IDENTIFIER FNARG_RPAREN")]
    [InlineData("COMPUTE N = FUNCTION MAX (A, -, B)", "FNARG_LPAREN IDENTIFIER MINUS IDENTIFIER FNARG_RPAREN")]
    [InlineData("COMPUTE N = FUNCTION MAX (A *, -B)", "FNARG_LPAREN IDENTIFIER STAR MINUS IDENTIFIER FNARG_RPAREN")]
    [InlineData("COMPUTE N = FUNCTION MAX (1, ,5)", "FNARG_LPAREN INTEGERLIT LIST_SEPARATOR COMMA INTEGERLIT FNARG_RPAREN")]
    [InlineData("COMPUTE N = FUNCTION MAX (FUNCTION, MIN, (A, B) C)", "FNARG_LPAREN FUNCTION IDENTIFIER FNARG_LPAREN IDENTIFIER IDENTIFIER FNARG_RPAREN IDENTIFIER FNARG_RPAREN")]
    [InlineData("MOVE FUNCTION MAX (X, (1:2)) TO N", "FNARG_LPAREN IDENTIFIER REF_LPAREN INTEGERLIT COLON INTEGERLIT REF_RPAREN FNARG_RPAREN")]
    [InlineData("COMPUTE N = FUNCTION MAX (, A B)", "FNARG_LPAREN IDENTIFIER IDENTIFIER FNARG_RPAREN")]
    [InlineData("COMPUTE N = FUNCTION MAX ((, A) B)", "FNARG_LPAREN LPAREN IDENTIFIER RPAREN IDENTIFIER FNARG_RPAREN")]
    public void ListSeparator_IsReadAsTheSpace(string src, string expectedRegion)
    {
        string[] names = TokenNames(src);
        int open = Array.FindIndex(names, n => n is "REF_LPAREN" or "FNARG_LPAREN");
        int close = Array.FindLastIndex(names, n => n is "REF_RPAREN" or "FNARG_RPAREN");
        Assert.Equal(expectedRegion, string.Join(' ', names[open..(close + 1)]));
    }

    /// <summary>⛔ THE LIST OF AN INLINE METHOD INVOCATION IS AN ARGUMENT LIST, IN EVERY SPELLING OF literal-1 (§2023:8.4.3.4.2: a literal, a
    /// constant-name by §2023:13.10.3 SR2, a concatenation by §2023:8.8.3.3 GR3), so inside another list its separators are its own
    /// (§2023:8.3.5 SR2) and a sign that touches its digits is a literal's. A '(' after any later token is not the invocation's.</summary>
    [Theory]
    [InlineData("COMPUTE N = O :: \"M\" (A, B)", "FNARG_LPAREN IDENTIFIER IDENTIFIER FNARG_RPAREN")]
    [InlineData("COMPUTE N = O :: \"M\" (A -1)", "FNARG_LPAREN IDENTIFIER SIGNED_INTEGERLIT FNARG_RPAREN")]
    [InlineData("COMPUTE N = O :: K (A; B)", "FNARG_LPAREN IDENTIFIER IDENTIFIER FNARG_RPAREN")]
    [InlineData("COMPUTE N = O :: \"M\" & \"N\" (A, B)", "FNARG_LPAREN IDENTIFIER IDENTIFIER FNARG_RPAREN")]
    [InlineData("COMPUTE N = O :: K & \"N\" & K (A, B)", "FNARG_LPAREN IDENTIFIER IDENTIFIER FNARG_RPAREN")]
    [InlineData("MOVE T (O :: \"M\" (A, B)) TO N", "REF_LPAREN IDENTIFIER COLONCOLON STRINGLIT FNARG_LPAREN IDENTIFIER IDENTIFIER FNARG_RPAREN REF_RPAREN")]
    [InlineData("MOVE FUNCTION F (O :: K (A, B), C) TO N", "FNARG_LPAREN IDENTIFIER COLONCOLON IDENTIFIER FNARG_LPAREN IDENTIFIER IDENTIFIER FNARG_RPAREN IDENTIFIER FNARG_RPAREN")]
    [InlineData("IF O :: \"M\" = T (I, J)", "REF_LPAREN IDENTIFIER IDENTIFIER REF_RPAREN")]
    public void InlineInvocationList_IsAListRegion(string src, string expectedRegion) => ListSeparator_IsReadAsTheSpace(src, expectedRegion);

    /// <summary>Every token after which an operand must follow drops a separator written before the operand's sign, in a list region —
    /// the lexer's <c>ListOperandFollows</c>, asked member by member, so a token added to it or dropped from it is seen.</summary>
    [Theory]
    [InlineData("+ (", "LPAREN")] [InlineData("+", "PLUS")] [InlineData("-", "MINUS")] [InlineData("*", "STAR")]
    [InlineData("/", "SLASH")] [InlineData("**", "POWER")] [InlineData("&", "AMPERSAND")] [InlineData(":", "COLON")]
    [InlineData("B-AND", "B_AND")] [InlineData("B-OR", "B_OR")]
    [InlineData("B-XOR", "B_XOR")] [InlineData("B-NOT", "B_NOT")] [InlineData("B-SHIFT-LC", "B_SHIFT_LC")]
    [InlineData("B-SHIFT-RC", "B_SHIFT_RC")] [InlineData("B-SHIFT-L", "B_SHIFT_L")] [InlineData("B-SHIFT-R", "B_SHIFT_R")]
    [InlineData(",", "COMMA")]
    public void ListSeparator_AfterAnOperandOpener_IsSkipped(string written, string token)
    {
        string[] names = TokenNames($"MOVE T (I {written}, -J) TO X");
        int at = Array.IndexOf(names, token);
        Assert.True(at > 0, $"'{written}' did not lex as {token}: {string.Join(' ', names)}");
        Assert.NotEqual("LIST_SEPARATOR", names[at + 1]);
    }

    /// <summary>A separator written before a qualifier connective or a binary boolean operator separates no items: it is the space
    /// before the word (§2023:8.3.5 SR2).</summary>
    [Theory]
    [InlineData("OF", "OF")] [InlineData("IN", "IN")] [InlineData("B-AND", "B_AND")] [InlineData("B-OR", "B_OR")]
    [InlineData("B-XOR", "B_XOR")] [InlineData("B-SHIFT-LC", "B_SHIFT_LC")] [InlineData("B-SHIFT-RC", "B_SHIFT_RC")]
    [InlineData("B-SHIFT-L", "B_SHIFT_L")] [InlineData("B-SHIFT-R", "B_SHIFT_R")]
    public void ListSeparator_BeforeAnInfixWord_IsSkipped(string written, string token)
    {
        string[] names = TokenNames($"MOVE T (I, {written} J) TO X");
        int at = Array.IndexOf(names, token);
        Assert.True(at > 0, $"'{written}' did not lex as {token}: {string.Join(' ', names)}");
        Assert.Equal("IDENTIFIER", names[at - 1]);
    }

    /// <summary>The DECIMAL-POINT IS COMMA fixed-point literal in a list region: §2023:8.3.3.3.2 SR2 puts the
    /// sign inside the literal and §2023:8.3.5 SR2 makes a comma a separator only when a space follows it, so `-1,5`, `+1,5`
    /// and `-,5` are each ONE SIGNED_DECIMALLIT token — never SIGNED_INTEGERLIT(-1) plus a contiguous `,5` that the
    /// parser assembles into a second argument. Outside every list region the sign is cut off as the operator and the
    /// unsigned literal assembles in numericLiteralCore as it always has (no SIGNED_* token).</summary>
    [Theory]
    [InlineData("COMPUTE N = FUNCTION MIN(-1,5 2)", "FNARG_LPAREN SIGNED_DECIMALLIT INTEGERLIT FNARG_RPAREN")]
    [InlineData("COMPUTE N = FUNCTION MAX(+1,5)", "FNARG_LPAREN SIGNED_DECIMALLIT FNARG_RPAREN")]
    [InlineData("COMPUTE N = FUNCTION MIN(-,5 1)", "FNARG_LPAREN SIGNED_DECIMALLIT INTEGERLIT FNARG_RPAREN")]
    [InlineData("COMPUTE N = FUNCTION MIN(3, -1,5)", "FNARG_LPAREN INTEGERLIT LIST_SEPARATOR SIGNED_DECIMALLIT FNARG_RPAREN")]
    [InlineData("COMPUTE N = 2 -1,5", "INTEGERLIT MINUS INTEGERLIT COMMA INTEGERLIT")]
    public void SignedCommaDecimal_IsOneTokenInAListRegionOnly(string src, string expectedTail)
    {
        string[] names = TokenNames(src);
        string tail = string.Join(' ', names.SkipWhile(n => n is not ("FNARG_LPAREN" or "INTEGERLIT")));
        Assert.Equal(expectedTail, tail);
    }

    /// <summary>A '(' after a ')' is never a reference paren, inside a list region or out — `MAX(T (1) (A + B))` is
    /// two arguments, and `T (1) (2:3)` a subscript list then a reference modifier written with a plain LPAREN. The
    /// parser's subscriptPart takes only REF_LPAREN, so this is what keeps a grouping paren from becoming a second
    /// subscript list.</summary>
    [Theory]
    [InlineData("COMPUTE N = FUNCTION MAX(T (1) (A + B))")]
    [InlineData("MOVE T (1) (2:3) TO X")]
    public void ParenAfterAClosingParen_IsAGroup(string src)
    {
        string[] names = TokenNames(src);
        int close = Array.IndexOf(names, "REF_RPAREN");
        Assert.Equal("LPAREN", names[close + 1]);
    }

    // ── The REPORT SECTION region: a bare SUM is the SUM CLAUSE, never the function ─────────────

    private const string ReportSectionHead = "DATA DIVISION. REPORT SECTION. RD R1. 01 TYPE DETAIL. 05 COLUMN 1 PIC 9999 ";

    /// <summary>ISO §2023:13.18.54.3 SR9: within a report description entry a SUM not preceded by FUNCTION is the SUM
    /// CLAUSE, whose addend (arithmetic-expression-1) may open with '(' — so that '(' is an arithmetic LPAREN,
    /// never a reference paren.</summary>
    [Theory]
    [InlineData("SUM (WS-K * WS-M).")]
    [InlineData("SUM OF (WS-K * WS-M).")]
    [InlineData("SUM (WS-K) WS-M.")]
    public void ReportSumClause_ParenthesisedAddend_LexesInDefaultMode(string entry)
    {
        string[] names = TokenNames(ReportSectionHead + entry);
        Assert.Contains("LPAREN", names);
        Assert.DoesNotContain("REF_LPAREN", names);
    }

    /// <summary>The OTHER arm of SR9 and of the region, which a region-blind "turn the trigger off" fix breaks:
    /// FUNCTION SUM( inside a report description entry is still the function's argument list (FNARG_LPAREN),
    /// and every §2023:8.9 ∩ §2023:8.11 word (LENGTH, RANDOM, SIGN, SUM) written keyword-omitted in the PROCEDURE DIVISION
    /// — after the REPORT SECTION has closed — still opens a reference paren for its arguments.</summary>
    [Theory]
    [InlineData(ReportSectionHead + "SOURCE FUNCTION SUM(1 2 3).", "FNARG_LPAREN")]
    [InlineData(ReportSectionHead + "SUM WS-K. PROCEDURE DIVISION. COMPUTE N = SUM(1 2 3).", "REF_LPAREN")]
    [InlineData(ReportSectionHead + "SUM WS-K. PROCEDURE DIVISION. COMPUTE N = SIGN(V).", "REF_LPAREN")]
    [InlineData(ReportSectionHead + "SUM WS-K. PROCEDURE DIVISION. COMPUTE N = LENGTH(A).", "REF_LPAREN")]
    [InlineData(ReportSectionHead + "SUM WS-K. PROCEDURE DIVISION. COMPUTE N = RANDOM(1).", "REF_LPAREN")]
    [InlineData(ReportSectionHead + "SUM WS-K. SCREEN SECTION. PROCEDURE DIVISION. COMPUTE N = SUM(1 2).", "REF_LPAREN")]
    public void ReportSumRegion_LeavesTheFunctionArmsIntact(string src, string paren)
    {
        string[] names = TokenNames(src);
        Assert.Contains(paren, names);
        if (paren == "FNARG_LPAREN") Assert.DoesNotContain("REF_LPAREN", names);
    }

    /// <summary>the region exception holds only where a clause can BEGIN. Where the entry still owes an
    /// operand — after an operator, inside a parenthesis, after the word that introduces a report clause's operand — a bare
    /// `SUM (` can only be the keyword-omitted SUM intrinsic (§2002:12.2.7.3 GR13), so its '(' is the reference paren the
    /// parser reads as its argument list; from 2014 the binder refuses that tree by §2023:13.18.54.3 SR9 (COBOL7933).</summary>
    [Theory]
    [InlineData("SOURCE SUM(1 2 3).")]
    [InlineData("SOURCE IS SUM(1 2 3).")]
    [InlineData("SOURCES ARE SUM(1 2 3).")]
    [InlineData("SOURCE WA + SUM(WB WC).")]
    [InlineData("SOURCE WA - SUM(WB WC).")]
    [InlineData("SOURCE WA * SUM(WB WC).")]
    [InlineData("SOURCE WA / SUM(WB WC).")]
    [InlineData("SOURCE WA ** SUM(WB WC).")]
    [InlineData("SOURCE (WA + SUM(WB WC)).")]
    [InlineData("SOURCE FUNCTION MAX(WA SUM(WB WC)).")]
    [InlineData("SUM OF WA + SUM(WB WC).")]
    [InlineData("SUM OF SUM(WB WC).")]
    [InlineData("SUM SUM(WB WC).")]
    [InlineData("PRESENT WHEN SUM(WB WC) > 1.")]
    [InlineData("PRESENT WHEN WA > SUM(WB WC).")]
    [InlineData("PRESENT WHEN WA = SUM(WB WC).")]
    [InlineData("PRESENT WHEN WA < SUM(WB WC).")]
    [InlineData("PRESENT WHEN WA >= SUM(WB WC).")]
    [InlineData("PRESENT WHEN WA <= SUM(WB WC).")]
    [InlineData("PRESENT WHEN WA <> SUM(WB WC).")]
    [InlineData("PRESENT WHEN WA IS GREATER THAN SUM(WB WC).")]
    [InlineData("PRESENT WHEN WA IS LESS THAN SUM(WB WC).")]
    [InlineData("PRESENT WHEN WA IS EQUAL TO SUM(WB WC).")]
    [InlineData("PRESENT WHEN WA > 1 AND SUM(WB WC) > 1.")]
    [InlineData("PRESENT WHEN WA > 1 OR SUM(WB WC) > 1.")]
    [InlineData("PRESENT WHEN NOT SUM(WB WC) > 1.")]
    [InlineData("VARYING V FROM SUM(WB WC) BY 1.")]
    [InlineData("VARYING V FROM 1 BY SUM(WB WC).")]
    public void ReportSum_WhereAnOperandIsOwed_IsTheKeywordOmittedFunction(string entry)
    {
        string[] names = TokenNames(ReportSectionHead + entry);
        int sum = Array.LastIndexOf(names, "SUM");
        Assert.Equal("REF_LPAREN", names[sum + 1]);
    }

    /// <summary>The other arm: where a clause CAN begin — after a complete operand, after a separator comma —
    /// a bare SUM is the clause keyword and its '(' opens a parenthesised addend, at every edition (§2023:13.18.54.3 SR9's
    /// reading, and the reading §2002:13.16.52.2 SR1's repeated SUM keyword leaves open).</summary>
    [Theory]
    [InlineData("SUM WA SUM (WB * WC).")]
    [InlineData("SUM WA, SUM (WB * WC).")]
    [InlineData("SOURCE WA SUM (WB * WC).")]
    [InlineData("SUM (WA) SUM (WB * WC).")]
    public void ReportSum_WhereAClauseCanBegin_IsTheClauseKeyword(string entry)
    {
        string[] names = TokenNames(ReportSectionHead + entry);
        int sum = Array.LastIndexOf(names, "SUM");
        Assert.Equal("LPAREN", names[sum + 1]);
        Assert.DoesNotContain("REF_LPAREN", names);
    }

    // ── The FUNCTION argument-list parenthesis, and the figurative ZERO it must not destroy ────────────

    /// <summary>Token names AFTER <see cref="ZeroTokenRewriter"/> — the stream the PARSER actually sees. The
    /// plain <see cref="TokenNames"/> above cannot answer a ZERO-vs-ZERO_ARITH question at all, because the
    /// rewrite is a separate post-lex pass; asking it there is how a test can look right and prove nothing.</summary>
    private static string[] RewrittenTokenNames(string src)
    {
        var lexer = new CobolLexer(new AntlrInputStream(src));
        var stream = new CommonTokenStream(lexer);
        ZeroTokenRewriter.Rewrite(stream);
        stream.Fill();
        return [.. stream.GetTokens()
            .Where(t => t.Type != TokenConstants.EOF && t.Type != CobolLexer.WS)
            .Select(t => CobolParserCore.DefaultVocabulary.GetSymbolicName(t.Type) ?? t.Type.ToString())];
    }

    /// <summary>
    /// A '(' that immediately follows <c>FUNCTION &lt;name&gt;</c> is FNARG_LPAREN, and its ')' FNARG_RPAREN
    /// (ISO §2023:8.4.3.2.3 SR6 — that paren is ALWAYS the argument list, never a grouping paren).
    /// </summary>
    /// <remarks>
    /// ⛔ THIS IS THE WHOLE OF THE MECHANISM. <c>ZeroTokenRewriter</c> converts a figurative ZERO adjacent to
    /// '(' or ')' into the arithmetic ZERO_ARITH, and an argument list is delimited by exactly those characters —
    /// so before the split, every bare ZERO argument reached the binder as class NUMERIC and
    /// <c>FUNCTION LOWER-CASE(ZERO)</c> was rejected as illegal. If someone collapses these back to
    /// LPAREN/RPAREN the rewriter silently resumes eating the figurative, the corpus golden fails on VALUES, and
    /// nothing here would have said why — hence a test at the token level, where the cause is.
    /// </remarks>
    [Theory]
    [InlineData("MOVE FUNCTION LOWER-CASE(ZERO) TO X")]
    [InlineData("COMPUTE N = FUNCTION MAX(ZERO 5)")]
    [InlineData("MOVE FUNCTION UPPER-CASE(\"abc\") TO X")]
    public void FunctionArgumentListParens_HaveTheirOwnTokenTypes(string src)
    {
        string[] names = RewrittenTokenNames(src);
        Assert.Contains("FNARG_LPAREN", names);
        Assert.Contains("FNARG_RPAREN", names);
    }

    /// <summary>A bare ZERO argument keeps its FIGURATIVE token, so the binder — which alone knows the
    /// function's §2023:15.3 argument type — decides between §2023:8.3.3.6.4 GR4's numeric and character readings.</summary>
    [Theory]
    [InlineData("MOVE FUNCTION LOWER-CASE(ZERO) TO X")]
    [InlineData("COMPUTE N = FUNCTION MAX(ZERO 5)")]      // numeric context, still figurative AT THE TOKEN
    [InlineData("COMPUTE N = FUNCTION MAX(5 ZERO)")]      // last argument: the ')' side of the same question
    public void BareZeroArgument_StaysFigurative(string src)
    {
        string[] names = RewrittenTokenNames(src);
        Assert.Contains("ZERO", names);
        Assert.DoesNotContain("ZERO_ARITH", names);
    }

    /// <summary>The converse, and the reason the paren TYPE rather than the rewriter is what changed: a
    /// GROUPING paren is still an ordinary LPAREN wherever it appears, including inside an argument list, so
    /// arithmetic ZERO keeps being rewritten exactly as before.</summary>
    [Theory]
    [InlineData("COMPUTE N = (ZERO)")]
    [InlineData("COMPUTE N = (ZERO + 3) * 2")]
    [InlineData("COMPUTE N = FUNCTION ABS((ZERO))")]
    [InlineData("COMPUTE N = FUNCTION ABS(ZERO + 1)")]
    [InlineData("COMPUTE N = FUNCTION MAX((ZERO + 2) 1)")]
    public void ArithmeticZero_IsStillRewritten(string src)
    {
        string[] names = RewrittenTokenNames(src);
        Assert.Contains("ZERO_ARITH", names);
        Assert.DoesNotContain("ZERO", names);
    }

    /// <summary>the word ALL before ZERO is §2023:8.3.3.6.2 Format 1's optional word, so the context that
    /// decides is the token BEFORE the ALL: each operand position (right, left, parenthesised, unary, ref-mod) rewrites
    /// the ZERO and keeps the ALL for the parser's <c>ALL? ZERO_ARITH</c> arm. Before, a ZERO whose left neighbour was
    /// ALL was never rewritten, and <c>1 + ALL ZERO</c> was a bare COBOL0001.</summary>
    [Theory]
    [InlineData("COMPUTE N = 1 + ALL ZERO")]
    [InlineData("COMPUTE N = ALL ZEROS + 1")]
    [InlineData("COMPUTE N = (ALL ZEROES)")]
    [InlineData("COMPUTE N = - ALL ZERO")]
    [InlineData("COMPUTE N = 2 ** ALL ZERO")]
    [InlineData("MOVE T(2:ALL ZERO) TO X")]
    public void AllZero_InAnArithmeticPosition_IsRewrittenPastTheAll(string src)
    {
        string[] names = RewrittenTokenNames(src);
        int z = Array.IndexOf(names, "ZERO_ARITH");
        Assert.True(z > 0, $"no ZERO_ARITH in [{string.Join(" ", names)}]");
        Assert.Equal("ALL", names[z - 1]);
        Assert.DoesNotContain(names, n => n is "ZERO" or "ZEROS" or "ZEROES");
    }

    /// <summary>The converse: an ALL ZERO no operator, colon or enclosing paren pair touches keeps its figurative
    /// token, so a comparison, a MOVE or an INSPECT operand still reads the figurative constant.</summary>
    [Theory]
    [InlineData("IF A = ALL ZERO")]
    [InlineData("MOVE ALL ZEROS TO A")]
    [InlineData("INSPECT A REPLACING ALL ZERO BY SPACE")]
    [InlineData("COMPUTE N = ALL ZERO")]
    [InlineData("IF (A = ALL ZERO)")]
    public void AllZero_OutsideAnArithmeticPosition_StaysFigurative(string src) =>
        Assert.DoesNotContain("ZERO_ARITH", RewrittenTokenNames(src));

    /// <summary>a sign TOUCHING the digits of the next literal is that literal's sign (§2023:8.7.1: a binary
    /// operator is "preceded by a space and followed by a space"; §2023:8.3.3.3.2 SR2: the sign is "the leftmost character of
    /// the literal"), so the ZERO before it is a list operand and keeps its figurative token, whatever the list is.</summary>
    [Theory]
    [InlineData("DISPLAY ZERO -1")]
    [InlineData("DISPLAY A ZEROS +1 B")]
    [InlineData("ADD ZERO -1 TO N")]
    [InlineData("88 C VALUE ZEROES -1.5")]
    [InlineData("88 C VALUE ALL ZERO -5")]
    [InlineData("88 C VALUE ZERO -1.5E3")]
    [InlineData("88 C VALUE ZERO -,5")]
    public void Zero_BeforeASignTouchingItsLiteral_StaysFigurative(string src) =>
        Assert.DoesNotContain("ZERO_ARITH", RewrittenTokenNames(src));

    /// <summary>The converse of the sign rule: a sign with a separator space after it IS the §2023:8.7.1 operator (the
    /// digits are not touched), and an operator on the ZERO's LEFT is an operator whatever follows.</summary>
    [Theory]
    [InlineData("COMPUTE N = ZERO - 1")]
    [InlineData("COMPUTE N = ZERO + 1")]
    [InlineData("COMPUTE N = ZERO -N")]
    [InlineData("COMPUTE N = 5 - ZERO -1")]
    [InlineData("DISPLAY 1 + ZERO")]
    public void Zero_BesideAnOperator_IsStillRewritten(string src) =>
        Assert.Contains("ZERO_ARITH", RewrittenTokenNames(src));

    /// <summary>A reference modifier written directly after a ZERO-ARGUMENT function name is delimited by
    /// FNARG parens too — the lexer cannot know the arity, which is why <c>refModPart</c> accepts both flavours
    /// — so a ZERO in one of its positions has no arithmetic paren beside it. §2023:8.4.3.3.3 SR4 makes both
    /// positions arithmetic expressions, and the rewriter's COLON arms are what keep that true.</summary>
    [Theory]
    [InlineData("MOVE FUNCTION CURRENT-DATE (ZERO:4) TO X")]
    [InlineData("MOVE FUNCTION CURRENT-DATE (2:ZERO) TO X")]
    public void RefModPositionAfterAFunctionName_RewritesZeroThroughTheColon(string src)
    {
        string[] names = RewrittenTokenNames(src);
        Assert.Contains("FNARG_LPAREN", names);
        Assert.Contains("ZERO_ARITH", names);
        Assert.DoesNotContain("ZERO", names);
    }

    private static string[] PrimedTokenNames(string src, int year, string[] declared)
    {
        var lexer = new CobolLexer(new AntlrInputStream(src));
        (TokenRetypes.None with { FreedReservedWords = declared.ToHashSet(StringComparer.Ordinal) }).PrimeLexer(lexer, WiseOwl.Cobol.Editions.EditionInfo.Of(year));
        var stream = new CommonTokenStream(lexer);
        stream.Fill();
        return [.. stream.GetTokens()
            .Where(t => t.Type != TokenConstants.EOF && t.Type != CobolLexer.WS)
            .Select(t => CobolLexer.DefaultVocabulary.GetSymbolicName(t.Type) ?? t.Type.ToString())];
    }

    /// <summary>the reference-paren trigger is narrowed PER COMPILE to the words the compile admits as
    /// user-defined words (ISO §2023:8.3.2.1 SR1: "Reserved words shall not be used as user-defined words"). A '(' after
    /// a boolean operator §2023:8.9 reserves (2002+) groups a boolean sub-expression, which §2023:8.8.2 Table 4 permits; at
    /// COBOL-85, where B-OR is a user word, the same '(' is a subscript where the program declares B-OR and else the later edition's operator's. A data-name and an intrinsic-function
    /// name (a keyword-omitted call, §2023:8.4.3.2.3 SR2 — SUM is reserved at every edition) keep their reference paren.</summary>
    [Theory]
    [InlineData("IF BZ B-OR (BW B-AND BW)", 2023, false)]
    [InlineData("IF B-NOT (BW B-XOR BZ)", 2002, false)]
    [InlineData("COMPUTE BR = BZ B-XOR (BW)", 2014, false)]
    [InlineData("IF BZ B-OR (BW B-AND BW)", 85, false)]
    [InlineData("IF BZ B-OR (BW B-AND BW)", 85, true, "B-OR")]
    [InlineData("IF BZ B-OR BT (2)", 2023, true)]
    [InlineData("COMPUTE X = SUM (1 2 3)", 2023, true)]
    public void ParenAfterAWord_OpensSubscriptOnlyWhereTheWordCanBeAName(string src, int year, bool subscript, params string[] declared)
    {
        string[] names = PrimedTokenNames(src, year, declared);
        Assert.Equal(subscript, names.Contains("REF_LPAREN"));
    }
}
