// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Runtime;
using Xunit;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ "THE SAME PICTURE CLAUSE" HAS ONE IDENTITY, AND EVERY ASKER READS IT. The standard asks for
/// identical elementary descriptions in five places — §2023:8.5.3.1 type equivalence, §2023:9.3.6 method matching, §2023:9.3.8.2.3
/// interface conformance (overrides, IMPLEMENTS), §2023:14.8.2.3.2 BY REFERENCE arguments, §2023:14.8.3.3 returning items —
/// each with the same two exceptions: currency symbols match only when their currency STRINGS do, and period /
/// comma symbols only when DECIMAL-POINT IS COMMA is in effect for both source elements or neither. A
/// comparator that compared a per-category subset of the picture — the edit mask text, or
/// nothing — would let a class under DECIMAL-POINT IS COMMA return <c>Z9,99</c> into a non-DPC <c>Z9,99</c> receiver that
/// then reads 1234 for 12.34, let <c>PIC A(5)</c> pass for <c>PIC X(5)</c>, and compare ALIGNED / DYNAMIC LENGTH
/// nowhere. So there is no such comparator: every question is asked of the
/// <see cref="ActivationDescription"/> <see cref="ActivationDescriptions"/> builds, whose clause key carries
/// <see cref="PictureClauseIdentity"/>.
/// <para>This pins the properties that keep the identity single: (1) the pair-mode relation
/// (<see cref="OoConformance.SignatureDifference"/>) honours every axis of <see cref="PictureClauseIdentity"/>, measured
/// over pictures ANALYZED by <see cref="PictureAnalyzer"/> — never hand-built profiles that could omit the field; (2) the
/// §2023:9.3.6 match (<see cref="ActivationMatch.Matches"/>) agrees with it over every pair of elementary items; (3) the
/// pair-mode identity is symmetric and relaxes no ANY LENGTH item.</para>
/// </summary>
public sealed class PictureClauseIdentityDriftTests
{
    private static CurrencyDefinition Alnum(string text) => new(text, WiseOwl.Cobol.Frontend.Common.LiteralClass.Alphanumeric);

    private static readonly IReadOnlyDictionary<char, CurrencyDefinition> Dollar = new Dictionary<char, CurrencyDefinition> { ['$'] = Alnum("$") };

    private static DataItem Item(string picture, IReadOnlyDictionary<char, CurrencyDefinition>? currencies = null,
        bool dpc = false, Usage usage = Usage.Display)
    {
        var ed = new EditionContext(2023);
        var pic = PictureAnalyzer.Analyze(picture, usage, ed, "data item 'P'", currencies: currencies ?? Dollar,
            decimalPointIsComma: dpc);
        Assert.False(pic.IsRecovery, $"PIC {picture} did not analyze");
        return new DataItem { Level = 1, CobolName = "P", ClrName = "P", Pic = pic, PictureText = picture };
    }

    [Fact]
    public void EveryAnalyzedPicture_CarriesItsClauseIdentity()
    {
        foreach (string p in new[] { "X(5)", "A(5)", "9(4)V99", "S9(3)", "ZZ9.99", "$$$9.99", "N(3)", "1(8)", "XBX" })
            Assert.NotNull(Item(p).Pic!.Clause);
    }

    [Fact]
    public void CurrencySymbols_MatchIffTheirStringsMatch()
    {
        var usdDollar = Item("$$$9.99", new Dictionary<char, CurrencyDefinition> { ['$'] = Alnum("USD") });
        var usdU = Item("UUU9.99", new Dictionary<char, CurrencyDefinition> { ['U'] = Alnum("USD") });
        var eurDollar = Item("$$$9.99", new Dictionary<char, CurrencyDefinition> { ['$'] = Alnum("EUR") });
        Assert.Null(Difference(usdDollar, usdU));        // §2023:9.3.8.2.3 GR3a: the same currency string
        Assert.NotNull(Difference(usdDollar, eurDollar));
    }

    /// <summary>A refusal spells a picture whose symbol the source element chose (<c>CURRENCY "USD" WITH PICTURE SYMBOL "K"</c>) with
    /// <c>$</c>, and says that <c>$</c> is the currency symbol; a clause written with another symbol for the same string is spelled the
    /// same (§2023:9.3.8.2.3 GR3a), and one without a currency symbol says nothing of it.</summary>
    [Fact]
    public void ACurrencySymbolOfTheSourceElement_IsSpelledAsTheCurrencySymbol()
    {
        string[] spelled = ["PICTURE $99 ($ stands for the currency symbol)", "CURRENCY SIGN IS \"USD\""];
        Assert.Equal(spelled, Item("K99", new Dictionary<char, CurrencyDefinition> { ['K'] = Alnum("USD") }).Pic!.Clause!.Phrases());
        Assert.Equal(spelled, Item("$99", new Dictionary<char, CurrencyDefinition> { ['$'] = Alnum("USD") }).Pic!.Clause!.Phrases());
        Assert.Equal(["PICTURE Z99"], Item("Z99").Pic!.Clause!.Phrases());
    }

    [Fact]
    public void PeriodAndCommaSymbols_MatchOnlyUnderTheSameDecimalPointSetting()
    {
        Assert.NotNull(Difference(Item("Z9,99", dpc: true), Item("Z9,99", dpc: false)));
        Assert.NotNull(Difference(Item("Z9.99", dpc: true), Item("Z9.99", dpc: false)));
        Assert.Null(Difference(Item("Z9,99", dpc: true), Item("Z9,99", dpc: true)));
        // A picture with neither symbol is the same clause under either setting — the rule speaks of those two only.
        Assert.Null(Difference(Item("ZZ9", dpc: true), Item("ZZ9", dpc: false)));
    }

