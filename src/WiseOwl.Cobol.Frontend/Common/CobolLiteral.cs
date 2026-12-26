// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Common;

/// <summary>The class of a quoted literal (ISO §2023:8.3.3.2 / §2023:8.3.3.4 / §2023:8.3.3.5) — what <see cref="CobolLiteral.ClassOf"/>
/// answers from the prefix. Front-end-side (no PICTURE model here); the binder maps it onto its data category.</summary>
public enum LiteralClass { Alphanumeric, National, Boolean }

/// <summary>Which of a literal's own §2023:8.3.3 syntax rules <see cref="CobolLiteral.SyntaxViolation"/> found violated: the
/// prefixed formats' content repertoire, the hexadecimal grouping, or the length.</summary>
public enum LiteralRule { Repertoire, HexGrouping, Length }

/// <summary>
/// The ONE COBOL string-literal codec (ISO/IEC 1989:2023 §2023:8.3.3.1 — the quotation-mark (<c>"…"</c>) and
/// apostrophe (<c>'…'</c>) delimiter forms are EQUAL-STANDING; the delimiters are not part of the value, and a
/// doubled OPENING delimiter inside is one embedded delimiter). National / boolean literals (<c>N"…"</c>/<c>B"…"</c>
/// and their apostrophe forms, ISO §2023:8.3.3.5/§2023:8.3.3.4) carry the prefix letter as part of the token. This single
/// codec (rearchitecture PHASE 05, Step 1) replaces the three per-layer <c>DecodeCobolString</c>/<c>DecodeString</c>
/// twins AND the hard-coded <c>'"'</c>-only guards that gate whether
/// to decode: such a guard would let an apostrophe-delimited <c>VALUE 'x'</c> fall through to raw text (DESIGN-data-model §2.8).
/// </summary>
public static class CobolLiteral
{
    /// <summary>The prefix letters a quoted literal may carry: <c>N</c> national (§2023:8.3.3.5), <c>B</c> boolean
    /// (§2023:8.3.3.4), <c>X</c> hexadecimal-format alphanumeric (§2023:8.3.3.2).</summary>
    /// <remarks>
    /// ⛔ ONE LIST, read by both <see cref="IsStringLiteral"/> and <see cref="Decode"/>. It was written down in
    /// both of them, and BOTH copies omitted <c>X</c> — so a hexadecimal literal was neither recognised as a
    /// literal nor decoded as one, and every caller that pairs those two methods (all of them) mishandled it in
    /// two different ways at once. Adding a prefix is now an edit to this string.
    /// </remarks>
    private const string PrefixLetters = "NnBbXx";

    /// <summary>The prefix as WRITTEN, upper-cased — <c>""</c>, <c>"N"</c>, <c>"B"</c>, <c>"X"</c>, <c>"NX"</c>
    /// or <c>"BX"</c> — and the quoted body; null when <paramref name="raw"/> is not a quoted literal.</summary>
    private static (string Prefix, string Body)? SplitLiteral(string raw)
    {
        int open = OpeningDelimiterAt(raw);
        if (open < 0) return null;
        string body = raw[open..];
        // ⛔ ONE literal, WELL-FORMED: the former first/last-character test answered "a literal" for
        // `"A"&"B"` (a concatenation's source text) and Decode then produced `A"&"B`. Inside the delimiters an
        // embedded delimiter shall be doubled (§2023:8.3.3.2.3 SR3), so an undoubled one before the end is not this literal.
        if (body.Length < 2 || body[^1] != body[0]) return null;
        char d = body[0];
        for (int i = 1; i < body.Length - 1; i++)
            if (body[i] == d) { if (i + 1 < body.Length - 1 && body[i + 1] == d) i++; else return null; }
        return (raw[..open].ToUpperInvariant(), body);
    }

    /// <summary>The index of the OPENING DELIMITER of the delimited literal <paramref name="raw"/> begins — the length of
    /// its prefix (0 for <c>"…"</c>, 1 for <c>N"…"</c> / <c>B"…"</c> / <c>X"…"</c>, 2 for <c>NX"…"</c> / <c>BX"…"</c>) —
    /// or -1 when <paramref name="raw"/> does not open one. Whether a closing delimiter follows is not asked here.</summary>
    private static int OpeningDelimiterAt(string raw) =>
        // ⛔ THE TWO-LETTER PREFIXES ARE TESTED FIRST, AND THE ORDER IS THE WHOLE CORRECTNESS ARGUMENT
        // (fix-queue R03). `NX"…"` is §2023:8.3.3.5.2 Format 2 (hexadecimal-national) and `BX"…"` is §2023:8.3.3.4.2
        // Format 2 (hexadecimal-boolean). Both open with a letter that is ALSO a single-letter prefix, so a
        // single-letter test running first sees `N` followed by `X` rather than a quote, concludes "not a
        // literal", and hands back the raw source text — which is precisely how the token would degrade.
        raw.Length >= 3 && raw[0] is 'N' or 'n' or 'B' or 'b' && raw[1] is 'X' or 'x' && raw[2] is '"' or '\'' ? 2
        : raw.Length >= 2 && PrefixLetters.Contains(raw[0]) && raw[1] is '"' or '\'' ? 1
        : raw.Length >= 1 && raw[0] is '"' or '\'' ? 0
        : -1;

