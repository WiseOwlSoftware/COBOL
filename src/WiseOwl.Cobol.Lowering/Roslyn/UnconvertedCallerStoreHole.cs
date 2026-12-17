// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// ⛔ TEMPORARY INTEROP, DELETED AT THE SWITCHOVER: THE HOLE A TEXT CALLER OF PlaceRenderer.Write GETS (kb/Work PB7251, DESIGN-emit-tree.md section 5): <c>PlaceRenderer.Write</c> has callers that still hand it the value they store
/// as C# text and splice the statement it returns into their own text. This door builds the store as a node (<see cref="PlaceTree.Write"/>), the value the caller wrote entering it
/// as unconverted text of the type the place holds (the one thing that text can be: C# compiled it into that store), and returns the statement as a hole. It belongs to no family: it
/// leaves with its last caller, when every family states the value it stores as a node.
/// </summary>
internal static class UnconvertedCallerStoreHole
{
    /// <summary>The store of the C# text <paramref name="value"/> into <paramref name="place"/> as a hole, or false when <see cref="PlaceTree"/> states no tree for the place or builds more than one statement for it.</summary>
    public static bool TryWrite(TreeEmission tree, Place place, string value, out string statement)
    {
        statement = "";
        using var scope = tree.Builder.Family(EmitFamily.PlaceAccess);
        var stored = tree.Builder.Text(value, tree.Places.StoredType(place));
        if (!tree.Places.TryWrite(place, stored, out var node) || node is not ExprStmt) return false;
        statement = EmitHole.Text(node);
        return true;
    }

    /// <summary>The C# text <paramref name="value"/> a caller that still composes text hands a hole adapter of <c>PlaceRenderer</c> (a leaf vector, a variable-length group's
    /// carrier, a record image and its extent table), as unconverted text of the type the node it enters takes: the one thing that text can be, since C# compiled it there.</summary>
    public static EmitExpr Value(TreeEmission tree, string value, EmitType type) => tree.Builder.Text(value, type);
}
