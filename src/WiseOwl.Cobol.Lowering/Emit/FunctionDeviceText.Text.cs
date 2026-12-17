// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>The text door of <see cref="FunctionDeviceText"/>: <see cref="DisplayDeviceText.Of"/>'s text path (the DISPLAY statements the node path refuses) asks for the characters of a numeric function's
/// returned value as the C# text the node prints as. It dies with <see cref="DisplayDeviceText"/> when that path does.</summary>
internal sealed partial class FunctionDeviceText
{
    /// <summary>The C# string expression DISPLAY evaluates for <paramref name="op"/> when it is a numeric function's returned value, else null.</summary>
    public static string? Of(BoundOperand op, NumericRenderer num) => Node(op, num) is { } node ? EmitHole.Text(node) : null;
}
