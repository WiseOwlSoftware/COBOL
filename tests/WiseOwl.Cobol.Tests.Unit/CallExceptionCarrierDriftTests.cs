// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// <see cref="CobolCallException.CarriedNames"/> is what a CALL site's emitted catch arms filter on
/// (<c>CallSiteEmitter.EnabledOtherCallNames</c> — ISO §2023:14.9.4.4 GR3h item 2's second disjunct), so a level-3 name
/// this carrier can raise but that the list omits reaches NO arm at all: with checking enabled the condition
/// silently bypasses its declarative and terminates the run unit instead. That is exactly how
/// EC-FUNCTION-NOT-FOUND can go unhandled: nothing in the tree contradicts a name that is
/// simply absent from a lookup. A STALE entry costs the other way: a dead disjunct in the filter of every CALL
/// statement compiled under that name's checking.
/// </summary>
public sealed class CallExceptionCarrierDriftTests
{
    /// <summary>The list is the CALL emitter's filter, so every member must be a registered level-3 name — a
    /// typo would silently narrow the arm rather than fail anything.</summary>
    [Fact]
    public void EveryCarriedName_IsARegisteredLevel3Condition()
    {
        foreach (string name in CobolCallException.CarriedNames)
        {
            Assert.True(ExceptionCatalog.TryGet(name, out var info), $"{name} is not a registered exception-name");
            Assert.Equal(3, info.Level);
        }
    }

    /// <summary>ISO §2023:14.9.4.4 GR3h item 1's partition, checked on the carrier's own name set: exactly the
    /// EC-PROGRAM-* and EC-EXTERNAL-* members answer true, and at least one member does not — the CALL
    /// emitter's two arms both exist only because the set is genuinely mixed.</summary>
    [Fact]
    public void IsProgramOrExternal_PartitionsTheCarriedNames()
    {
        var family = CobolCallException.CarriedNames.Where(CobolCallException.IsProgramOrExternal).ToList();
        var other = CobolCallException.CarriedNames.Except(family).ToList();
        Assert.All(family, n => Assert.True(n.StartsWith("EC-PROGRAM-", StringComparison.Ordinal)
            || n.StartsWith("EC-EXTERNAL-", StringComparison.Ordinal)));
        Assert.NotEmpty(other);
        Assert.All(other, n => Assert.False(CobolCallException.IsProgramOrExternal(n)));
        Assert.All(CobolCallException.CarriedNames, n => Assert.True(CobolCallException.CanCarry(n)));
        Assert.False(CobolCallException.CanCarry("EC-BOUND-SUBSCRIPT"));
    }
}