    [Fact]
    public void AlphabeticAndAlphanumeric_AreDifferentPictureClauses_AndRepetitionIsNot()
    {
        Assert.Contains("PICTURE", Difference(Item("A(5)"), Item("X(5)")));
        Assert.Null(Difference(Item("X(3)"), Item("XXX")));
    }

    [Fact]
    public void AlignedAndDynamicLength_AreComparedThroughTheOneSharedPredicate()
    {
        var bit = Item("1(8)", usage: Usage.Bit);
        var aligned = Item("1(8)", usage: Usage.Bit);
        aligned.IsAligned = true;
        Assert.Contains("ALIGNED", Difference(aligned, bit));
        var plain = Item("X");
        var dynamic = Item("X");
        dynamic.IsDynamicLength = true;
        Assert.Contains("DYNAMIC LENGTH", Difference(dynamic, plain));
    }

    /// <summary>The two halves of the one description identity agree: over every ordered pair of
    /// ELEMENTARY items drawn from a population that varies each axis the identity carries, §2023:9.3.6 match rule 3 e)
    /// (<see cref="ActivationMatch.Matches"/> over the descriptions <see cref="ActivationDescriptions"/> builds)
    /// holds exactly when the pair-mode relation finds the two descriptions the same — the national, boolean and
    /// numeric-edited categories included. The population asserts it produced pairs at all.</summary>
    [Fact]
    public void ActivationMatch_AgreesWithThePairModeRelation_OverEveryElementaryPair()
    {
        var usd = new Dictionary<char, CurrencyDefinition> { ['$'] = Alnum("USD") };
        var items = new List<DataItem>
        {
            Item("X(5)"), Item("XXXXX"), Item("A(5)"), Item("X(4)"), Item("XBX"), Item("X9X"),
            Item("9(4)"), Item("9999"), Item("S9(4)"), Item("9(2)V99"), Item("9(2)V99", dpc: true),
            Item("9(4)", usage: Usage.Binary), Item("9(4)", currencies: usd),
            Item("N(3)", usage: Usage.National), Item("N(4)", usage: Usage.National), Item("1(4)"),
            Item("1(4)", usage: Usage.Bit), Item("ZZ9.99"), Item("ZZ9.99", dpc: true), Item("$$9.99"),
            Item("$$9.99", currencies: usd),
        };
        int pairs = 0;
        foreach (var formal in items)
            foreach (var arg in items)
            {
                var df = ActivationDescriptions.Of(formal, classes: null)!;
                var da = ActivationDescriptions.Of(arg, classes: null)!;
                pairs++;
                bool same = Difference(formal, arg) is null;
                bool matches = ActivationMatch.Matches(da, null, df, null!)
                    && ArgumentConformance.ParameterViolation(da, df) is null;
                Assert.True(same == matches,
                    $"PIC {formal.PictureText} vs PIC {arg.PictureText}: the pair-mode relation says {(same ? "same" : "differs")}"
                    + $" but the run-time match says {(matches ? "matches" : "does not match")} ('{df.Clauses}' / '{da.Clauses}')");
            }
        Assert.True(pairs > 300, $"only {pairs} pairs — the population no longer exercises the invariant");
    }

    /// <summary>The pair-mode identity is SYMMETRIC and relaxes nothing (ISO §2023:9.3.8.2.3 GR3 names ANY LENGTH among the
    /// clauses that shall be the same, and §2023:14.8.2.3.2 "Additionally" d)'s relaxation is an activation's, never a
    /// signature's): over the population above plus ANY LENGTH items, an ANY LENGTH item is the same description only
    /// as an ANY LENGTH item of the same one-symbol picture, and the verdict does not depend on the order of the pair.</summary>
    [Fact]
    public void PairModeIdentity_IsSymmetric_AndRelaxesNoAnyLengthItem()
    {
        var usd = new Dictionary<char, CurrencyDefinition> { ['$'] = Alnum("USD") };
        DataItem AnyLength(string picture)
        {
            var item = Item(picture);
            item.IsAnyLength = true;
            return item;
        }
        var items = new List<DataItem>
        {
            Item("X(5)"), Item("XXXXX"), Item("A(5)"), Item("X(4)"), Item("XBX"), Item("9(4)"), Item("S9(4)"),
            Item("9(2)V99", dpc: true), Item("9(4)", usage: Usage.Binary), Item("N(4)", usage: Usage.National),
            Item("1(4)"), Item("1(4)", usage: Usage.Bit), Item("ZZ9.99"), Item("$$9.99", currencies: usd),
            AnyLength("X"), AnyLength("A"), AnyLength("N"),
        };
        int pairs = 0;
        foreach (var first in items)
            foreach (var second in items)
            {
                pairs++;
                bool same = Difference(first, second) is null;
                Assert.Equal(same, Difference(second, first) is null);
                if (first.IsAnyLength || second.IsAnyLength)
                    Assert.True(same == (first.IsAnyLength && second.IsAnyLength && first.PictureText == second.PictureText),
                        $"PIC {first.PictureText}{(first.IsAnyLength ? " ANY LENGTH" : "")} vs PIC {second.PictureText}"
                        + $"{(second.IsAnyLength ? " ANY LENGTH" : "")}: the pair-mode relation says {(same ? "same" : "differs")}");
            }
        Assert.True(pairs > 250, $"only {pairs} pairs — the population no longer exercises the invariant");
    }

    /// <summary>The ONE pair-mode question, <see cref="OoConformance.SignatureDifference"/>.</summary>
    private static string? Difference(DataItem first, DataItem second) =>
        OoConformance.SignatureDifference(first, second, "item", "corresponding item", EditionInfo.Latest);
}
