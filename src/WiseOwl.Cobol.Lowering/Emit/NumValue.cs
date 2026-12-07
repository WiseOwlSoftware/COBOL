// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ A SCALED NUMERIC VALUE AS EMIT-TREE NODES (kb/Work PB6872; DESIGN-emit-tree.md section 4): the tree twin of <see cref="NumX"/>'s scaled carrier
/// (<see cref="NumXCarrier.Scaled"/>), the value <paramref name="Unscaled"/> holds being <c>Unscaled × 10^-Scale</c>. Its carrier is the node's own type
/// (<c>long</c> or <c>Int128</c>, from <c>CarrierTypes</c> for a data item and the literal's magnitude for a constant), never a printer's spelling, so a consumer
/// converts it where the tree says, with the conversion stated. <see cref="NumX"/> stays the text the unconverted numeric families compose: the SDIDI, binary64,
/// unsigned-wide and exact-intermediate carriers have no tree form until the arithmetic families convert.
/// </summary>
/// <param name="Unscaled">The unscaled integer, typed <c>long</c> or <c>Int128</c>.</param>
/// <param name="Scale">The number of fraction digits <paramref name="Unscaled"/> carries (negative for a PICTURE P scaled integer).</param>
internal readonly record struct NumValue(EmitExpr Unscaled, int Scale);
