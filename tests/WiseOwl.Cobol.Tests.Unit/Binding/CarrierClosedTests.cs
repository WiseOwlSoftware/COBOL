// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Binding;

/// <summary>
/// <see cref="Carrier"/> is closed (kb/Work PB6849, plan finding F7): no illegal state is constructible, and the one state a struct
/// cannot forbid, <c>default(Carrier)</c>, is <see cref="CarrierKind.None"/>, which every reader refuses. Each test is one
/// illegal state: a scalar kind with a class, an object reference with no class, a default read as <c>long</c>, a <c>with</c>.
/// </summary>
public sealed class CarrierClosedTests
{
    /// <summary>The enum's zero member is not a carrier, so a default carrier can never mean <c>long</c>.</summary>
    [Fact]
    public void TheZeroKind_IsNone()
    {
        Assert.Equal(CarrierKind.None, default(CarrierKind));
        Assert.Equal(CarrierKind.None, default(Carrier).Kind);
        Assert.NotEqual(Carrier.Int64, default);
    }

    /// <summary>The type-identity key refuses a default carrier rather than spelling it.</summary>
    [Fact]
    public void KeyText_RefusesTheDefaultCarrier() =>
        Assert.Throws<InvalidOperationException>(() => default(Carrier).KeyText);

    /// <summary>The C# printer refuses a default carrier rather than spelling it.</summary>
    [Fact]
    public void EmitType_RefusesTheDefaultCarrier() =>
        Assert.Throws<ArgumentOutOfRangeException>(() => default(Carrier).EmitType());

    /// <summary>No public constructor: a carrier is built only by its factories, so no payload can ride a scalar kind and no
    /// kind can be paired with a class by hand.</summary>
    [Fact]
    public void NoPublicConstructor() =>
        Assert.Empty(typeof(Carrier).GetConstructors(BindingFlags.Public | BindingFlags.Instance));

    /// <summary>No settable or init-only property, so a <c>with</c> expression cannot rebuild a carrier into an illegal state.</summary>
    [Fact]
    public void NoPropertyCanBeSet() =>
        Assert.All(typeof(Carrier).GetProperties(BindingFlags.Public | BindingFlags.Instance), p => Assert.Null(p.SetMethod));

    /// <summary>An object reference needs a class: the factory refuses <c>default(ClassRef)</c>, and a class reference refuses a
    /// blank name.</summary>
    [Fact]
    public void AnObjectReference_NeedsAClass()
    {
        Assert.Throws<ArgumentException>(() => Carrier.ObjectReference(default));
        Assert.ThrowsAny<ArgumentException>(() => new ClassRef(null!));
        Assert.ThrowsAny<ArgumentException>(() => new ClassRef(""));
        Assert.ThrowsAny<ArgumentException>(() => new ClassRef(" "));
    }

    /// <summary>Every scalar factory carries no class, and two carriers of one class compare equal whoever built them.</summary>
    [Fact]
    public void ScalarsCarryNoClass_AndObjectReferencesCompareByClass()
    {
        foreach (var c in new[]
                 {
                     Carrier.Int64, Carrier.Int128, Carrier.UInt64, Carrier.UInt128, Carrier.Double, Carrier.Single,
                     Carrier.Decimal, Carrier.String, Carrier.Pointer, Carrier.ProgramPointer, Carrier.FunctionPointer,
                     Carrier.MessageTag, Carrier.Unstored,
                 })
        {
            Assert.NotEqual(CarrierKind.None, c.Kind);
            Assert.NotEqual(CarrierKind.ObjectReference, c.Kind);
            Assert.Equal(default, c.Class);
        }
        var a = Carrier.ObjectReference(new ClassRef("MYCLASS"));
        Assert.Equal(CarrierKind.ObjectReference, a.Kind);
        Assert.Equal(a, Carrier.ObjectReference(new ClassRef("MYCLASS")));
        Assert.NotEqual(a, Carrier.ObjectReference(new ClassRef("OTHER")));
        Assert.Equal("MYCLASS?", a.KeyText);
    }
}
