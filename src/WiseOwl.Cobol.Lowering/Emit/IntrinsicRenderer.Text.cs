// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>The text door of <see cref="IntrinsicRenderer"/>: <see cref="OperandText.AsString"/> reads a string-class function result as C# text. It dies with that text channel.</summary>
internal sealed partial class IntrinsicRenderer
{
    /// <summary>A string-class function's value as the C# text its node prints as.</summary>
    public string RenderString(BoundIntrinsicCall ic) => EmitHole.Text(RenderStringNode(ic));
}
