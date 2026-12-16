// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Architecture;

/// <summary>
/// ⛔ A DATA ITEM'S SIZE HAS ONE COMPUTATION. Every size the compiler takes of an item — its
/// image, its bytes, its storage with every overlay, an OCCURS product, a group sum, a REDEFINES comparison, an offset, a bit
/// extent — is computed in 64 bits by <c>RecordLayout</c>'s size section and narrowed to <see cref="int"/> by ONE function,
/// <c>RecordLayout.ItemSize</c>, which refuses a value no item within the limit has. Before it, the sums were written where each
/// was needed, in <see cref="int"/>: <c>DataItem.ByteWidth</c> summed with a checked <c>Enumerable.Sum</c>, so an over-limit group
/// with a REDEFINES over it crashed the compiler with an OverflowException, and the image width wrapped
/// (<c>05 E PIC X(1000) OCCURS 2000000000</c> read as −1,454,759,936).
/// <para>Outside <c>Binding/Model/RecordLayout.cs</c> no code defaults an OCCURS count to one, multiplies an OCCURS value or a
/// width, sums a width by <c>Enumerable.Sum</c> or <c>+=</c>, or clamps one by <c>(int)Math.Min</c>; nor does it do so under the
/// names a width travels under once it is read into a local — a product of a local named like a width or stride
/// (<c>elemWidth</c>, <c>stride</c>, <c>elem</c>, <c>w</c>) and an offset accumulated by <c>off +=</c> / <c>offset +=</c> /
/// <c>running +=</c> — or with <c>Occurs ?? 0</c> (<c>RecordLayout.DeclaredOccurrences</c>). Those go through
/// <c>RecordLayout.OccurrenceAt</c>, <c>Advance</c>, <c>Product</c> and <c>Times</c>.</para>
/// <para>⛔ <c>RecordLayout.ItemSize</c> narrows an ITEM'S OWN measure, which the limit has proved in range; a computation over a
/// HYPOTHETICAL count (a search for the largest count a record length admits, a bound) is no item's size and never calls it: it
/// stays in 64 bits (<c>BitLayout.TableBitsAtCount</c>) or goes through <c>RecordLayout.SaturatedBound</c>.</para>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class SizeArithmeticDriftTests
{
    /// <summary>The narrowing accepts every measure an item within the limit has and refuses the next value, a negative one and a
    /// saturated one as an internal compiler error, never a clamp or a wrap.</summary>
    [Fact]
    public void ItemSize_AcceptsTheLargestAdmittedMeasure_AndRefusesEveryOther()
    {
        Assert.Equal(RecordLayout.MaxMeasure, RecordLayout.ItemSize(RecordLayout.MaxMeasure));
        Assert.Equal(8L * RecordLayout.MaxStorageBytes, RecordLayout.MaxMeasure);
        Assert.True(RecordLayout.MaxMeasure <= int.MaxValue);
        foreach (long refused in new[] { RecordLayout.MaxMeasure + 1, -1L, long.MaxValue })
            Assert.Contains("internal compiler error", Assert.Throws<InvalidOperationException>(() => RecordLayout.ItemSize(refused)).Message);
    }
}