    /// <summary>True when <paramref name="raw"/> opens a delimited literal and never closes it — the text of a literal
    /// TOKEN the line ended inside. The general formats close every alphanumeric, boolean and national
    /// literal (ISO §2023:8.3.3.2.2, §2023:8.3.3.4.2, §2023:8.3.3.5.2), and one may stay open at a line's end only when a continuation
    /// line continues it (§2023:6.3.5 SR1, §2023:6.4.2), which the reference-format stage has already joined; the lexer still makes
    /// such a literal ITS token (CobolLexer.g4 STR_BODY), and this is the question that tells the two apart. Read left to
    /// right as the lexer reads it, a doubled delimiter being one embedded delimiter (§2023:8.3.3.2.3 SR3): <c>"AB""</c> is
    /// open, <c>"AB"</c> is closed. Not a well-formedness test: text with an undoubled delimiter before its end
    /// (<c>"A"&amp;"B"</c>) is not one literal, closed or open, and answers false.</summary>
    public static bool IsUnterminated(string raw)
    {
        int open = OpeningDelimiterAt(raw);
        if (open < 0) return false;
        char d = raw[open];
        for (int i = open + 1; i < raw.Length; i++)
            if (raw[i] == d) { if (i + 1 < raw.Length && raw[i + 1] == d) i++; else return false; }
        return true;
    }

    /// <summary>True when <paramref name="raw"/> is a quoted literal in EITHER ISO delimiter, optionally with an
    /// <c>N</c>/<c>B</c>/<c>X</c> prefix letter. This is the delimiter-agnostic replacement for the former
    /// <c>raw[0] == '"'</c> guards.</summary>
    /// <remarks>
    /// A HEXADECIMAL literal answers true, because §2023:8.3.3.2 makes it one FORM of an alphanumeric literal rather
    /// than a separate kind of thing. Every caller pairs this with <see cref="Decode"/>, so the two agreeing is
    /// what makes <c>VALUE ALL X"41"</c> initialize to <c>AAAA</c> instead of to the characters <c>ALLX</c>.
    /// </remarks>
    public static bool IsStringLiteral(string raw) => SplitLiteral(raw) is not null;

    /// <summary>True when <paramref name="raw"/> is a ZERO-LENGTH LITERAL — ISO §2023:3.178, "alphanumeric, boolean, or
    /// national literal that contains zero characters". The test is the standard's own structural one (§2023:8.3.3.1:
    /// "If the opening and closing delimiters are contiguous, the length of the literal is zero"), asked of the
    /// quoted body AFTER the prefix letters, so every spelling the four formats admit — <c>""</c>, <c>''</c>,
    /// <c>N""</c>, <c>B""</c>, <c>X""</c>, <c>NX""</c>, <c>BX""</c> — answers true and nothing else does.
    /// <para>⛔ NOT <c>Decode(raw).Length == 0</c>: <see cref="Decode"/> yields the empty string for an ILL-FORMED
    /// hexadecimal literal too (<c>X"414"</c> — the §2023:8.3.3.2.3 SR6 grouping violation <see cref="HexGroupViolation"/>
    /// reports), so that spelling of the question would answer "zero-length" for a literal that is not one, and the
    /// several syntax rules that forbid a zero-length literal (§2023:14.9.37.3 SR13, §2023:12.3.7.3 SR11, …) would report the
    /// wrong rule.</para></summary>
    public static bool IsZeroLength(string raw) => SplitLiteral(raw) is { Body.Length: 2 };

    /// <summary>The CLASS of a quoted literal by its PREFIX — ISO §2023:8.3.3.2 (<c>"…"</c> / <c>X"…"</c> alphanumeric),
    /// §2023:8.3.3.5 (<c>N"…"</c> / <c>NX"…"</c> national), §2023:8.3.3.4 (<c>B"…"</c> / <c>BX"…"</c> boolean) — or
    /// <see langword="null"/> when <paramref name="raw"/> is not a quoted literal. ⛔ THE ONE CLASSIFIER:
    /// the VALUE-clause validator computed the class from <c>raw[0]</c>/<c>raw[1]</c> and so refused the
    /// Format-2 hexadecimal spellings (<c>NX"…"</c>, <c>BX"…"</c>) and every <c>ALL literal</c>; the ALL-figurative
    /// binder tested two token kinds of four. Both ask this now.</summary>
    public static LiteralClass? ClassOf(string raw) => SplitLiteral(raw) is { } lit ? ClassOfPrefix(lit.Prefix) : null;

