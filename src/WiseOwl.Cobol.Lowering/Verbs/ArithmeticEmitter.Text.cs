// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>⛔ THE ARITHMETIC EMITTER'S DOORS (<see cref="EmitFamilies.Doors"/>; kb/Work PB6906 decision 9): the text the families that are not converted yet still take
/// from it, and the text of a place's store that the place family still writes. A member of no family; it dies with the switchover.</summary>
internal sealed partial class ArithmeticEmitter
{
    /// <summary>A store into a place the tree builds nothing for, as the text <see cref="PlaceRenderer.Write"/> writes for it, its value one hole.</summary>
    private void WriteText(Place target, EmitExpr value) => ctx.Writer.Line(PlaceRenderer.Write(target, EmitHole.Text(value)));

    /// <summary>The fill of a reference-modified boolean receiver by a figurative bit pattern (the one figurative slice fill MOVE also uses).</summary>
    private void FillSliceText(RefModPlace slice, string bits) => ctx.Writer.Line(PlaceRenderer.WriteFill(slice, EmitText.CsLiteral(bits)));

    /// <summary>The optional <c>blankWhenZero</c> argument text for a numeric-edited store when the receiver
    /// carries BLANK WHEN ZERO (ISO §2023:13.18.8 — zero stores all spaces, MOVE and arithmetic alike).</summary>
    public static string BwzFlag(DataItem item) => item.BlankWhenZero ? ", blankWhenZero: true" : "";

    /// <summary><see cref="Narrow(EmitBuilder, EmitExpr, DataItem)"/> as text, for the emitters that are not converted yet.</summary>
    public static string Narrow(string expr, DataItem item) => NarrowingOf(item.Pic) switch
    {
        StoreNarrowing.UnsignedWide => $"unchecked((UInt128)({expr}))",
        StoreNarrowing.UnsignedLong => $"(ulong)({expr})",
        StoreNarrowing.Wide => expr,
        _ => $"(long)({expr})",
    };

    /// <summary>The unchecked keep of §2023:14.7.4.3 rule 7 (<see cref="ProhibitedInexactKeep"/>) around the text <paramref name="emit"/> writes, for a report printable
    /// item's implicit COMPUTE.</summary>
    internal static void EmitProhibitedInexactKeep(CodeWriter w, NameAllocator names, Action emit)
    {
        using (w.Block("try")) emit();
        w.Line(RuntimeApi.ProhibitedInexactKeepCatch($"__cse{names.NextEc()}"));
    }
}
