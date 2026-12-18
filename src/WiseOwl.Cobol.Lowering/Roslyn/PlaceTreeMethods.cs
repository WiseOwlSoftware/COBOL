// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// ⛔ THE STORAGE AN OBJECT-ORIENTED METHOD ACTIVATION HOLDS OF ITS OWN (kb/Work PB7251 wave D6; ISO §2023:8.6.4): the places of a method's body that name what the method
/// declares rather than the class — a formal's presence parameter (<see cref="DeclareParameter"/>) and the occurrence cell of an index-name its LOCAL-STORAGE or LINKAGE table
/// declares (§2023:3.5, an index IS its occurrence number), which is a local of the activation, re-initialized each time, and never a member of the class: the method declares
/// it as the local of its <see cref="IndexCellLocal"/> (<see cref="Declare"/>), as it declares its roots' locals.
/// </summary>
internal sealed partial class PlaceTree
{
    /// <summary>The boolean that is TRUE when the method formal's argument was omitted (§2023:8.8.4.8.4 GR1): the presence parameter the method being built declared
    /// (<see cref="DeclareParameter"/>), read through the enclosing method inside its dispatcher.</summary>
    public EmitExpr MethodPresence(OmittedProbe.MethodFlag flag) => Presence(flag);

    /// <summary>The local of the method being built that holds the index cell <paramref name="cell"/> (its <see cref="IndexCellLocal"/>), or null when the cell is the class's
    /// member. A cell is its table's own (<see cref="IndexDeclaration"/>), so only the method that declares the table names it.</summary>
    private EmitPlace? MethodIndexCell(string cell) => TryLocal(new IndexCellLocal(cell), out var local) ? _b.LocalAt(local) : null;
}

/// <summary>The identity of a method's index-name cell (<see cref="IndexDeclaration.Cell"/>), the local each activation holds the occurrence number of a LOCAL-STORAGE or
/// LINKAGE table's index-name in (ISO §2023:8.6.4): a local the Roslyn backend declares of its own, so a kind of its own (<see cref="MethodLocal"/>).</summary>
internal sealed record IndexCellLocal(string Cell) : MethodLocal;
