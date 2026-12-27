// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime.Control;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// WHEN TWO TYPE DECLARATIONS OF ONE NAME ARE ONE TYPE (ISO §2023:8.5.3.1, §2014:8.5.3, §2002:8.5.3): a table of pairs, each one declaration
/// written twice or two that differ in one thing. Every pair is asked in both directions of the relation a MOVE reads
/// (<see cref="StrongTypeModel.SameType"/>) and of the identities an argument, a returning item and an external record carry from one
/// compilation to another (<see cref="StrongTypeModel.TypeIdentityKey(DataItem)"/>, compared by <see cref="TypeIdentityText.Same(string?, string?, ConformanceClauses)"/>),
/// so the two statements of the rule cannot part. The expected answers are the text's: equal type-names, "for each elementary item in one
/// type declaration there is a corresponding elementary item in the other type declaration, starting at the same relative byte position
/// and having the same length in bytes", each pair with "the same BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN,
/// SYNCHRONIZED, and USAGE clauses"; nothing else is compared.
/// </summary>
public sealed class TypeEquivalenceTableTests
{
    private const string Amount = "05 F PIC +$Z9.99 LOCALE ";

    /// <summary>First edition, the two declarations' entries, and whether they are equivalent.</summary>
    public static TheoryData<int, string, string, bool> Pairs => new()
    {
        // what the rule does not compare: names, grouping, VALUE, condition-names, KEY and INDEXED phrases
        { 2002, "05 F PIC X(2).", "05 Q PIC XX.", true },
        { 2002, "05 F PIC X(2).", "05 G. 10 F PIC X(2).", true },
        { 2002, "05 F PIC X(2).", "05 F PIC X(2) VALUE 'AB'. 88 C VALUE 'AB'.", true },
        { 2002, "05 G OCCURS 2 INDEXED BY IX. 10 F PIC X(2).", "05 G OCCURS 2 ASCENDING KEY IS F. 10 F PIC X(2).", true },
        // position, length, order, number
        { 2002, "05 F PIC X(2).", "05 F PIC X(3).", false },
        { 2002, "05 F PIC X(2).", "05 F PIC X. 05 Q PIC X.", false },
        { 2002, "05 F PIC X(2).", "05 F PIC X(2). 05 Q PIC X.", false },
        { 2002, "05 F PIC X(2). 05 N PIC 9(2).", "05 N PIC 9(2). 05 F PIC X(2).", false },
        // each occurrence of a table is an item (§2023:13.18.38.4 GR1)
        { 2002, "05 F PIC X(2) OCCURS 2.", "05 F PIC X(2) OCCURS 3.", false },
        { 2002, "05 G OCCURS 2. 10 F PIC X(2).", "05 G OCCURS 3. 10 F PIC X(2).", false },
        { 2002, "05 G. 10 F PIC X(2).", "05 G OCCURS 3. 10 F PIC X(2).", false },
        { 2002, "05 F PIC X(2) OCCURS 1.", "05 F PIC X(2).", true },
        { 2002, "05 F PIC X(2) OCCURS 3.", "05 G OCCURS 3. 10 F PIC X(2).", true },
        { 2002, "05 F PIC X(2) OCCURS 3.", "05 F PIC X(2). 05 Q PIC X(2). 05 R PIC X(2).", true },
        { 2002, "05 F PIC X(2) OCCURS 3.", "05 F PIC X(6).", false },
        { 2002, "05 G OCCURS 2. 10 F PIC X. 10 N PIC 9.", "05 F PIC X. 05 N PIC 9. 05 H. 10 Q PIC X. 10 M PIC 9.", true },
        { 2002, "05 G OCCURS 2. 10 F PIC X. 10 N PIC 9.", "05 F PIC X OCCURS 2. 05 N PIC 9 OCCURS 2.", false },
        { 2002, "05 G OCCURS 2. 10 F PIC X OCCURS 3.", "05 G OCCURS 3. 10 F PIC X OCCURS 2.", true },
        { 2002, "05 G OCCURS 2. 10 H OCCURS 3. 15 F PIC X. 15 N PIC 9.", "05 H OCCURS 6. 10 F PIC X. 10 N PIC 9.", true },
        { 2002, "05 G OCCURS 2. 10 H OCCURS 3. 15 F PIC X. 15 N PIC 9.", "05 H OCCURS 5. 10 F PIC X. 10 N PIC 9.", false },
        // past the runs a key spells out
        { 2002, "05 G OCCURS 200. 10 F PIC X. 10 N PIC 9.", "05 G OCCURS 100. 10 F PIC X. 10 N PIC 9. 10 Q PIC X. 10 M PIC 9.", true },
        { 2002, "05 G OCCURS 200. 10 F PIC X. 10 N PIC 9.", "05 G OCCURS 199. 10 F PIC X. 10 N PIC 9. 05 Q PIC X. 05 M PIC X.", false },
        { 2002, "05 G OCCURS 200. 10 F PIC X. 10 N PIC 9.", "05 G OCCURS 201. 10 F PIC X. 10 N PIC 9.", false },
        // an occurs-depending table has the items of its maximum number of occurrences (§2023:13.18.38.4 GR7)
        { 2002, "05 G OCCURS 1 TO 3 DEPENDING ON D1. 10 F PIC X(2).", "05 G OCCURS 0 TO 3 DEPENDING ON D2. 10 F PIC X(2).", true },
        { 2002, "05 G OCCURS 1 TO 3 DEPENDING ON D1. 10 F PIC X(2).", "05 G OCCURS 1 TO 4 DEPENDING ON D1. 10 F PIC X(2).", false },
        { 2002, "05 F PIC X OCCURS 1 TO 3 DEPENDING ON D1.", "05 F PIC X OCCURS 1 TO 4 DEPENDING ON D1.", false },
        { 2002, "05 G OCCURS 1 TO 3 DEPENDING ON D1. 10 F PIC X(2).", "05 G OCCURS 3. 10 F PIC X(2).", true },
        // a dynamic-capacity table has no fixed number of them (§2014:8.5.1.6.3)
        { 2014, "05 G OCCURS DYNAMIC FROM 2 TO 5. 10 F PIC X(2).", "05 F PIC X(2) OCCURS DYNAMIC TO 6.", true },
        { 2014, "05 G OCCURS DYNAMIC. 10 F PIC X(2).", "05 G OCCURS DYNAMIC. 10 F PIC X(3).", false },
        { 2014, "05 G OCCURS DYNAMIC. 10 F PIC X(2).", "05 G OCCURS DYNAMIC. 10 F PIC 9(2).", false },
        { 2014, "05 G OCCURS DYNAMIC FROM 1. 10 F PIC X(2).", "05 G. 10 F PIC X(2).", false },
        { 2014, "05 F PIC X(2) OCCURS DYNAMIC FROM 1.", "05 F PIC X(2).", false },
        { 2014, "05 G OCCURS DYNAMIC FROM 2. 10 F PIC X(2).", "05 G OCCURS 2. 10 F PIC X(2).", false },
        // a type inside the type: its TYPE clause is one more way to write the entries, its OCCURS clause counts items
        { 2002, "05 X TYPE U.", "05 X. 10 Q PIC X(2).", true },
        { 2002, "05 X TYPE U OCCURS 2.", "05 X TYPE U OCCURS 3.", false },
        { 2002, "05 X TYPE U OCCURS 2.", "05 Q PIC X(2). 05 R PIC X(2).", true },
        { 2002, "05 X TYPE E OCCURS 2.", "05 X TYPE E OCCURS 3.", false },
        { 2002, "05 X TYPE E.", "05 X PIC X(2).", true },
        // PICTURE
        { 2002, "05 F PIC xx.", "05 F PICTURE IS X(2).", true },
        { 2002, "05 F PIC X(2).", "05 F PIC 9(2).", false },
        { 2002, "05 F PIC X(2).", "05 F PIC A(2).", false },
        { 2002, "05 F PIC 9(2)V99.", "05 F PIC 9(4).", false },
        { 2002, "05 F PIC ZZ9.", "05 F PIC ZZZ.", false },
        { 2002, "05 F PIC S9(2).", "05 F PIC 9(2).", false },
        // BLANK WHEN ZERO, JUSTIFIED
        { 2002, "05 F PIC ZZ BLANK WHEN ZERO.", "05 F PIC ZZ BLANK ZERO.", true },
        { 2002, "05 F PIC ZZ BLANK WHEN ZERO.", "05 F PIC ZZ.", false },
        { 2002, "05 F PIC X(2) JUST.", "05 F PIC X(2) JUSTIFIED RIGHT.", true },
        { 2002, "05 F PIC X(2) JUST.", "05 F PIC X(2).", false },
        // SIGN, on the item or on its group
        { 2002, "05 F PIC S9(2) SIGN IS LEADING SEPARATE CHARACTER.", "05 G LEADING SEPARATE. 10 F PIC S9(2).", true },
        { 2002, "05 F PIC S9(2) SIGN LEADING SEPARATE.", "05 F PIC S9(2) SIGN TRAILING SEPARATE.", false },
        { 2002, "05 F PIC S9(2) SIGN LEADING.", "05 F PIC S9(2) SIGN TRAILING.", false },
        // SYNCHRONIZED
        { 2002, "05 F PIC 9(4) COMP SYNC.", "05 F PIC 9(4) COMP SYNCHRONIZED.", true },
        { 2002, "05 F PIC 9(4) COMP SYNC.", "05 F PIC 9(4) COMP.", false },
        { 2002, "05 F PIC 9(4) COMP SYNC LEFT.", "05 F PIC 9(4) COMP SYNC RIGHT.", false },
        // USAGE, on the item or on its group
        { 2002, "05 F PIC 9(2) USAGE IS DISPLAY.", "05 F PIC 9(2).", true },
        { 2002, "05 F PIC 9(4) USAGE IS COMPUTATIONAL.", "05 G USAGE COMP. 10 F PIC 9(4).", true },
        { 2002, "05 F PIC 9(4) COMP.", "05 F PIC 9(4) PACKED-DECIMAL.", false },
        { 2002, "05 F USAGE FLOAT-SHORT.", "05 F USAGE FLOAT-LONG.", false },
        { 2002, "05 F PIC 1(3) BIT. 05 Q PIC 1(5) BIT.", "05 F PIC 1(5) BIT. 05 Q PIC 1(3) BIT.", false },
        { 2002, "05 F PIC 1(2) BIT OCCURS 4.", "05 F PIC 1(2) BIT. 05 Q PIC 1(2) BIT. 05 R PIC 1(2) BIT OCCURS 2.", true },
        // DYNAMIC LENGTH
        { 2014, "05 F PIC X DYNAMIC LENGTH LIMIT IS 9.", "05 F PIC X DYNAMIC LIMIT 9.", true },
        { 2014, "05 F PIC X DYNAMIC LENGTH LIMIT IS 9.", "05 F PIC X DYNAMIC LENGTH LIMIT IS 10.", false },
        { 2014, "05 F PIC X DYNAMIC LENGTH LIMIT IS 9. 05 N PIC 9.", "05 F PIC X. 05 N PIC 9.", false },
        // the LOCALE phrase: LA is the word fr_FR, LB the literal "fr_FR", LC the word de_DE, LD the literal "FR_fr", LE the word FR_fr
        { 2002, Amount + "LA SIZE 12.", Amount + "IS LA SIZE IS 12.", true },
        { 2002, Amount + "LA SIZE 12.", Amount + "LB SIZE 12.", true },
        { 2002, Amount + "LA SIZE 12.", Amount + "LE SIZE 12.", true },
        { 2002, Amount + "LA SIZE 12.", Amount + "LC SIZE 12.", false },
        { 2002, Amount + "LB SIZE 12.", Amount + "LD SIZE 12.", false },
        { 2002, Amount + "LA SIZE 12.", Amount + "SIZE 12.", false },
        { 2002, Amount + "SIZE 12.", Amount + "SIZE 12.", true },
        { 2002, Amount + "LA SIZE 12.", Amount + "LA SIZE 13.", false },
        { 2002, Amount + "LA SIZE 12 OCCURS 3.", Amount + "LB SIZE 12. 05 Q PIC +$Z9.99 LOCALE LA SIZE 12 OCCURS 2.", true },
        { 2002, Amount + "LA SIZE 12 OCCURS 3.", Amount + "LB SIZE 12. 05 Q PIC +$Z9.99 LOCALE LC SIZE 12 OCCURS 2.", false },
    };

