// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE DECIMAL-POINT MODE OF A PICTURE IS THE DESCRIBING UNIT'S, READ OFF THE ITEM.
/// ISO §2023:12.3.7.4 GR14b makes the comma the decimal separator "in character-strings, and inserted in numeric-edited
/// items" under DECIMAL-POINT IS COMMA — a property of the source element that DESCRIBES the item; §2023:12.3.4 GR1 hands
/// it to a contained program only. A separately compiled class keeps it for its formals no matter which unit INVOKEs
/// them, so every editing, de-editing, receiver-scale and edited-image consumer reads
/// <c>PicInfo.DecimalPointIsComma</c> (carried by the picture's <c>Clause</c>) and none reads the EMITTING or BINDING
/// unit's mode for an item's PICTURE. The unit's own mode stays the right answer for exactly the things the unit
/// itself writes or runs. The test below pins the picture's own answer.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class DecimalPointModeDriftTests
{
    [Fact]
    public void ThePicturesMode_IsTheClausesOwn_AndFalseWhereItCannotMatter()
    {
        var dpc = new PicInfo(PicCategory.NumericEdited, Usage.Display, 6, 3, 0, false)
        {
            Clause = new PictureClauseIdentity("ZZ9,99", null, true, null),
        };
        var period = dpc with { Clause = new PictureClauseIdentity("ZZ9.99", null, false, null) };
        var noSeparator = dpc with { Clause = new PictureClauseIdentity("ZZ9", null, null, null) };
        Assert.True(dpc.DecimalPointIsComma);
        Assert.False(period.DecimalPointIsComma);
        Assert.False(noSeparator.DecimalPointIsComma);
        Assert.False(new PicInfo(PicCategory.Numeric, Usage.Display, 1, 1, 0, false).DecimalPointIsComma);
    }
}