    /// <summary>The class and format of a delimited literal TOKEN by its written prefix — the question
    /// <see cref="ClassOf"/> and <see cref="IsHexadecimalFormat"/> answer, asked of a token the lexer made one of its four
    /// quoted-literal tokens, so it opens a delimiter by construction but may not close one (an open literal is the
    /// token of a line that ends inside it, COBOL5563, and the bind still reads it). The class is the
    /// prefix's whether or not the literal closes, as the lexer's token kind is. ⛔ The one reader of the parser's
    /// <c>quotedLiteral</c> node asks this (<c>Parsing.QuotedLiteral</c>); text that opens no delimiter
    /// is no such token and throws.</summary>
    public static (LiteralClass Class, bool Hexadecimal) FormOfToken(string token)
    {
        int open = OpeningDelimiterAt(token);
        if (open < 0)
            throw new System.ArgumentException($"'{token}' opens no delimited literal, so it is no quoted-literal token", nameof(token));
        string prefix = token[..open].ToUpperInvariant();
        return (ClassOfPrefix(prefix), IsHexadecimalPrefix(prefix));
    }

    /// <summary>The class a written prefix (upper-cased) gives its literal: <c>N</c>/<c>NX</c> national (§2023:8.3.3.5.1),
    /// <c>B</c>/<c>BX</c> boolean (§2023:8.3.3.4.1), none or <c>X</c> alphanumeric (§2023:8.3.3.2.1).</summary>
    private static LiteralClass ClassOfPrefix(string prefix) => prefix switch
    {
        "N" or "NX" => LiteralClass.National,
        "B" or "BX" => LiteralClass.Boolean,
        _ => LiteralClass.Alphanumeric,
    };

    /// <summary>Whether a written prefix (upper-cased) is a hexadecimal format's: <c>X</c>, <c>NX</c> or <c>BX</c>.</summary>
    private static bool IsHexadecimalPrefix(string prefix) => prefix is "X" or "NX" or "BX";

    /// <summary>True when <paramref name="raw"/> is written in a HEXADECIMAL FORMAT — <c>X"…"</c> (§2023:8.3.3.2 Format 2),
    /// <c>NX"…"</c> (§2023:8.3.3.5.2 Format 2) or <c>BX"…"</c> (§2023:8.3.3.4.2 Format 2). ⛔ THE ONE hexadecimal-format question,
    /// asked of the parsed PREFIX (the classifier's own) and never of a second <c>text[0] is 'X'</c> test: the rules
    /// that treat a hexadecimal literal apart from its decoded characters (§2023:12.3.7.3 SR19 and SR26 — a currency literal
    /// "in hexadecimal format") need the FORM, which the decoded characters cannot tell.</summary>
    public static bool IsHexadecimalFormat(string raw) => SplitLiteral(raw) is { } lit && IsHexadecimalPrefix(lit.Prefix);

    /// <summary>True when <paramref name="raw"/> opens a delimited literal with an APOSTROPHE — <c>'…'</c>, <c>X'…'</c>,
    /// <c>N'…'</c>, <c>NX'…'</c>, <c>B'…'</c>, <c>BX'…'</c> — closed or not. ⛔ THE ONE delimiter question, asked of the
    /// opening delimiter the prefix scan finds (<see cref="OpeningDelimiterAt"/>) and never of a second <c>raw[0]</c> test:
    /// "Either an apostrophe or a quotation mark may be used as the quotation symbol character in opening and closing
    /// delimiters" (§2023:8.3.5 SR5), a COBOL-2002 introduction (§2002:F.2 item 3, "Apostrophe as quotation symbol"),
    /// and the closing delimiter is the opening one's twin, so the opening one decides.</summary>
    public static bool IsApostropheDelimited(string raw) => OpeningDelimiterAt(raw) is >= 0 and var open && raw[open] == '\'';

    /// <summary>If <paramref name="raw"/> is the figurative <c>ALL literal</c> form (a VALUE / level-88 operand
    /// text), the RAW literal after ALL — still prefixed, so <see cref="ClassOf"/> and <see cref="Decode"/> apply
    /// to it; otherwise <see langword="null"/>.</summary>
    public static string? AllLiteralRaw(string raw)
    {
        string t = raw.TrimStart();
        if (t.Length < 3 || !CobolKeywords.StartsWith(t, "ALL")) return null;
        string rest = t[3..].TrimStart();
        return IsStringLiteral(rest) ? rest : null;
    }

