// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ EACH EDITION'S FORBIDDEN CURRENCY-SYMBOL SET IS THE LIST ITS RULE PRINTS. The compiler held ONE
/// list, the 2023 one, at every edition, so COBOL-85 refused <c>CURRENCY SIGN IS "E"</c> and accepted <c>"m"</c>.
/// <see cref="CurrencySymbolExclusion"/> is the one home of the rows; this test reads each row's letters and special
/// characters back out of the rule's own words, quoted below exactly as the transcription prints them (each quotation
/// checked with <c>scripts/spec/cite.py --check</c>), so a row cannot drift from its rule. The quotations live here, not
/// in a read of the Markdown transcription, because no compiler test opens a Markdown file.
/// </summary>
public sealed class CurrencySymbolExclusionDriftTests
{
    /// <summary>§1985:VI.4.5.4 GR11 b. and c.</summary>
    private const string Cobol85Letters =
        "b. alphabetic characters consisting of the uppercase letters A, B, C, D, P, R, S, V, X, Z; the lowercase letters a through z; or the space;";
    private const string Cobol85Specials = "c. special characters * + - , . ; ( ) \" = /";

    /// <summary>§2023:12.3.7.3 SR22 b) and c) (the same list as §2002:12.2.6.2 SR19).</summary>
    private const string Cobol2002Letters =
        "b) alphabetic characters A, B, C, D, E, N, P, R, S, V, X, Z, or their lowercase equivalents; or the space;";
    private const string Cobol2002Specials = "c) characters '+' '-' ',' '.' '*' '/' ';' '(' ')' '\"' '='";

    private static string Letters(string rule) =>
        string.Concat(Regex.Match(rule, @"((?:[A-Z], )+[A-Z])[;,]").Groups[1].Value.Where(char.IsAsciiLetterUpper));

    [Fact]
    public void TheCobol85Row_IsGeneralRule11()
    {
        Assert.Equal(Letters(Cobol85Letters), CurrencySymbolExclusion.Cobol85.UppercaseLetters);
        Assert.Equal(Cobol85Letters.Contains("the lowercase letters a through z"), CurrencySymbolExclusion.Cobol85.EveryLowercaseLetter);
        Assert.Equal(Set(" " + Cobol85Specials["c. special characters ".Length..].Replace(" ", "")),
            Set(CurrencySymbolExclusion.SpecialCharacters));
    }

    [Fact]
    public void TheCobol2002Row_IsSyntaxRule22()
    {
        Assert.Equal(Letters(Cobol2002Letters), CurrencySymbolExclusion.Cobol2002.UppercaseLetters);
        Assert.Equal(Cobol2002Letters.Contains("lowercase letters a through z"), CurrencySymbolExclusion.Cobol2002.EveryLowercaseLetter);
        string listed = string.Concat(Regex.Matches(Cobol2002Specials, "'(.)'").Select(q => q.Groups[1].Value));
        Assert.Equal(Set(" " + listed), Set(CurrencySymbolExclusion.SpecialCharacters));
    }

    [Theory] // the rows as the binder asks them: below 2002 the 1985 list, from 2002 the 2002 list
    [InlineData(85, 'E', false)]
    [InlineData(85, 'N', false)]
    [InlineData(85, 'L', false)]
    [InlineData(85, 'm', true)]
    [InlineData(85, 'A', true)]
    [InlineData(85, '7', true)]
    [InlineData(2002, 'E', true)]
    [InlineData(2002, 'n', true)]
    [InlineData(2002, 'm', false)]
    [InlineData(2023, 'L', false)]
    [InlineData(2023, '=', true)]
    // LATIN SMALL LETTER LONG S (U+017F): no edition's case mapping pairs it with S, so it is no "lowercase equivalent" of S.
    [InlineData(85, 'ſ', false)]
    [InlineData(2002, 'ſ', false)]
    [InlineData(2014, 'ſ', false)]
    [InlineData(2023, 'ſ', false)]
    [InlineData(2002, 'é', false)]
    public void ForTheEdition_ExcludesTheRuleCharacters(int year, char c, bool excluded) =>
        Assert.Equal(excluded, CurrencySymbolExclusion.For(year).Excludes(c));

