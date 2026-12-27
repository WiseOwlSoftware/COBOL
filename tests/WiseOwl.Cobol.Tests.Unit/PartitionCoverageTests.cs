// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>Every row of a partitioned test family of this assembly is run, once, by one of its partition classes
/// (<see cref="TestPartitionAudit"/>), and the audit says what is wrong when one is not.</summary>
public sealed class PartitionCoverageTests
{
    [Fact]
    public void EveryRowOfEveryFamily_IsRunOnce() => TestPartitionAudit.AssertClean(typeof(PartitionCoverageTests).Assembly);

    /// <summary>A family of three partitions over ten rows, sliced as every family is.</summary>
    public abstract class Sliced<TSlot> where TSlot : struct, ITestPartitionSlot
    {
        public const int Partitions = 3;

        [PartitionedRowSource(nameof(Mine))]
        public static IEnumerable<object[]> All() => Enumerable.Range(0, 10).Select(i => new object[] { i });

        public static IEnumerable<object[]> Mine() => TestPartitioning.SliceRows<TSlot>(All(), Partitions);
    }

    /// <summary>A family whose first partition takes all rows but two.</summary>
    public abstract class Uneven<TSlot> where TSlot : struct, ITestPartitionSlot
    {
        public const int Partitions = 3;

        [PartitionedRowSource(nameof(Mine))]
        public static IEnumerable<object[]> All() => Enumerable.Range(0, 10).Select(i => new object[] { i });

        public static IEnumerable<object[]> Mine() => All().Where(r => Math.Max(0, (int)r[0] - 7) == TSlot.Index);
    }

    private sealed class SlicedP0 : Sliced<Slot0>;
    private sealed class SlicedP1 : Sliced<Slot1>;
    private sealed class SlicedP2 : Sliced<Slot2>;
    private sealed class SlicedP1Again : Sliced<Slot1>;
    private sealed class SlicedP3 : Sliced<Slot3>;
    private sealed class UnevenP0 : Uneven<Slot0>;
    private sealed class UnevenP1 : Uneven<Slot1>;
    private sealed class UnevenP2 : Uneven<Slot2>;

    private static List<string> Violations(Type family, params Type[] partitions)
    {
        var violations = new List<string>();
        TestPartitionAudit.AuditFamily(partitions, family, violations);
        return violations;
    }

    [Fact]
    public void AWholeFamily_IsClean() =>
        Assert.Empty(Violations(typeof(Sliced<>), typeof(SlicedP0), typeof(SlicedP1), typeof(SlicedP2)));

    /// <summary>A partition class that is not there is the one thing reported: the slot, and not the shares of the others.</summary>
    [Fact]
    public void AMissingSlot_IsNamed_AndNothingElse()
    {
        string violation = Assert.Single(Violations(typeof(Sliced<>), typeof(SlicedP0), typeof(SlicedP2)));
        Assert.Contains("no partition class has slot 1:", violation, StringComparison.Ordinal);
    }

    [Fact]
    public void ADoubledSlot_IsNamedWithItsClasses()
    {
        string violation = Assert.Single(Violations(typeof(Sliced<>), typeof(SlicedP0), typeof(SlicedP1), typeof(SlicedP1Again), typeof(SlicedP2)));
        Assert.Contains("slot 1 is that of SlicedP1 and SlicedP1Again", violation, StringComparison.Ordinal);
    }

    [Fact]
    public void ASlotPastTheCount_IsNamed()
    {
        var violations = Violations(typeof(Sliced<>), typeof(SlicedP0), typeof(SlicedP1), typeof(SlicedP2), typeof(SlicedP3));
        Assert.Contains("slot 3 is that of SlicedP3: there is no such partition", Assert.Single(violations), StringComparison.Ordinal);
    }

    /// <summary>A slice that is not the even one covers every row once and is still refused: 8, 1 and 1 of 10 rows, where a share is 3 or 4.</summary>
    [Fact]
    public void AnUnevenSlice_IsNamedForEachPartition()
    {
        var violations = Violations(typeof(Uneven<>), typeof(UnevenP0), typeof(UnevenP1), typeof(UnevenP2));
        Assert.Equal(3, violations.Count);
        Assert.Contains("partition UnevenP0 holds 8 of 10 rows, outside its share of 3..4 at 3 partitions", violations[0], StringComparison.Ordinal);
    }
}