    /// <summary>Decode a <c>STRINGLIT</c> (or an <c>N</c>/<c>B</c>/<c>X</c>-prefixed national, boolean or
    /// HEXADECIMAL literal) to its character value; returns <paramref name="raw"/> unchanged when it is not a
    /// quoted literal. Unwraps either delimiter and collapses a doubled opening delimiter to one embedded
    /// delimiter (§2023:8.3.3.1). Body ported verbatim from the retired <c>EmitText.DecodeCobolString</c> twin.</summary>
    /// <remarks>
    /// ⛔ THE <c>X</c> ARM IS THE FOURTH COPY OF A DISPATCH DA3 FOUND THREE OF, and it belongs here rather than
    /// at the call sites. This decoder handled the <c>N</c> and <c>B</c> prefixes and silently returned a
    /// hexadecimal literal AS ITS OWN SOURCE TEXT, so every caller that did not separately think to call
    /// <see cref="DecodeHex"/> got the characters <c>X"4142"</c> where the standard gives <c>AB</c>. The VALUE
    /// path was exactly such a caller: <c>01 B PIC X(2) VALUE X"4142"</c> initialized the item to <c>X"</c> — the
    /// literal's source text, truncated to the picture — with no diagnostic, while <c>MOVE X"4142" TO B</c>
    /// correctly stored <c>AB</c>. Silent data corruption, and the two paths disagreed with each other.
    /// <para>
    /// Adding a hex arm at <c>ValueInitializer</c> would have made it the fifth copy. §2023:8.3.3.2 makes a
    /// hexadecimal literal one FORM of an alphanumeric literal, not a separate kind of thing, so the decoder that
    /// owns "literal text → characters" owns this too (<c>feedback_one_rule_one_place</c>).
    /// </para>
    /// <para>
    /// ⚠ Delegation is keyed on the parsed prefix from <see cref="SplitLiteral"/>, never on a leading <c>X</c>
    /// alone: <see cref="DecodeHex"/> returns the empty string for anything it does not recognise, so a bare
    /// prefix test would turn an ordinary unquoted word beginning with X — which this method contracts to return
    /// unchanged — into "".
    /// </para>
    /// </remarks>
    public static string Decode(string raw)
    {
        if (SplitLiteral(raw) is not { } lit) return raw;
        if (lit.Prefix == "X") return DecodeHex(raw);
        // §2023:8.3.3.5.2 Format 2 — hexadecimal-national. §2023:8.3.3.5.3 SR5 makes the digits-per-national-character an
        // IMPLEMENTOR choice, and D-N1 stores one UTF-16 code unit per national position, so that number is FOUR;
        // §2023:8.3.3.5.4 GR4 then gives each national character the bit configuration of one such group.
        if (lit.Prefix == "NX") return DecodeHexGroups(lit.Body[1..^1], 4);
        // §2023:8.3.3.4.2 Format 2 — hexadecimal-boolean. §2023:8.3.3.4.4 GR5 spells the mapping out digit by digit
        // ("'0' is B\"0000\" … 'F' is B\"1111\""), i.e. each hexadecimal digit IS four boolean characters, and a
        // boolean item stores those as the '0'/'1' characters of the D-B1 bit-string world.
        if (lit.Prefix == "BX")
        {
            if (!IsInRepertoire(lit.Body[1..^1])) return "";   // §2023:8.3.3.4.3 SR3 — reported by RepertoireViolation
            var sb = new System.Text.StringBuilder(lit.Body.Length * 4);
            foreach (char c in lit.Body[1..^1])
                sb.Append(System.Convert.ToString(System.Convert.ToInt32(c.ToString(), 16), 2).PadLeft(4, '0'));
            return sb.ToString();
        }
        char q = lit.Body[0];
        return lit.Body[1..^1].Replace(new string(q, 2), q.ToString());
    }

