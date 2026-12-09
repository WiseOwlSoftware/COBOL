// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ WHETHER A LEAF IS HELD IN A C# STRING IS ONE DECISION, AND EVERY CONSUMER READS IT (kb/Work PB3255).
/// </summary>
/// <remarks>
/// <para>
/// The carrier fact has one producer: <see cref="PicInfo.IsStringCarrier"/> (alphanumeric, numeric-edited, national,
/// boolean), which <see cref="PicInfo.Carrier"/> answers <c>"string"</c> by, and its item half
/// <see cref="DataItem.IsStringCarrier"/> (adding a numeric leaf the binder stores as its character image), which
/// <see cref="DataItem.Carrier"/> answers <c>"string"</c> by. The category list was once hand-copied at five more
/// sites (the character-image codec's leaf arm, the image capability's category arm, the CALL marshaling, the INVOKE
/// crossing form, the group VALUE distribution), each widened by hand when national and boolean went live. A change
/// that gave a boolean or USAGE BIT leaf a non-string carrier (the packed representation <see cref="PicCategory.Boolean"/>
/// keeps open) would have edited <c>Carrier</c> and left the copies answering "string": the emitted C# would apply string
/// operations to the new carrier type.
/// </para>
/// <para>
/// The first theory pins the category half over every <see cref="PicCategory"/> × <see cref="Usage"/> pair: the predicate
/// and the carrier type agree, so neither can change without the other. The second binds one item of every carrier kind
/// and asserts that every consumer predicate answers the leaf question with the carrier decision.
/// </para>
/// <para>
/// PROVEN TO FAIL before being trusted: giving boolean a packed carrier in <c>Carrier</c> alone (a
/// <c>PicCategory.Boolean =&gt; "ulong"</c> arm ahead of its string arm) made the first theory red at every boolean row and
/// the second red at <c>BOOL</c> (26 failures, 2026-12-01).
/// </para>
/// </remarks>
public sealed class StringCarrierDriftTests
{
    /// <summary>Every category × usage pair, whatever its legality: the carrier decision is a pure function of the two.</summary>
    public static TheoryData<PicCategory, Usage> EveryCategoryAndUsage()
    {
        var rows = new TheoryData<PicCategory, Usage>();
        foreach (var category in Enum.GetValues<PicCategory>())
            foreach (var usage in Enum.GetValues<Usage>())
                rows.Add(category, usage);
        return rows;
    }

    [Theory]
    [MemberData(nameof(EveryCategoryAndUsage))]
    public void CategoryHalf_AgreesWithTheCarrierType(PicCategory category, Usage usage)
    {
        var pic = new PicInfo(category, usage, Length: 4, Digits: 4, Scale: 0, Signed: false);
        Assert.Equal(pic.Carrier.Kind == CarrierKind.String, pic.IsStringCarrier);
    }

    /// <summary>One elementary item of every carrier kind: the four string categories, a numeric DISPLAY leaf promoted to its
    /// character image by a whole-group MOVE, and the native numeric, float and pointer carriers.</summary>
    private const string EveryCarrier = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. SCDRIFT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 GRP.
           05 PROMOTED PIC 9(4).
           05 ALNUM PIC X(3).
        01 DEST PIC X(7).
        01 STRS.
           05 EDITED PIC ZZ9.
           05 NAT PIC N(2).
           05 BOOL PIC 1(3).
        01 NATIVES.
           05 NUM PIC 9(4) COMP.
           05 FLT COMP-2.
           05 PTR USAGE POINTER.
        PROCEDURE DIVISION.
        MAIN.
            MOVE GRP TO DEST.
            DISPLAY NUM FLT EDITED NAT BOOL.
            STOP RUN.
        """;

    [Fact]
    public void EveryConsumer_ReadsTheCarrierDecision()
    {
        var items = StorageFormEquivalence.BindElementaryItems(EveryCarrier, 2002);
        string[] stringCarried = ["PROMOTED", "ALNUM", "DEST", "EDITED", "NAT", "BOOL"];
        string[] nativeCarried = ["NUM", "FLT", "PTR"];
        foreach (string name in stringCarried.Concat(nativeCarried))
        {
            var item = Assert.Single(items, i => i.CobolName == name);
            bool expected = stringCarried.Contains(name);
            Assert.True(expected == item.IsStringCarrier, $"{name}: IsStringCarrier");
            Assert.True(expected == (item.Carrier.Kind == CarrierKind.String), $"{name}: Carrier {item.Carrier.KeyText}");
            Assert.True(expected == item.IsCharacterImage, $"{name}: IsCharacterImage");
            Assert.True(expected == ActivationCrossing.StringCarried(item), $"{name}: ActivationCrossing.StringCarried");
        }
    }
}