    [Theory]
    [MemberData(nameof(Pairs))]
    public void TwoDeclarationsOfOneName_AreOneType_ExactlyWhenTheirItemsCorrespond(int from, string first, string second, bool same)
    {
        foreach (int year in new[] { 2002, 2014, 2023 })
        {
            if (year < from) continue;
            var edition = EditionInfo.Of(year);
            var units = RepositoryCodecTests.Bind(Source(first, second), year).Units;
            DataItem a = Record(units, "TEQ-OUTER"), b = Record(units, "TEQ-INNER");

            Assert.Equal(same, StrongTypeModel.SameType(a, b, edition));
            Assert.Equal(same, StrongTypeModel.SameType(b, a, edition));
            Assert.True(StrongTypeModel.SameType(a, a, edition) && StrongTypeModel.SameType(b, b, edition));

            var clauses = ConformanceChapter.Of(edition);
            string keyA = StrongTypeModel.TypeIdentityKey(a), keyB = StrongTypeModel.TypeIdentityKey(b);
            Assert.Equal(same, TypeIdentityText.Same(keyA, keyB, clauses));
            Assert.Equal(same, TypeIdentityText.Same(keyB, keyA, clauses));
        }
    }

    private static DataItem Record(IEnumerable<BoundUnit> units, string program) =>
        units.Single(u => u.Name == program).Data.Forest.WorkingStorageRoots.Single(r => r.CobolName == "REC");

