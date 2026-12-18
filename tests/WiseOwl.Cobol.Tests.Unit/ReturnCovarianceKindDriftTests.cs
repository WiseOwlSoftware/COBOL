// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Compiler.Binding.Model;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ ONLY AN INTERFACE-TYPED RETURNING ITEM NEEDS THE EXPLICIT C# CONVERSION TO THE UNIVERSAL CLASS. Where interface-2's
/// RETURNING item is universal, interface-1's may be any object reference (ISO §2023:9.3.8.2.3 rule 5 a)), and an
/// INTERFACE-typed value converts to the universal class only by a cast; the emitter asks
/// <see cref="ObjectRefDescriptor.IsClrInterface"/> for that, so it must answer true for exactly the interface kind.
/// </summary>
public sealed class ReturnCovarianceKindDriftTests
{
    [Fact]
    public void OnlyAnInterfaceKind_NeedsTheExplicitConversionToTheUniversalType()
    {
        // The emitter's conversion test (OoSignatureNodes.ReturnProjection) is ObjectRefDescriptor.IsClrInterface; a kind that
        // C# cannot convert to the universal class implicitly must answer true, and the class-shaped kinds false.
        foreach (var kind in Enum.GetValues<ObjectRefKind>())
        {
            var descriptor = new ObjectRefDescriptor(kind, kind is ObjectRefKind.Universal ? null : "X", false, false);
            Assert.Equal(kind is ObjectRefKind.Interface, descriptor.IsClrInterface);
        }
    }
}
