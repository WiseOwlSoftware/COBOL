// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.IO;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>The keys of a SORT or MERGE and the collating sequence they are compared under (ISO §2023:14.9.40.4 GR5, GR8; §2023:14.9.24.4 GR5), as the runtime's arguments.</summary>
internal sealed class SortKeyEmitter(EmitContext ctx)
{
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Flag = new(Primitive.Boolean);

    private EmitBuilder B => ctx.RequiredTree("an input-output statement").Builder;

    private TreeEmission Tree => ctx.Tree ?? throw new InvalidOperationException("a SORT's or MERGE's keys is emitted where no unit tree is open");

    /// <summary>The runtime key-descriptor array for a statement's compile-time key descriptors (offset/length BYTE windows into the SD record image, the class that selects the
    /// comparator and the numeric profile that decodes a numeric window, ISO §2023:14.9.40.3 SR6e / GR5 / GR8), each with its record type's layout when a variable-length
    /// member precedes it (<see cref="KeyedIoEmitter.ContiguousLayout"/>, the one layout that decomposes the record).</summary>
    public EmitExpr Keys(IReadOnlyList<BoundSortMergeKey> keys)
    {
        var b = B;
        var ctor = RuntimeRefs.CobolSort_Key.New;
        var types = ctor.ParameterTypes;
        return b.ArrayInit(RuntimeRefs.Types.CobolSort_Key, [.. keys.Select(k => WithUnit(k, b.New(ctor, b.Constant(Int, k.Offset), b.Constant(Int, k.Length), b.Constant(Flag, k.Descending),
            b.Constant(types[3], (int)KeyClassOf(k.Class)), k.Item is { } item ? Tree.Places.ProfileValue(item) : b.Default(types[4]),
            k.LayoutRecord is { } record ? KeyedIoEmitter.ContiguousLayout(b, Tree.Places, record) : b.Omitted(ctor, 5),
            k.Item?.Pic is { } pic && SendingRef.Normal.FloatChecked(pic) ? b.Constant(Flag, true) : b.Omitted(ctor, 6))))]);

        // The bytes of one character position, stated only where they are not the one byte of every usage but national.
        EmitExpr WithUnit(BoundSortMergeKey k, New key) =>
            k.Unit == 1 ? key : b.ObjectInit(key, b.PropertyInit(RuntimeRefs.CobolSort_Key.Unit, b.Constant(Int, k.Unit)));
    }

    /// <summary>⛔ THE ONE MAPPING between the binder's <see cref="CollatingClass"/> and the runtime's <c>CobolSort.KeyClass</c> — the two enumerations state the SAME ISO rule
    /// (§2023:14.9.40.4 GR5 / §2023:14.9.24.4 GR5 select a key's comparator by the key's class), and this exhaustive switch makes a member added to one and not the other a
    /// refusal here rather than a silently mis-emitted comparator.</summary>
    private static CobolSort.KeyClass KeyClassOf(CollatingClass cls) => cls switch
    {
        CollatingClass.Alphanumeric => CobolSort.KeyClass.Alphanumeric,
        CollatingClass.National => CobolSort.KeyClass.National,
        CollatingClass.Boolean => CobolSort.KeyClass.Boolean,
        CollatingClass.Numeric => CobolSort.KeyClass.Numeric,
        _ => throw new ArgumentOutOfRangeException(nameof(cls), cls, "unmapped collating class"),
    };

    /// <summary>A collation argument for a statement's GR5-resolved sequence <paramref name="def"/> (<see cref="ObjectComputerEmit.CollationOf"/>).</summary>
    public EmitExpr? Weights(AlphabetDef? def, bool national) => ObjectComputerEmit.CollationOf(B, ctx.RequiredTree("a statement's collating sequence"), ctx.Data.Configuration, def, national);
}
