// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;        // PicInfo / Usage / UsageFamilies

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>⛔ WHICH OPERANDS NATIVE ARITHMETIC APPLIES TO (§2002:8.8.1.3): the usages, and the questions asked of a description and of a bound
/// operand. Which OPERATIONS use native arithmetic is <c>NativeArithmeticOperations</c>, which reads this.</summary>
internal static class NativeOperands
{
    internal static bool IsNativeUsage(Usage usage) =>
        UsageFamilies.IsFixedWidthBinary(usage)
        || usage is Usage.FloatShort or Usage.FloatLong or Usage.FloatExtended
            or Usage.Float or Usage.Double;   // COMP-1 / COMP-2: this implementation's float-short / float-long (§2023:13.16.3 comment)

    /// <summary>Whether an operand of this description makes its operation use native arithmetic (§2002:8.8.1.3).</summary>
    internal static bool IsNativeOperand(PicInfo? pic) => pic is { } p && IsNativeUsage(p.Usage);

    /// <summary>⛔ WHETHER A COMPARED OPERAND IS ONE "FOR WHICH NATIVE ARITHMETIC APPLIES": "one or both of the operands is an
    /// operand for which native arithmetic applies, the comparison proceeds by the rules of native arithmetic regardless of the mode
    /// of arithmetic in effect" (§2002:8.8.4.1.1.3, §2014:8.8.4.1.1.3). It is an item of a native usage
    /// (<see cref="IsNativeOperand(PicInfo?)"/>), or an expression or function evaluated by native arithmetic
    /// (<see cref="BoundExpr.NativeArithmeticOperation"/>), which the value of one held for the statement states too (<see cref="BoundHeldValue"/>). An item of a standard floating-point usage (FLOAT-BINARY-64 ...) is none:
    /// §2014:8.8.1.3 does not name it. Asked by the one numeric comparison of the emitter
    /// (<c>ConditionRenderer.NumericRelationalNode</c>), so a relation, an EVALUATE pair and a condition-name share the answer.</summary>
    public static bool IsNativeOperand(BoundOperand operand) => operand switch
    {
        BoundFieldOperand { Place.Item: var item } => IsNativeOperand(item.OperandPic),
        BoundComputedOperand { Expr: var expression } =>
            expression.NativeArithmeticOperation is true || expression is BoundNumRef { Place.Item: var item } && IsNativeOperand(item.OperandPic),
        _ => false,
    };
}
