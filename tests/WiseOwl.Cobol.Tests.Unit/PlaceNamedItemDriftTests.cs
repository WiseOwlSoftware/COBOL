// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ "WHICH DATA-NAME DOES THIS REFERENCE NAME?" HAS ONE ANSWER, <see cref="Place.NamedItem"/>.
/// A place answers three questions: <see cref="Place.Item"/> (attributes and storage), <see cref="Place.DenotedItem"/>
/// (the whole declared item, null for a reference-modified slice, §2023:8.4.3.3.4 GR5) and <see cref="Place.NamedItem"/> (the
/// data-name written, under any decoration, the level-66 alias when the resolver recorded one). A rule over what a
/// statement REFERENCES asks the third. Asking <see cref="Place.DenotedItem"/> for §1985:XIII.3.20.3 SR5's
/// USE half would let <c>DISPLAY WS-KEY (1:1)</c> escape; asking <see cref="Place.Item"/>, <c>DISPLAY RX</c> of an
/// alias control would be read as the renamed item; and INITIALIZE's RENAMES screen would need its own decorator unwrap.
/// <para>The test below pins that the accessor sees through every decoration to a recorded alias.</para>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class PlaceNamedItemDriftTests
{
    private static DataItem Item(string name) => new() { Level = 5, CobolName = name, ClrName = name };

    [Fact]
    public void NamedItem_SeesThroughEveryDecoration_ToTheRecordedAlias()
    {
        var renamed = Item("WS-KEY");
        var alias = new DataItem { Level = 66, CobolName = "RX", ClrName = "RX" };
        var plain = new MemberPlace(new AccessPath([]), renamed);
        var aliased = plain with { DenotesAs = alias };
        Position one = new PositionConstant(1);

        Assert.Same(renamed, plain.NamedItem);
        Assert.Same(alias, aliased.NamedItem);
        // A reference-modified reference names its identifier-1: the slice denotes no declared item, the name does not change.
        var slice = new RefModPlace(plain, one, one);
        Assert.Null(slice.DenotedItem);
        Assert.Same(renamed, slice.NamedItem);
        var aliasSlice = new RefModPlace(aliased, one, one);
        Assert.Null(aliasSlice.DenotedItem);
        Assert.Same(alias, aliasSlice.NamedItem);
        // Stacked decorations answer the same.
        Assert.Same(alias, new NumericImagePlace(new RefModPlace(aliased, one, null)).NamedItem);
    }
}
