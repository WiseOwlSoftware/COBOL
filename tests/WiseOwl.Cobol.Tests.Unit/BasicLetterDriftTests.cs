// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A RULE THAT SAYS "BASIC LETTER" ASKS ONE PREDICATE, <see cref="CobolCharacterRepertoire.IsBasicLetter"/>
/// (ISO §2023:8.1.3.1 Table 1, §2023:13.18.40.3 SR8). The basic letters are A-Z and a-z; an extended letter
/// (Annex B, §2023:8.1.3.2 GR4) is a distinct row of the same table. <see cref="char.IsLetter(char)"/> admits every Unicode
/// letter, so a syntax rule that asked it let the extended letters through where the standard names only the basic
/// ones — the PICTURE EDITING phrase's character-1 compiled with an E-acute for exactly that reason. The compiler
/// assembly therefore asks neither <c>char.IsLetter</c> nor <c>char.IsLetterOrDigit</c> of a character it holds as
/// COBOL source: the word-character question has its own answer (<see cref="CobolCharacterRepertoire.IsLetter"/>).
/// </summary>
[Trait("Sweep", "tree")]
public sealed class BasicLetterDriftTests
{
    [Theory]
    [InlineData('A', true)]
    [InlineData('Z', true)]
    [InlineData('a', true)]
    [InlineData('z', true)]
    [InlineData('T', true)]
    [InlineData('0', false)]
    [InlineData('-', false)]
    [InlineData('_', false)]
    [InlineData('É', false)]    // LATIN CAPITAL LETTER E WITH ACUTE: an extended letter
    [InlineData('é', false)]
    [InlineData('ß', false)]
    [InlineData('α', false)]    // GREEK SMALL LETTER ALPHA
    [InlineData('Я', false)]    // CYRILLIC CAPITAL LETTER YA
    [InlineData('ア', false)]   // KATAKANA LETTER A
    public void IsBasicLetter_IsTable1sLatinRowAndNothingElse(char c, bool basic)
    {
        Assert.Equal(basic, CobolCharacterRepertoire.IsBasicLetter(c));
        // The word-character question is the SUPERSET: an extended letter is a letter of a word, a digit is not.
        Assert.Equal(basic || c >= 0x80, CobolCharacterRepertoire.IsLetter(c));
    }
}
