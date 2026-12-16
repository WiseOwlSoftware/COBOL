// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Compiler.Binding.Model;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A <c>Place</c> THAT IS A VIEW OVER ENGINE STATE SAYS SO, AND NO IMAGE-BACKING FACT IS EVER RECORDED FOR IT.
///
/// <para>The image-backing facts (<c>DataBindState.ImageForcedItems</c>, read mid-bind through its <c>IReadsEarly</c> view) are
/// keyed by <see cref="DataItem"/> and say "this item's cell stores its character image". The implicitly-defined
/// registers — a report's sum counter, PAGE-COUNTER, the CAPACITY register, DEBUG-ITEM, EXCEPTION-OBJECT — carry a
/// synthetic <c>RegisterItem</c> whose value the engine owns and which has no cell, so a fact recorded for it describes
/// storage that does not exist; once the sum counter's register became a USAGE DISPLAY item the receiving
/// reference-modification store recorded one, and every LATER <c>CF-T (3:)</c> skipped the numeric-image wrap and
/// emitted <c>CobolString.RefMod(long, …)</c>. <see cref="Place.OwnsStorageCell"/> is the ONE answer that gates the three
/// readers and writers of those facts (<c>RefModBinder.RefModView</c>, <c>MoveBinder.MarkRefModStoreImage</c>,
/// <c>MoveBinder.MarkFillImageStorage</c>).</para>
/// <para>A decorator over a register view forwards the answer: a reference modification over a counter owns no cell.</para>
/// </summary>
public sealed class PlaceStorageCellDriftTests
{
    /// <summary>A decorator forwards the answer: a reference modification over a counter owns no cell either.</summary>
    [Fact]
    public void DecoratorsForwardTheAnswer()
    {
        var item = new DataItem { Level = 49, CobolName = "CTR", ClrName = "CTR" };
        var counter = new ReportSumCounterPlace(0, 0, item);
        Assert.False(counter.OwnsStorageCell);
        Assert.False(new NumericImagePlace(counter).OwnsStorageCell);
        Assert.False(new RefModPlace(new NumericImagePlace(counter), new PositionConstant(1), new PositionConstant(2)).OwnsStorageCell);
    }
}