    /// <summary>
    /// ⭐ THE §2023:8.3.3 HEXADECIMAL GROUPING RULE, for all three literal forms — a message naming the offending
    /// clause, or <see langword="null"/> when the literal is well formed or is not a hexadecimal literal at all.
    /// </summary>
    /// <remarks>
    /// Three formats state this rule and they do NOT state the same rule (fix-queue R03):
    /// <list type="bullet">
    /// <item><c>X"…"</c> — §2023:8.3.3.2.3 <b>r6</b>: groups of the implementor's digits-per-alphanumeric-character,
    /// which is TWO (one byte per character).</item>
    /// <item><c>NX"…"</c> — §2023:8.3.3.5.3 <b>r5</b>: the same sentence for national, and D-N1 stores one UTF-16 code
    /// unit per national position, so it is FOUR.</item>
    /// <item><c>BX"…"</c> — §2023:8.3.3.4.3 <b>r3</b> says only "Hexadecimal-digit-1 shall be a hexadecimal digit".
    /// <b>There is NO grouping rule</b>, because §2023:8.3.3.4.4 GR5 maps each digit individually to four boolean
    /// characters. Any digit count is well formed, so this returns null for BX always — writing a group check
    /// for it "for symmetry" would reject legal source.</item>
    /// </list>
    /// <para>
    /// ⛔ AN ILL-FORMED HEX LITERAL MUST NOT DECODE TO THE EMPTY STRING WITH NO DIAGNOSTIC — <c>X"414"</c> and
    /// <c>NX"041"</c> would both make <c>FUNCTION LENGTH</c> answer 1, silently, on source the standard rejects. The
    /// decoders return "" for a malformed shape and every caller takes that as the value, so this rule screens it first.
    /// </para>
    /// </remarks>
    /// <param name="dialectLevel">The compile edition, whose own rule the message cites (kb/Work PB7377).</param>
    public static string? HexGroupViolation(string raw, int dialectLevel)
    {
        if (SplitLiteral(raw) is not { } lit || RepertoireViolation(raw, dialectLevel) is not null) return null;
        var edition = EditionInfo.Of(dialectLevel);
        (int per, string clause) = lit.Prefix switch
        {
            "X" => (2, edition.Cite("§2023:8.3.3.2.3 SR6", "§2023:8.3.3.2.3 SR6", y2002: "§2002:8.3.1.2.1.2 SR6", y2014: "§2014:8.3.1.2.1.2 SR6")),
            "NX" => (4, edition.Cite("§2023:8.3.3.5.3 SR5", "§2023:8.3.3.5.3 SR5", y2002: "§2002:8.3.1.2.4.2 SR5", y2014: "§2014:8.3.1.2.4.2 SR5")),
            _ => (0, ""),      // BX has no grouping rule; every other prefix is not hexadecimal at all
        };
        if (per == 0) return null;
        int n = lit.Body.Length - 2;
        return n % per == 0 ? null
            : $"has {n} hexadecimal digit(s), which is not a whole number of {per}-digit groups — {clause} "
              + $"requires each hexadecimal character sequence to be {per} digits";
    }

    /// <summary>
    /// ⭐ A LITERAL'S OWN SYNTAX RULES, ASKED IN THEIR ONE ORDER — the first violated of <see cref="RepertoireViolation"/>,
    /// <see cref="HexGroupViolation"/> and <see cref="LengthViolation"/>, or <see langword="null"/>. Content outside the
    /// repertoire has no digit count to group, and a malformed hexadecimal literal has no value to measure, so the first
    /// violation is the one to report. Every consumer that meets a literal TOKEN asks this, never the three predicates:
    /// <c>LiteralScreen</c>, which walks the unit's tree and each compiler-directive operand's fragment — lexed apart
    /// from the unit and so never on that tree — and nothing else.
    /// </summary>
    public static (LiteralRule Rule, string Message)? SyntaxViolation(string raw, int dialectLevel) =>
        RepertoireViolation(raw, dialectLevel) is { } repertoire ? (LiteralRule.Repertoire, repertoire)
        : HexGroupViolation(raw, dialectLevel) is { } grouping ? (LiteralRule.HexGrouping, grouping)
        : LengthViolation(raw, dialectLevel) is { } length ? (LiteralRule.Length, length)
        : null;

    /// <summary>Whether a literal's content breaks its own format (<see cref="RepertoireViolation"/>, <see cref="HexGroupViolation"/>), so
    /// that it denotes no value: <c>X"GG"</c> decodes to nothing and is no zero-length literal. <see cref="SyntaxViolation"/> reports it,
    /// and no rule about a value or its length can be decided for it.</summary>
    public static bool HasNoValue(string raw) => RepertoireViolation(raw, 2023) is not null || HexGroupViolation(raw, 2023) is not null;

    /// <summary>A literal as a diagnostic quotes it: whole when short, else its first and last few characters — an
    /// over-long literal is by definition too long to quote whole.</summary>
    public static string Abbreviated(string raw) => raw.Length <= 40 ? raw : raw[..24] + "…" + raw[^8..];

