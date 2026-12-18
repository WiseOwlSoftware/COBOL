// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE ONE NODE OF THE ALPHANUMERIC FIT (§2023:14.9.25.4 GR6: "When an alphanumeric, alphanumeric-edited, national, or national-edited data item is a receiving operand,
/// alignment and any necessary space filling shall take place as defined in 14.6.8"; right-justified for a JUSTIFIED receiver, §2023:13.18.32.4 GR2): <c>CobolString.Store</c>
/// of the characters to the receiver's width. The elementary MOVE's receiving half (<see cref="ElementaryMoveConverter.CharacterStore"/>), the group MOVE
/// (<see cref="GroupMove"/>: "treated exactly as if it were an alphanumeric to alphanumeric elementary move", §2023:14.9.25.4 GR4) and every storage-area store fit through it.
/// </summary>
internal static class AlphanumericMove
{
    private static readonly PrimitiveType IntType = new(Primitive.Int32);
    private static readonly PrimitiveType BoolType = new(Primitive.Boolean);
    private static readonly PrimitiveType CharType = new(Primitive.Char);

    /// <summary><c>CobolString.Store</c> of <paramref name="characters"/> to <paramref name="width"/> positions, right-justified when <paramref name="justified"/>.</summary>
    internal static EmitExpr Fit(EmitBuilder b, EmitExpr characters, int width, bool justified) => Fit(b, characters, b.Constant(IntType, width), justified);

    /// <summary><see cref="Fit(EmitBuilder, EmitExpr, int, bool)"/> to a <paramref name="width"/> known only at execution (an <c>int</c>): an ANY LENGTH receiver's carrier length
    /// (§2023:13.18.2.4 GR1b) or a reference-modified receiver's bytes (§2023:8.4.3.3.4 GR6).</summary>
    internal static EmitExpr Fit(EmitBuilder b, EmitExpr characters, EmitExpr width, bool justified) =>
        b.Call(RuntimeRefs.CobolString.Store, null, characters, width, b.Constant(BoolType, justified), b.Constant(CharType, ' '));
}
