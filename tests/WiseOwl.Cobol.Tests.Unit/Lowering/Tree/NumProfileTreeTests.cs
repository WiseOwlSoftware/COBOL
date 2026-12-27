// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using Xunit;
using WiseOwl.Cobol.Tests.Unit.Backend;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// ⛔ AN ITEM'S <c>NumProfile</c> IS ONE EMIT-TREE NODE (kb/Work PB6882, plan r2 P2 step 2a): an object initializer over the struct's default construction, each member a constant of the property's own type, the members those
/// <see cref="PicInfo.ProfileValues"/> states, in its order. The Roslyn IL of every oracle program is unchanged (<c>compare_oracle.py --conversion</c>); these tests hold the shape and the family.
/// </summary>
public sealed class NumProfileTreeTests
{
    private static readonly PicInfo Signed = new(PicCategory.Numeric, Usage.Display, Length: 4, Digits: 4, Scale: 2, Signed: true);

    /// <summary>The printed profile is the C# the text form wrote: member names, enum spellings, and the over-punch convention only when it is not the documented default.</summary>
    [Fact]
    public void TheProfile_PrintsAsAnObjectInitializer_OfTheMembersProfileValuesStates()
    {
        Assert.Equal("new NumProfile { Digits = 4, FractionDigits = 2, Signed = true, SignKind = NumericSign.TrailingOverpunch, Truncation = NumericTruncation.DigitCount, ByteForm = NumericByteForm.Zoned, StorageLength = 0 }",
            NumProfileText.Of(Signed, SignEncoding.Ibm));
        Assert.EndsWith(", SignEncoding = SignEncoding.Ascii }", NumProfileText.Of(Signed, SignEncoding.Ascii), StringComparison.Ordinal);
    }

    /// <summary>The family is the item's: zoned for USAGE DISPLAY, binary and packed for the other fixed-point usages, floating for a float.</summary>
    [Fact]
    public void TheProfile_BelongsToTheFamilyOfItsItem()
    {
        Assert.Equal(EmitFamily.ZonedIntegerData, NumProfileTree.Of(Signed, SignEncoding.Ibm).Origin);
        Assert.Equal(EmitFamily.BinaryPackedData, NumProfileTree.Of(new PicInfo(PicCategory.Numeric, Usage.Packed, Length: 3, Digits: 3, Scale: 0, Signed: false), SignEncoding.Ibm).Origin);
        Assert.Equal(EmitFamily.FloatingData, NumProfileTree.Of(PicInfo.FloatItem(Usage.Double), SignEncoding.Ibm).Origin);
    }
}
