// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ TEMPORARY INTEROP, DELETED AT THE SWITCHOVER: THE HOLE ADAPTERS OF AN OPERAND'S CHARACTERS (DESIGN-emit-tree.md section 5). An emitter that still composes C# text takes
/// <see cref="OperandCharacters"/>' node as one hole. A converted member takes the node directly and never names this file.
/// </summary>
internal static class OperandText
{
    /// <summary><see cref="OperandCharacters.AsString"/> as one hole.</summary>
    public static string AsString(BoundOperand op, NumericRenderer num, bool deSign = false, SendingRef sending = SendingRef.Normal, PicCategory? characterCategory = null) =>
        Hole(num, chars => chars.AsString(op, deSign, sending, characterCategory));

    /// <summary><see cref="OperandCharacters.AsTransferString"/> as one hole.</summary>
    public static string AsTransferString(BoundOperand op, NumericRenderer num, string context) => Hole(num, chars => chars.AsTransferString(op, context));

    /// <summary>A data item's characters (<see cref="FieldCharacters.Of"/>) as one hole, in the tree of the unit being emitted.</summary>
    public static string FieldImage(Place p) => PlaceRenderer.Hole((TreeEmission tree) => new FieldCharacters(tree).Of(p, deSign: false, SendingRef.Normal, deviceComma: null));

    private static string Hole(NumericRenderer num, Func<OperandCharacters, EmitExpr> build) => PlaceRenderer.Hole((TreeEmission _) => build(new OperandCharacters(num)));
}