    /// <summary>
    /// ⭐ THE §2023:8.3.3 CONTENT-REPERTOIRE RULE of the four prefixed formats whose content is not free text — a message
    /// naming the offending character and clause, or <see langword="null"/> when the content is within the format's
    /// repertoire or <paramref name="raw"/> is not such a literal.
    /// </summary>
    /// <remarks>
    /// <list type="bullet">
    /// <item><c>X"…"</c> — §2023:8.3.3.2.3 SR5: "Hex-character-sequence-1 shall be composed of hexadecimal digits".</item>
    /// <item><c>NX"…"</c> — §2023:8.3.3.5.3 SR4: the same sentence for hexadecimal-national.</item>
    /// <item><c>BX"…"</c> — §2023:8.3.3.4.3 SR3: "Hexadecimal-digit-1 shall be a hexadecimal digit".</item>
    /// <item><c>B"…"</c> — §2023:8.3.3.4.3 SR2: "Boolean-character-1 shall be a boolean character, '0' or '1'".</item>
    /// </list>
    /// <para>⛔ THE LEXER DOES NOT DECIDE THIS, AND MUST NOT. Were its bodies to spell each repertoire, a body
    /// outside it would not be a literal at all and would fall back to IDENTIFIER + Format 1 literal — a silent wrong answer
    /// beside a data item of the prefix's name. Every prefixed body is any quoted content (CobolLexer.g4
    /// HEX_BODY), and this rule is asked of every literal token by <c>LiteralScreen</c>. It PRECEDES the
    /// grouping rule: a non-hexadecimal sequence has no digit count to group, so <see cref="HexGroupViolation"/>
    /// declines such a literal, and every decoder answers "" for it (<see cref="IsInRepertoire"/>).</para>
    /// </remarks>
    /// <param name="dialectLevel">The compile edition, whose own rule the message cites (kb/Work PB7377). The four formats
    /// begin in COBOL-2002, so a COBOL-85 compilation meets them only beside their introduction gate, and the 2023 rule is cited.</param>
    public static string? RepertoireViolation(string raw, int dialectLevel)
    {
        if (SplitLiteral(raw) is not { } lit) return null;
        var edition = EditionInfo.Of(dialectLevel);
        string Rule(string y2023, string y2002, string y2014) => edition.Cite(y2023, y2023, y2002: y2002, y2014: y2014);
        (bool hex, string clause, string repertoire) = lit.Prefix switch
        {
            "X" => (true, Rule("§2023:8.3.3.2.3 SR5", "§2002:8.3.1.2.1.2 SR5", "§2014:8.3.1.2.1.2 SR5"), "hexadecimal digits"),
            "NX" => (true, Rule("§2023:8.3.3.5.3 SR4", "§2002:8.3.1.2.4.2 SR4", "§2014:8.3.1.2.4.2 SR4"), "hexadecimal digits"),
            "BX" => (true, Rule("§2023:8.3.3.4.3 SR3", "§2002:8.3.1.2.3.2 SR3", "§2014:8.3.1.2.3.2 SR3"), "hexadecimal digits"),
            "B" => (false, Rule("§2023:8.3.3.4.3 SR2", "§2002:8.3.1.2.3.2 SR2", "§2014:8.3.1.2.3.2 SR2"), "the boolean characters '0' and '1'"),
            _ => (false, "", ""),   // Format 1 alphanumeric and national: any character is content
        };
        if (clause.Length == 0) return null;
        string content = lit.Body[1..^1];
        int bad = FirstOutsideRepertoire(content, hex);
        return bad < 0 ? null
            : $"contains '{content[bad]}' — {clause} admits only {repertoire} between its delimiters";
    }

    /// <summary>The index of the first character of <paramref name="content"/> outside the hexadecimal digits
    /// (<paramref name="hex"/>; §2023:3.98: 0–9 and A–F, "where the letters A-F are equivalent to the letters a-f") or the
    /// boolean characters '0'/'1'; -1 when none.</summary>
    private static int FirstOutsideRepertoire(string content, bool hex)
    {
        for (int i = 0; i < content.Length; i++)
            if (!(hex ? char.IsAsciiHexDigit(content[i]) : content[i] is '0' or '1')) return i;
        return -1;
    }

    /// <summary>True when every character of <paramref name="digits"/> is a hexadecimal digit — the precondition every
    /// hexadecimal decoder checks before converting, so a literal <see cref="RepertoireViolation"/> reports decodes to
    /// "" (the malformed-literal posture <see cref="HexGroupViolation"/> established) rather than throwing.</summary>
    private static bool IsInRepertoire(string digits) => FirstOutsideRepertoire(digits, hex: true) < 0;

    /// <summary>The largest number of character positions a literal of ANY of the three classes may hold, and the
    /// largest a concatenation expression may produce, in the 2023 text: ISO §2023:8.3.3.2.3 SR1 (alphanumeric),
    /// §2023:8.3.3.4.3 SR1 (boolean) and §2023:8.3.3.5.3 SR1 (national) each print "shall be less than or equal to 8,191 …
    /// character positions", and §2023:8.8.3.2 SR2–SR4 print the same bound for the value a concatenation results in. Four
    /// rules, one number, one symbol. The edition's own bound is <see cref="MaxPositions"/>.</summary>
    public const int MaxLiteralPositions = 8191;

    /// <summary>The bound below the edition that relaxed it — 160 character positions. THE EDGE IS QUOTED
    /// (docs/VERSION_CHANGE_REFERENCE.md row 7.43): §1985:IV.4.2.2.2.1 allows "nonnumeric literals
    /// of 1 through 160 characters", §2002:8.3.1.2.1.2 SR1 bounds a literal at "less than or equal to 160 alphanumeric
    /// character positions", and §2014:8.3.1.2.1.2 SR1 at 8,191, §2014:E.3 item 15 recording the increase "from 160
    /// character positions to 8,191 character positions".</summary>
    public const int MaxLiteralPositionsBeforeRelaxation = 160;

