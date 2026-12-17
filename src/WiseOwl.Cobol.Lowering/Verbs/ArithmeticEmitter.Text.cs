// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>⛔ THE ARITHMETIC EMITTER'S DOORS (<see cref="EmitFamilies.Doors"/>; kb/Work PB6906 decision 9): the text the families that are not converted yet still take
/// from it, and the text of a place's store that the place family still writes. A member of no family; it dies with the switchover.</summary>
internal sealed partial class ArithmeticEmitter
{

    /// <summary>The optional <c>blankWhenZero</c> argument text for a numeric-edited store when the receiver
    /// carries BLANK WHEN ZERO (ISO §2023:13.18.8 — zero stores all spaces, MOVE and arithmetic alike).</summary>
    public static string BwzFlag(DataItem item) => item.BlankWhenZero ? ", blankWhenZero: true" : "";

    /// <summary><see cref="NumValue.Narrowed"/> to <see cref="NumValue.NarrowedCarrier"/> as text, for the emitters that are not converted yet.</summary>
    public static string Narrow(string expr, DataItem item) => NumValue.NarrowedCarrier(item.Pic!).Kind switch
    {
        Primitive.UInt128 => $"unchecked((UInt128)({expr}))",
        Primitive.UInt64 => $"(ulong)({expr})",
        Primitive.Int128 => expr,
        _ => $"(long)({expr})",
    };
}
