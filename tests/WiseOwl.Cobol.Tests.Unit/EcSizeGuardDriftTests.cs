// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// the EC-SIZE family reaches NON-arithmetic statements through the generic fatal statement guard
/// (<c>EcEmitter.FatalAmbientGates</c>), while ARITHMETIC statements own their §2023:14.7.5 shape in
/// <c>ArithmeticEmitter.EmitArith</c>. The seam between the two is the <see cref="IArithmeticStatement"/> marker: a
/// statement that carries a SIZE ERROR phrase and does not declare it would be guarded TWICE (its own dispatch and
/// the guard's), and one that declares it without EmitArith would be guarded by nobody. The test below holds the
/// runtime exception hierarchy the guard catches.
/// </summary>
public sealed class EcSizeGuardDriftTests
{
    /// <summary>The runtime hierarchy: a size error IS a fatal exception condition (§2023:14.7.5 → §2023:14.6.13.1.3), so the
    /// statement guard's <c>catch (CobolFatalException)</c> and RunMain's boundary catch both see it; its EcName is
    /// the Table 13 level-3 name the guard's <c>when</c> filter compares.</summary>
    [Fact]
    public void CobolSizeError_IsACobolFatalException_WithItsLevel3Name()
    {
        Assert.True(typeof(CobolFatalException).IsAssignableFrom(typeof(CobolSizeError)));
        var e = CobolSizeError.ZeroDivide();
        Assert.Equal("EC-SIZE-ZERO-DIVIDE", e.EcName);
        // The level-3 name is REQUIRED: a defaulted EC-SIZE-OVERFLOW is how the outermost-quotient
        // PROHIBITED raise latched OVERFLOW where §2023:14.7.4.3 GR7 names EC-SIZE-TRUNCATION.
        // The constructor is private and every raise is a named factory that carries its name.
        Assert.Empty(typeof(CobolSizeError).GetConstructors());
        Assert.False(typeof(CobolSizeError).GetConstructors(BindingFlags.Instance | BindingFlags.NonPublic).Single().GetParameters()
            .Single(p => p.Name == "ecName").HasDefaultValue);
        Assert.StartsWith("EC-SIZE-ZERO-DIVIDE (fatal): a zero divisor", e.Message);
    }
}