    private static string Source(string first, string second) => $"""
        >>SOURCE FORMAT IS FREE
        IDENTIFICATION DIVISION.
        PROGRAM-ID. TEQ-OUTER.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        SPECIAL-NAMES.
            LOCALE LA IS fr_FR
            LOCALE LB IS "fr_FR"
            LOCALE LC IS de_DE
            LOCALE LD IS "FR_fr"
            LOCALE LE IS FR_fr.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 D1 PIC 9 VALUE 1 GLOBAL.
        01 D2 PIC 9 VALUE 1 GLOBAL.
        {Declarations(first)}
        PROCEDURE DIVISION.
        MAIN-PARA.
            STOP RUN.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. TEQ-INNER.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        {Declarations(second)}
        PROCEDURE DIVISION.
        MAIN-PARA.
            GOBACK.
        END PROGRAM TEQ-INNER.
        END PROGRAM TEQ-OUTER.
        """;

    private static string Declarations(string entries) => $"""
        01 U TYPEDEF STRONG.
           05 U1 PIC X(2).
        01 E TYPEDEF PIC X(2).
        01 T TYPEDEF STRONG.
           {entries}
        01 REC TYPE T.
        """;

    /// <summary>The comparison of the texts: identifications by the LOCALE rule, whatever repeats each side counted together, everything else as
    /// text, and characters that only look like a block as text.</summary>
    [Fact]
    public void TheTextComparison_ReadsTheIdentificationsAndNothingElse()
    {
        string word = TypeIdentityText.LocaleBlock([("fr_FR", false, 3)]);
        string mixed = TypeIdentityText.LocaleBlock([("fr_FR", true, 1), ("FR_FR", false, 2)]);
        Assert.True(TypeIdentityText.Same("T" + word, "T" + mixed));
        Assert.True(TypeIdentityText.Same("TO T" + word + "|" + word, "TO T" + mixed + "|" + word));
        Assert.False(TypeIdentityText.Same("T" + word, "U" + mixed));
        Assert.False(TypeIdentityText.Same("T" + word, "T" + mixed + "|"));
        Assert.False(TypeIdentityText.Same("T" + word, "T"));
        Assert.False(TypeIdentityText.Same("T" + word, "T" + TypeIdentityText.LocaleBlock([("fr_FR", true, 2)])));
        // two literal values are compared character for character
        Assert.False(TypeIdentityText.Same(TypeIdentityText.LocaleBlock([("fr_FR", true, 1)]), TypeIdentityText.LocaleBlock([("FR_FR", true, 1)])));
        // an identification may hold the block's own characters
        string odd = TypeIdentityText.LocaleBlock([("a } 1*W1:x ", true, 1)]);
        Assert.True(TypeIdentityText.Same(odd + "|", odd + "|"));
        Assert.False(TypeIdentityText.Same(odd + "|", odd + "!"));
        // the opening characters alone open no block
        Assert.True(TypeIdentityText.Same("{locales }x", "{locales }x"));
        Assert.False(TypeIdentityText.Same("{locales }x" + word, "{locales }y" + mixed));
        Assert.True(TypeIdentityText.Same("{locales }x" + word, "{locales }x" + mixed));
    }

    /// <summary>A digest is taken of the text without its identifications, which stand beside it.</summary>
    [Fact]
    public void ATextWithoutItsLocales_IsOneText_WhateverTheIdentifications()
    {
        string word = TypeIdentityText.LocaleBlock([("fr_FR", false, 1)]), literal = TypeIdentityText.LocaleBlock([("fr_FR", true, 1)]);
        string a = TypeIdentityText.WithoutLocales("P" + word + "Q" + word, out string first);
        string b = TypeIdentityText.WithoutLocales("P" + literal + "Q" + word, out string second);
        Assert.Equal(a, b);
        Assert.True(TypeIdentityText.Same(first, second));
        Assert.NotEqual(a, TypeIdentityText.WithoutLocales("PQ" + word, out _));
        Assert.Equal("PQ", TypeIdentityText.WithoutLocales("PQ", out string none));
        Assert.Equal("", none);
    }
}
