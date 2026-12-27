// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ISO/IEC 1989:2023 §2023:16.2.1.2 GR2: "If resources needed to create a new object are not available,
/// the returned object reference is set to NULL, and the EC-OO-RESOURCE exception condition is set to exist and is
/// propagated back to the runtime element that invoked the New method." Every New form reaches the ONE body
/// <see cref="__FACTORY_BASE.__New"/>; a golden cannot exhaust memory, so these cases inject the allocation failure
/// through the creation seam <c>__Create</c> that every emitted factory overrides.
/// </summary>
public sealed class StandardClassBaseNewResourceTests
{
    private sealed class Thing : BASE
    {
        protected override __FACTORY_BASE __FactoryOfClass => ThingFactory.Instance;
    }

    private sealed class ThingFactory(bool exhausted) : __FACTORY_BASE
    {
        public static readonly ThingFactory Instance = new(exhausted: false);

        protected override BASE __Create() => exhausted ? throw new OutOfMemoryException() : new Thing();
    }

    [Fact]
    public void New_CreatesTheFactorysClass_AndFactoryObjectReturnsThatFactory()
    {
        // New's result is the universal object type (it crosses as §2023:16.2's ACTIVE-CLASS returning item).
        var made = Assert.IsType<Thing>(ThingFactory.Instance.__New());
        Assert.Same(ThingFactory.Instance, made.__FactoryObject());   // §2023:16.2.2.2 GR1
    }

    [Fact]
    public void New_WhenResourcesAreUnavailable_AndCheckingIsOff_ReturnsNull()
    {
        RunUnit.Current.Exceptions.SetChecking(CheckedCondition.OoResource, false);
        Assert.Null(new ThingFactory(exhausted: true).__New());
    }

    [Fact]
    public void New_WhenResourcesAreUnavailable_AndCheckingIsOn_RaisesEcOoResource()
    {
        RunUnit.Current.Exceptions.SetChecking(CheckedCondition.OoResource, true);
        try
        {
            var ex = Assert.Throws<CobolFatalException>(() => new ThingFactory(exhausted: true).__New());
            Assert.Equal("EC-OO-RESOURCE", ex.EcName);
        }
        finally { RunUnit.Current.Exceptions.SetChecking(CheckedCondition.OoResource, false); }
    }
}
