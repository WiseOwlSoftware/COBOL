// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// THE STORE THROUGH A LEVEL-66 RENAMES ALIAS, AS NODES. The alias is "an alphanumeric group item" over the record's storage
/// (§2023:13.18.45.4 GR2), so a store through it is the alphanumeric store of the value at the span's width, its slices then distributed into the leaves it spans left
/// to right. There is no second storage: a write through the alias shows through every renamed item, and a write through a renamed item shows through the alias.
/// </summary>
internal sealed partial class PlaceTree
{
    /// <summary>The store of <paramref name="rhs"/> into <paramref name="alias"/>: a one-leaf alias is its leaf's store; otherwise the value is stored at the span's width into a block
    /// local and each leaf takes its slice. Every leaf is already its cell's storage image or a byte slice of it (<c>PlaceBuilder.SpanLeafPlace</c>), so each slice is stored as it
    /// stands.</summary>
    private EmitStmt WriteRenames(RenamesPlace alias, EmitExpr rhs)
    {
        if (alias.BitWindow is { } window) return WriteRenamesBits(window, rhs);
        if (alias.Leaves.Count == 1) return Write(alias.Leaves[0], rhs);
        var text = new PrimitiveType(Primitive.String);
        var span = _b.NewLocal("__ren", text);
        var store = RuntimeRefs.CobolString.Store;
        var statements = new List<EmitStmt> { _b.LocalDecl(span, _b.Call(store, null, rhs, _b.Constant(Int, alias.Widths.Sum()), _b.Omitted(store, 2), _b.Omitted(store, 3))) };
        int offset = 0;
        for (int i = 0; i < alias.Leaves.Count; i++)
        {
            int width = alias.Widths[i];   // a partial part's width is its slice, not the item's
            statements.Add(Write(alias.Leaves[i], _b.Call(RuntimeRefs.String.Substring_Int32_Int32, _b.Load(_b.LocalAt(span)), _b.Constant(Int, offset), _b.Constant(Int, width))));
            offset = RecordLayout.Advance(offset, width);
        }
        return _b.Block([.. statements]);
    }

    /// <summary>The value of an alias over bit storage (<see cref="RenamesPlace.BitWindow"/>): its window of the holding group's storage
    /// image, the bits from its first bit packed into the window's bytes — §2002:13.16.43.3 GR2's alphanumeric group item.</summary>
    private EmitExpr ReadRenamesBits(RenamesBitWindow window) =>
        _b.Call(RuntimeRefs.CobolBits.Pack_String_Int32, null,
            _b.Call(RuntimeRefs.CobolBits.ReadWindow, null, GroupImage(window.Group, transfer: false, "RENAMES bit window of"),
                _b.Constant(Int, window.StartBit), _b.Constant(Int, window.Bits)),
            _b.Constant(Int, window.Bits));

    /// <summary>The store of <paramref name="rhs"/> into an alias over bit storage: the value at the window's width in bytes, its
    /// bits written over the window of the holding group's storage image, and the image stored back into the group, so every item the
    /// window covers — the bit items, the implicit filler bits among them and any character item — takes the bits that lie in it.</summary>
    private EmitStmt WriteRenamesBits(RenamesBitWindow window, EmitExpr rhs)
    {
        var store = RuntimeRefs.CobolString.Store;
        var value = _b.Call(store, null, rhs, _b.Constant(Int, window.Bits / BitLayout.BitsPerCharacter), _b.Omitted(store, 2), _b.Omitted(store, 3));
        var bits = _b.Call(RuntimeRefs.CobolBits.Unpack, null, value, _b.Constant(Int, window.Bits));
        var image = _b.Call(RuntimeRefs.CobolBits.WriteWindow, null,
            GroupImage(window.Group, transfer: false, "RENAMES bit window of"), _b.Constant(Int, window.StartBit), bits);
        return WriteGroupImage(window.Group, image, "RENAMES bit window of");
    }
}
