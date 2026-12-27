// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.CompilerServices;
using WiseOwl.Cobol.Runtime.Values.Tables;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>The dynamic-capacity table runtime (ISO §2023:8.5.1.9; <c>CobolDynTable&lt;T&gt;</c>) at the seams the wave-67
/// group O notes measured wrong: the §2023:14.6.9.2 recreation, the §2023:8.5.1.9.5 INITIALIZED seed of a
/// created element and the §2023:8.5.1.9.6 GR2 resource-bounded maximum capacity. Checking is off in
/// these tests, so the nonfatal and fatal conditions take their "no exception" outcomes; the goldens under
/// <c>pb1*_dyn_*</c> of <c>conformance-suite/cases/</c> cover them with checking on.</summary>
public sealed class CobolDynTableTests
{
    /// <summary>16 KiB per element, so MaxOccurrences elements are ~16 TiB — more than any host's memory plus swap,
    /// so the allocation is refused outright (the same technique as
    /// <c>CobolDynStringTests.SetSize_StorageNotAvailable_LeavesTheSizeUnchanged</c>), never a slow partial commit.
    /// Kept well below the CLR's limit on an array element's size (a 1 MiB element is a TypeLoadException, not an
    /// allocation failure — measured) and small enough that a seed returning it BY VALUE is safe on a test
    /// thread's stack.</summary>
    [InlineArray(2048)]
    private struct Chunk { private long _e; }

    private static CobolDynTable<string> Strings(int min) => new(() => "SEED", min, null, initialized: false);

    /// <summary>§2023:8.5.1.9.6 GR2: "The fatal EC-BOUND-TABLE-LIMIT exception condition shall exist when an operation
    /// attempts to increase the capacity of a dynamic-capacity table to a value higher than the maximum capacity of
    /// the table based on the resources available at runtime" — with checking off the explicit SET leaves the
    /// capacity unchanged (§2023:14.9.39.4 GR30) instead of an OutOfMemoryException escaping.</summary>
    [Fact]
    public void SetCapacity_BeyondRuntimeResources_LeavesTheCapacityUnchanged()
    {
        var t = new CobolDynTable<Chunk>(() => default, 0, null, initialized: false);
        t.SetCapacity(CobolDynTable<Chunk>.MaxOccurrences);
        Assert.Equal(0, t.Capacity);
    }

    /// <summary>The IMPLICIT path shares the one growth primitive: a receiving reference the runtime cannot hold
    /// hands back the benign scratch slot with the capacity unchanged.</summary>
    [Fact]
    public void RefReceiving_BeyondRuntimeResources_LeavesTheCapacityUnchanged()
    {
        var t = new CobolDynTable<Chunk>(() => default, 0, null, initialized: false);
        t.RefReceiving(CobolDynTable<Chunk>.MaxOccurrences)[0] = 7;
        Assert.Equal(0, t.Capacity);
    }

    /// <summary>§2023:14.6.9.2: "further elements are created and filled with spaces until the current capacity of the
    /// table is equal to its minimum capacity" — the receiver's stale occurrences are freed, never kept by a
    /// minimum clamp.</summary>
    [Fact]
    public void FromCurrentImage_ShorterThanTheMinimum_SpaceFillsUpToTheMinimum()
    {
        var t = Strings(min: 3);
        for (int i = 1; i <= 4; i++) t.RefReceiving(i) = $"OL{i}";
        t.FromCurrentImage("AAA", 3, "   ", (_, x) => x);
        Assert.Equal(3, t.Capacity);
        Assert.Equal(["AAA", "   ", "   "], [t.RefSending(1), t.RefSending(2), t.RefSending(3)]);
    }

    /// <summary>The recreation takes the SENDER's count above the minimum, and a later shorter sender lowers it
    /// again — the table is a copy of the sender, not a SET.</summary>
    [Fact]
    public void FromCurrentImage_TakesTheSendersCapacity()
    {
        var t = Strings(min: 1);
        t.FromCurrentImage("AAABBBCCC", 3, "   ", (_, x) => x);
        Assert.Equal(3, t.Capacity);
        t.FromCurrentImage("DDD", 3, "   ", (_, x) => x);
        Assert.Equal(1, t.Capacity);
        Assert.Equal("DDD", t.RefSending(1));
    }

    /// <summary>One seed makes every occurrence: the ones the table opens with (§2023:14.6.2.3.2 GRL2.6, "all the occurrences, if any, of
    /// the table are then initialized") and the ones a receiving reference or a SET creates (§2023:8.5.1.9.5), each at its own
    /// occurrence number (§2023:14.9.20.4 GR6 a) 3).</summary>
    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void EveryOccurrence_TakesTheSeedAtItsOwnNumber(bool initialized)
    {
        var t = new CobolDynTable<string>(n => "S" + n, 1, null, initialized, 2);
        Assert.Equal(["S1", "S2"], t.CurrentOccurrences.ToArray());
        t.RefReceiving(4) = "X";
        t.CapacityUpBy(1);
        Assert.Equal(["S1", "S2", "S3", "X", "S5"], t.CurrentOccurrences.ToArray());
    }
}
