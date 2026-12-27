// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Intrinsics;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering;

/// <summary>The intrinsic call builder binds the overload C# would and folds a constant call to its value (§2023:15.36 FACTORIAL: 5! = 120).</summary>
public sealed class IntrinsicNodesTests
{
    [Fact]
    public void AConstantCall_FoldsToTheValueOfTheRuntimeBody()
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.IntrinsicFunctions);
        var i = new IntrinsicNodes(b);
        var folded = i.Body(IntrinsicBody.Factorial, b.Constant(new PrimitiveType(Primitive.Int64), 5L));
        Assert.False(folded is Call, "the constant call is folded: " + folded.GetType().Name);
    }

    [Fact]
    public void ANoSuchBody_IsRefusedLoudly()
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.IntrinsicFunctions);
        var i = new IntrinsicNodes(b);
        Assert.Throws<InvalidOperationException>(() => i.Body(new RuntimeBody(nameof(NumericArguments), "NoSuchBody")));
    }
}
