// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// ISO §2023:13.18.40.3 SR7 — "If the symbol ',' or the symbol '.' is the last symbol of character-string-1, the
/// PICTURE clause shall be the last clause of the data description entry and shall be followed immediately
/// (without an intervening separator space) by the separator period."
/// <para><b>WHY A TOKEN-LEVEL RULE, AND WHY HERE.</b> The PICMODE lexer rule (<c>PIC_STRING</c>) is the one place
/// character-string-1 is delimited, and it already decides two §2023:8.3.5 questions at its right edge: a trailing '.'
/// followed by a space is the separator period (rule 3) and backs up to become the entry's DOT, and a trailing
/// ',' or ';' followed by a space is a separator (rule 2) and backs up to be skipped. After those trims the
/// token's last symbol is ',' or '.' in exactly two situations — the separator period follows it (the legal SR7
/// shape, NIST NC125A's <c>PIC 9,9,…,9,.</c>) or a separator comma/semicolon does (<c>PIC 999,, USAGE DISPLAY.</c>,
/// <c>PIC 999., VALUE ZERO.</c>, <c>PIC 999,; VALUE ZERO.</c>) — and the second is the violation. The '.' arm is not
/// "structurally impossible": a '.' followed by ',' is an embedded
/// symbol to the greedy match. So the rule is decided from the SOURCE CHARACTERS the lexer delimited, once per
/// PICTURE clause, for every parent that writes one (data, report group and screen description entries): the
/// character immediately after character-string-1 shall be the separator period. A separator period
/// necessarily ends the entry, so "shall be the last clause" follows from "followed immediately by the
/// separator period" and needs no second test.</para>
/// </summary>
public static class PictureSeparatorPeriodRule
{
    /// <summary>Every <c>PIC_STRING</c> token in <paramref name="tokens"/> that violates SR7, judged against
    /// <paramref name="source"/>, the exact character sequence the tokens were lexed from, as COBOL2419 cited in the rule of
    /// <paramref name="edition"/>.</summary>
    public static IEnumerable<ScreenViolation> Violations(string source, IList<IToken> tokens, EditionInfo edition)
    {
        foreach (var t in tokens)
        {
            if (t.Type != CobolLexer.PIC_STRING || !ProgramText.Holds(t)
                || t.Text is not { Length: > 0 } text) continue;   // an absent debugging line is a comment
            if (text[^1] is not (',' or '.')) continue;
            if (SeparatorRule.CharAt(source, t.StopIndex + 1) == '.') continue;
            if (edition.SpacesMayPrecedePicturePeriod && text[^1] == '.' && SpacesThenPeriod(source, t.StopIndex + 1)) continue;
            yield return new(t, DiagnosticCatalog.PictureTrailingSymbolNotLast, Message(t, edition));
        }
    }

    /// <summary>⛔ COBOL-2002 ALONE LETS SPACES PRECEDE THE SEPARATOR PERIOD. §2002:13.16.38.2 SR8 says "followed immediately
    /// by the separator period", and §2002:F.2 item 101 states what that allows: "When the last symbol of a PICTURE
    /// character-string is a period or a comma, one or more spaces may precede the following separator period. It was unclear
    /// in the previous standard whether a space could precede the separator period in this context." COBOL-2014 forbids it
    /// again (§2014:13.18.40.2 SR7, "without an intervening separator space"; §2023:13.18.40.3 SR7 the same), and at COBOL-85,
    /// which F.2 calls unclear, it stays refused. The lexer reads <c>PIC ZZ9. .</c> as the character-string ZZ9. at every edition
    /// (CobolLexerBase.OnPictureString rule 4), so this is the one place the edition decides it. Only the '.' form reaches
    /// here: <c>PIC 99, .</c> is the picture 99 and a separator comma, legal at every edition, and the lexer reads it so.</summary>
    private static bool SpacesThenPeriod(string source, int index)
    {
        int i = index;
        while (SeparatorRule.CharAt(source, i) is ' ' or '\n' or '\r') i++;
        return i > index && SeparatorRule.CharAt(source, i) == '.';
    }

    /// <summary>The COBOL2419 message for one violating character-string.</summary>
    private static string Message(IToken t, EditionInfo edition)
        => $"the PICTURE character-string {t.Text} ends in the symbol '{t.Text![^1]}', so the PICTURE clause shall "
           + "be the last clause of the entry and be followed immediately, with no intervening separator, by the "
           + $"separator period ({edition.CiteRule(t.Text[^1] == ',' ? "§1985:VI.5.9.5 GR4" : "§1985:VI.5.9.5 GR5", "§2023:13.18.40.3 SR7", "§2002:13.16.38.2 SR8", "§2014:13.18.40.2 SR7")}); a comma or semicolon followed by a space is a separator "
           + $"({edition.CiteRule("§1985:IV.4.2.1 SR2", "§2023:8.3.5 rule 2", y2002: "§2002:8.3.2 SR2", y2014: "§2014:8.3.2 item 2")}), not the end of the entry. Write the clause last and end it with '.', or drop "
           + "the trailing symbol.";
}