    /// <summary>⭐ THE EDITION-KEYED LITERAL BOUND, in one place beside <see cref="CobolWordRule.MaxLength"/>: how many
    /// character positions a literal (and a concatenation's result) of <paramref name="dialectLevel"/> may hold —
    /// <see cref="MaxLiteralPositions"/> where the relaxation is in force, <see cref="MaxLiteralPositionsBeforeRelaxation"/>
    /// before it. The EDGE is the one the construct registry row <see cref="Constructs.LiteralLength81912014"/> carries
    /// (<see cref="ConstructRegistry.IsAvailable"/>), so the number of the edition and the matrix that samples it can
    /// never name different editions. A relaxation, not an introduction: a longer literal is a length error at the older
    /// edition, so it draws the length rule's own code, also under <c>--permissive</c> (the word-length ceiling's posture).</summary>
    public static int MaxPositions(int dialectLevel) =>
        ConstructRegistry.IsAvailable(EditionInfo.Of(dialectLevel), Constructs.LiteralLength81912014)
            ? MaxLiteralPositions : MaxLiteralPositionsBeforeRelaxation;

    /// <summary>The bound as the standard prints it ("8,191"), culture-invariant so a diagnostic reads the same on every
    /// machine.</summary>
    public static string MaxPositionsText(int dialectLevel) => Text(MaxPositions(dialectLevel));

    private static string Text(int positions) =>
        positions.ToString("N0", System.Globalization.CultureInfo.InvariantCulture);

    /// <summary>The tail every length message shares: empty where the 2023 text's bound is in force; before it, the edition
    /// whose shorter bound it is and where the 2023 text's bound begins (<c> at COBOL-85 (8,191 from COBOL-2014)</c>), so the
    /// diagnostic says why a literal ISO/IEC 1989:2023 allows is refused.</summary>
    public static string BoundProvenance(int dialectLevel) =>
        MaxPositions(dialectLevel) == MaxLiteralPositions ? ""
            : $" at COBOL-{dialectLevel} ({Text(MaxLiteralPositions)} from COBOL-{RelaxedIn})";

    /// <summary>The edition from which <see cref="MaxLiteralPositions"/> is the bound — the registry row's own edge.</summary>
    private static int RelaxedIn { get; } = ConstructRegistry.Find(Constructs.LiteralLength81912014)!.IntroducedIn;

    /// <summary>
    /// ⭐ THE §2023:8.3.3 LITERAL LENGTH RULE, for all three classes and every format of each — a message naming the
    /// offending clause, or <see langword="null"/> when the literal is within bounds or is not a quoted literal.
    /// </summary>
    /// <remarks>
    /// The measure is the literal's VALUE in character positions of its class ("excluding the separators that
    /// delimit the literal" — and so excluding the prefix letters, and counting a doubled embedded delimiter as the
    /// one character it denotes): <c>X"4142"</c> is two alphanumeric positions, <c>NX"00410042"</c> two national
    /// ones, and <c>BX"F"</c> FOUR boolean ones, because §2023:8.3.3.4.4 GR5 maps each hexadecimal digit to four boolean
    /// characters. That is exactly what <see cref="Decode"/> yields, so the rule asks the one codec.
    /// <para>A malformed hexadecimal literal (<see cref="HexGroupViolation"/>) decodes to nothing and is reported
    /// under that rule; its length is not separately judged.</para>
    /// </remarks>
    public static string? LengthViolation(string raw, int dialectLevel)
    {
        // Fast path for the overwhelmingly common short literal (this is asked of EVERY literal token): no format but
        // BX"…" decodes to more positions than it has source characters, and BX"…" gives four boolean characters per
        // digit — so a token this short cannot exceed the edition's bound, and no decode is allocated for it.
        if (raw.Length <= MaxLiteralPositionsBeforeRelaxation / 4) return null;   // under the lowest bound's quarter: no lookup
        int max = MaxPositions(dialectLevel);
        if (raw.Length <= max / 4 || (raw.Length <= max && raw[0] is not ('B' or 'b'))) return null;
        if (ClassOf(raw) is not { } cls) return null;
        int positions = Decode(raw).Length;
        if (positions <= max) return null;
        (string name, string clause) = cls switch
        {
            LiteralClass.National => ("national", EditionInfo.Of(dialectLevel).CiteFrom2002("§2002:8.3.1.2.4.2 SR1",
                "§2023:8.3.3.5.3 SR1", y2014: "§2014:8.3.1.2.4.2 SR1")),
            LiteralClass.Boolean => ("boolean", EditionInfo.Of(dialectLevel).CiteFrom2002("§2002:8.3.1.2.3.2 SR1",
                "§2023:8.3.3.4.3 SR1", y2014: "§2014:8.3.1.2.3.2 SR1")),
            // 1985 has the alphanumeric (nonnumeric) literal only; the boolean and national classes begin later (kb/Work PB4950).
            _ => ("alphanumeric", EditionInfo.Of(dialectLevel).Cite("§1985:IV.4.2.2.2.1", "§2023:8.3.3.2.3 SR1",
                y2002: "§2002:8.3.1.2.1.2 SR1",
                y2014: "§2014:8.3.1.2.1.2 SR1")),
        };
        return $"is {positions} {name} character positions long — {clause} limits {(cls == LiteralClass.Alphanumeric ? "an" : "a")} {name} literal to "
            + $"{MaxPositionsText(dialectLevel)}{BoundProvenance(dialectLevel)}";
    }

