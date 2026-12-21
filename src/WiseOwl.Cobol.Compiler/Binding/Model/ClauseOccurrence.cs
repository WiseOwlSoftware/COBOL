// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// ⛔ THE OCCURRENCE A SUBSCRIPTED data-name-n CLAUSE OPERAND NAMES: one <see cref="Position"/> per OCCURS level of the item,
/// outermost first, as the subscripts were written. A COBOL-2002 data-name-n is a user-defined word "including qualification
/// and subscription if needed" (§2002:5.1.3), and a subscript is an integer literal, a data-name, an index-name or an arithmetic
/// expression (§2002:8.4.1.2.1). Where the clause's item is identified each time a statement references it (FILE STATUS,
/// RELATIVE KEY: <c>SubscriptedClauseOperand.IdentifiedAtReference</c>), a subscript that is not a literal is evaluated then, so
/// the place built from these positions reads its subscript where the statement stores into or reads the item (§2002:14.5.4)
/// and is range-tested there (EC-BOUND-SUBSCRIPT, §2002:8.4.1.2.3 GR2). Empty for an operand written without a subscript.
/// <para>⛔ A POSITION READ AT RUN TIME IS BOUND TWICE. The clause's data-phase pass reads it, which screens it (§2002:8.4.1.2.2) and
/// lets the clause's own rules ask its arity; but a position reads its data item through the item's access path, and a later data-phase
/// pass may still move the item's record into a storage cell (a BY REFERENCE argument, an ADDRESS OF target, a BASED record:
/// <c>PtrBindBasedAndAddressablesPass</c>), so the procedure phase reads the subscripts again over the settled storage
/// (<see cref="Rebind"/>, <c>DataBinder.RebindClauseOccurrences</c>) before any place is built from them.</para>
/// </summary>
public sealed class ClauseOccurrence(IReadOnlyList<Position> positions)
{
    /// <summary>The positions, one per OCCURS level, outermost first.</summary>
    public IReadOnlyList<Position> Positions { get; private set; } = positions;

    /// <summary>The positions read again over the settled storage (the type's remarks): the same subscripts, so the same count.</summary>
    internal void Rebind(IReadOnlyList<Position> positions)
    {
        if (positions.Count != Positions.Count)
            throw new InvalidOperationException($"a clause operand's subscripts read again as {positions.Count} positions, not {Positions.Count}");
        Positions = positions;
    }

    /// <summary>No subscript: the item's own place.</summary>
    public static readonly ClauseOccurrence None = new([]);

    /// <summary>The occurrence integer-literal <paramref name="subscripts"/> select, fixed when the program is compiled.</summary>
    public static ClauseOccurrence Of(IReadOnlyList<int> subscripts) =>
        subscripts.Count == 0 ? None : new([.. subscripts.Select(n => (Position)new PositionConstant(n))]);

    /// <summary>The occurrence numbers when every subscript is an integer constant (the occurrence is then fixed when the program is
    /// compiled, and two references are one item exactly when these are equal); null when a subscript is read at run time.</summary>
    public IReadOnlyList<int>? Constants =>
        Positions.All(p => p.Int32Literal is not null) ? [.. Positions.Select(p => p.Int32Literal!.Value)] : null;

    /// <summary>The data items the subscripts read when the occurrence is identified: a contained program's input-output statement on a GLOBAL
    /// file identifies the occurrence too (§2002:12.3.4.7.3 GR1's NOTE), so these join the items its place table holds
    /// (<c>FileModel.ClauseOperandItems</c>).</summary>
    public IEnumerable<DataItem> ItemsRead => Positions.SelectMany(ItemsReadBy);

    private static IEnumerable<DataItem> ItemsReadBy(Position position) => position switch
    {
        PositionItemRead read => [read.Item],
        PositionBinary binary => ItemsReadBy(binary.Left).Concat(ItemsReadBy(binary.Right)),
        PositionNegate negate => ItemsReadBy(negate.Operand),
        PositionGroup group => ItemsReadBy(group.Inner),
        _ => [],
    };
}