    /// <summary>The one case equivalence the key, the picture fold and the exclusion test share. A character of the
    /// edition's repertoire follows that edition's own case mapping (Annex D of 2002, Annex C of 2014 and 2023; §2002:12.2.6.3
    /// GR13, §2014:12.3.6.2 SR20, §2023:12.3.7.3 SR20); one outside it is the implementor's from 2014 (DOC-A.1-43) and only
    /// itself below.</summary>
    [Theory]
    [InlineData(1985, 's', 'S', true)]
    [InlineData(2023, 's', 'S', true)]
    [InlineData(1985, 'é', 'É', false)]        // no extended letters (§1985:VI.5.9.3 SR3)
    [InlineData(2002, 'é', 'É', true)]         // (00C9,00E9)
    [InlineData(2014, 'é', 'É', true)]
    [InlineData(2023, 'é', 'É', true)]
    [InlineData(2002, 'ſ', 'S', false)]        // in no mapping
    [InlineData(2014, 'ſ', 'S', false)]
    [InlineData(2023, 'ſ', 'S', false)]
    [InlineData(2014, '\u00B5', '\u03BC', false)]   // MICRO SIGN and mu: in no mapping
    [InlineData(2023, '\u00B5', '\u03BC', false)]
    [InlineData(2002, '\u212B', '\u00E5', false)]   // ANGSTROM SIGN: Annex D has no pair of it, Annex C has (212B,00E5)
    [InlineData(2014, '\u212B', '\u00E5', true)]
    [InlineData(2023, '\u212B', '\u00C5', true)]
    [InlineData(2002, 'ς', 'σ', true)]         // (03C2,03C3), deleted by E.2 item 14 of 2023
    [InlineData(2014, 'ς', 'σ', true)]
    [InlineData(2023, 'ς', 'σ', false)]
    [InlineData(2023, '\u212A', 'k', false)]   // KELVIN SIGN: a pair with a basic letter is not applied, as in a word
    [InlineData(2002, '\u24D0', '\u24B6', false)]   // circled a: outside every repertoire
    [InlineData(2014, '\u24D0', '\u24B6', true)]
    [InlineData(2023, '\u24D0', '\u24B6', true)]
    [InlineData(2014, 'ｅ', 'Ｅ', true)]        // full width: outside 2014's repertoire, (FF25,FF45) at 2023
    [InlineData(2023, 'ｅ', 'Ｅ', true)]
    [InlineData(2023, 'ｅ', 'e', false)]
    [InlineData(2014, '\u04CF', '\u04C0', true)]   // Annex C pairs the letter with a character outside its own Annex B
    [InlineData(2014, '\u13F8', '\u13F0', false)]  // a host pair across the boundary, which Annex C lacks
    public void TheCurrencyEquivalence_IsTheEditionsCaseMapping(int year, char a, char b, bool same) =>
        Assert.Equal(same, CurrencySymbolEquivalence.Fold(a, year) == CurrencySymbolEquivalence.Fold(b, year));

    /// <summary>Every character of the BMP keeps its class: a character of the repertoire and one outside it have one key only
    /// where the edition's own mapping gives it, and the key of a key is that key.</summary>
    [Theory]
    [InlineData(1985)]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void NoCharacterOutsideTheRepertoire_IsEquivalentToOneInsideItByTheHostsMapping(int year)
    {
        var insideByKey = new Dictionary<char, char>();
        for (int c = 0; c <= char.MaxValue; c++)
            if (!CobolCharacterRepertoire.IsOutsideRepertoire(c, year)) insideByKey.TryAdd(CurrencySymbolEquivalence.Fold((char)c, year), (char)c);
        for (int c = 0x80; c <= char.MaxValue; c++)
        {
            char key = CurrencySymbolEquivalence.Fold((char)c, year);
            // Annex D of 2002 prints (0256,0189) beside (0189,0256), so there those two are two letters, each the other's key.
            if (year != 2002 || c is not (0x0189 or 0x0256))
                Assert.Equal(key, CurrencySymbolEquivalence.Fold(key, year));
            if (CobolCharacterRepertoire.IsOutsideRepertoire(c, year) && insideByKey.TryGetValue(key, out char inside))
                Assert.Equal(c, CobolNames.Fold(inside, year));
        }
    }

    private static SortedSet<char> Set(string chars) => new(chars);
}