    /// <summary>Decode <paramref name="digits"/> as groups of <paramref name="perChar"/> hexadecimal digits, one
    /// character per group — the §2023:8.3.3.5.4 GR4 hexadecimal-national mapping, and the shape §2023:8.3.3.2's
    /// alphanumeric hex form uses with <paramref name="perChar"/> = 2 (§2023:8.3.3.2.4 GR4 — "each of which has the bit
    /// configuration specified by one occurrence of hex-character-sequence-1"). A two-digit group is the alphanumeric
    /// character whose DISPLAY byte has that bit configuration, so it is imaged by the ONE storage-byte law
    /// (<see cref="StorageByte.ToChar"/>): <c>X"FF"</c> is the byte 0xFF, i.e. U+FFFF, the native HIGH-VALUE and the same
    /// character a binary or packed item's byte 0xFF has through a REDEFINES; a four-digit group is the
    /// national character whose UTF-16 code unit is that value — VERBATIM, including a group with no corresponding
    /// character (a surrogate half D800–DFFF, a noncharacter FFFE/FFFF), the result §2023:8.3.3.5.4 GR5 leaves to the
    /// implementor ("The implementor defines the result of specifying a hex-character-sequence-1 for which no
    /// corresponding character in that coded character set exists"): one character position, no diagnostic, no
    /// exception condition (docs/CONFORMANCE.md DOC-A.1-97). A trailing partial group violates
    /// §2023:8.3.3.5.3 SR5 (and a non-hexadecimal digit §2023:8.3.3.5.3 SR4 / §2023:8.3.3.2.3 SR5) and yields the empty string:
    /// the literal screen reports the violation (<see cref="HexGroupViolation"/>, <see cref="RepertoireViolation"/>),
    /// so a malformed literal has no value to produce.</summary>
    private static string DecodeHexGroups(string digits, int perChar)
    {
        if (digits.Length == 0) return "";                       // §2023:8.3.3.5.4 GR4 — zero-length is legal
        if (digits.Length % perChar != 0 || !IsInRepertoire(digits)) return "";
        var chars = new char[digits.Length / perChar];
        for (int i = 0; i < chars.Length; i++)
        {
            int unit = Convert.ToInt32(digits.Substring(i * perChar, perChar), 16);
            chars[i] = perChar == 2 ? StorageByte.ToChar((byte)unit) : (char)unit;
        }
        return new string(chars);
    }

    /// <summary>Decode an <c>X"…"</c>/<c>X'…'</c> hexadecimal-format alphanumeric literal (ISO §2023:8.3.3.2 —
    /// each pair of hexadecimal digits is one character) to its character value; an odd digit count or a non-hexadecimal
    /// digit (both reported by the literal screen) yields the empty string. The
    /// ONE hex decoder (P10 Step 14), reached through <see cref="Decode"/> by every literal consumer — the INVOKE
    /// method name (<c>InvokeOperandRules.OoMethodNameOf</c>, which once kept a private copy that read NX"…" as alphanumeric
    /// hex) included — and by the §2023:8.8.3 concatenation fold.</summary>
    public static string DecodeHex(string raw)
        => SplitLiteral(raw) is { Prefix: "X" } lit ? DecodeHexGroups(lit.Body[1..^1], 2) : "";

    /// <summary>The value of the digits between an <c>X"…"</c> literal's delimiters, or <see langword="null"/> when they
    /// are not an even number of hexadecimal digits — the same pair-to-character mapping as <see cref="DecodeHex"/> for a
    /// consumer (the COPY library-text name, §2023:7.2.3.3) that holds the content apart from its delimiters.</summary>
    public static string? DecodeHexDigits(string digits)
        => digits.Length % 2 != 0 || !IsInRepertoire(digits) ? null : DecodeHexGroups(digits, 2);

    /// <summary>If <paramref name="raw"/> is the figurative <c>ALL "literal"</c> / <c>ALL 'literal'</c> form (a
    /// VALUE / level-88 operand text), the decoded literal; otherwise <see langword="null"/> (e.g. <c>ALL ZEROS</c>,
    /// a figurative word, is handled elsewhere). The decoded twin of <see cref="AllLiteralRaw"/> and NOT a second
    /// copy of its test (the ALL prefix was parted in seven places and no two of them the same
    /// way): tolerant of whether the front-end preserved the space between <c>ALL</c> and the literal, and
    /// delimiter-agnostic (the former <c>'"'</c>-only guard was the miscompile) because that ONE test is.</summary>
    public static string? AllLiteralText(string raw) => AllLiteralRaw(raw) is { } lit ? Decode(lit) : null;
}
