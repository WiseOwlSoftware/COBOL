// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary><c>receiver[index] op= value</c>, a compound assignment through an indexer's accessors (ECMA-334 §12.21.4): <paramref name="Receiver"/> and <paramref name="Index"/>
/// are each evaluated once, the element read by <paramref name="Getter"/>, combined with <paramref name="Value"/> by <paramref name="Op"/>, and stored by <paramref name="Setter"/>
/// at the same receiver and index. A statement expression only (its type is void). The checker holds it to its expansion, the setter's call of the getter's call combined
/// (<see cref="Expansion"/>), so its accessors, index and operator are typed as those calls are. VALIDATE adds an invalid kind to the indicator of one occurrence this way
/// (§2023:14.9.50.4 GR5, GR6 e). The IL is C#'s: the receiver and the index held in temporaries, then the getter's and the setter's calls on them.</summary>
public sealed record IndexerCompound(EmitExpr Receiver, MethodTarget Getter, MethodTarget Setter, EmitExpr Index, BinaryOp Op, EmitExpr Value) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => new PrimitiveType(Primitive.Void);

    /// <summary>What the node means, with the receiver and the index written twice: <c>receiver.set_Item(index, receiver.get_Item(index) op value)</c>.</summary>
    public Call Expansion() => new(Setter, Receiver, [Index, new Binary(Op, new Call(Getter, Receiver, [Index]) { Origin = Origin }, Value, false) { Origin = Origin }, ]) { Origin = Origin };
}
