// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// The occurrence a subscripted data-name-n clause operand names: one <see cref="Position"/> per OCCURS level of the item,
/// outermost first, as the subscripts were written. A COBOL-2002 data-name-n is a user-defined word "including qualification
/// and subscription if needed" (§2002:5.1.3), and a subscript is an integer literal, a data-name, an index-name or an arithmetic
/// expression (§2002:8.4.1.2.1). Where the clause's item is identified each time a statement references it (FILE STATUS,
/// RELATIVE KEY: <c>SubscriptedClauseOperand.IdentifiedAtReference</c>), a subscript that is not a literal is evaluated then, so
/// the place built from these positions reads its subscript where the statement stores into or reads the item (§2002:14.5.4)
/// and is range-tested there (EC-BOUND-SUBSCRIPT, §2002:8.4.1.2.3 GR2). Empty for an operand written without a subscript.
/// <para>A position that is read at run time is bound twice. The clause's data-phase pass reads it, which screens it (§2002:8.4.1.2.2) and
/// lets the clause's own rules ask its arity; but a position reads its data item through the item's access path, and a later data-phase
/// pass may still move the item's record into a storage cell (a BY REFERENCE argument, an ADDRESS OF target, a BASED record:
/// <c>PtrBindBasedAndAddressablesPass</c>), so the procedure phase reads the subscripts again over the settled storage
/// (<see cref="Rebind"/>, <c>ClauseOccurrenceBinder.BindClauseOccurrences</c>) before any place is built from them; a form the data phase cannot read at all
/// waits for that read (<see cref="Pending"/>).</para>
/// </summary>
public sealed class ClauseOccurrence
{
    private IReadOnlyList<Position>? _positions;

    /// <summary>The occurrence <paramref name="positions"/> name, one per OCCURS level, outermost first.</summary>
    public ClauseOccurrence(IReadOnlyList<Position> positions) => (_positions, Arity) = (positions, positions.Count);

    private ClauseOccurrence(int arity) => Arity = arity;

    /// <summary>An occurrence the data phase cannot read: a subscript the direct walk cannot read (a function, a division, a power:
    /// the §2023:15.4 temporary) or one that reads an item of a record held in a storage cell needs the statement machinery the
    /// procedure phase holds. Its <paramref name="arity"/> (the subscripts written) and <paramref name="writtenSubscripts"/> are known, so the clause's own rules ask it; its
    /// positions are bound when the procedure phase begins (<see cref="Rebind"/>), and reading them before throws.</summary>
    public static ClauseOccurrence Pending(int arity, string writtenSubscripts) => new(arity) { WrittenSubscripts = writtenSubscripts, ReadByProcedurePhase = true };

    /// <summary>The number of subscripts written, one per OCCURS level.</summary>
    public int Arity { get; }

    /// <summary>The subscripts as written, as an identity (<c>SubscriptBinder.WrittenIdentity</c>), for an occurrence read at run time; null
    /// for a fixed one. Two run-time evaluations of one expression are not one position, so a rule that asks whether a reference names
    /// the clause's element compares the words (§2002:14.8.37.2 SR5).</summary>
    public string? WrittenSubscripts { get; init; }

    /// <summary>True while the positions wait for the procedure phase (<see cref="Pending"/>).</summary>
    public bool IsPending => _positions is null;

    /// <summary>True when the data phase could not read the occurrence (<see cref="Pending"/>), whether or not the procedure phase has
    /// read it since: a fact of the operand as written, so a question asked of it answers the same in any binding order.</summary>
    public bool ReadByProcedurePhase { get; private init; }

    /// <summary>True when a position runs steps each time it is read (<see cref="PositionEvaluated"/>): a statement that reads the
    /// occurrence evaluates operands it did not write, and takes the activation site a RESUME needs (§2023:14.9.33.4 GR2 a)).</summary>
    public bool Evaluates => _positions?.Any(p => p is PositionEvaluated) == true;

    /// <summary>The positions, one per OCCURS level, outermost first.</summary>
    public IReadOnlyList<Position> Positions => _positions
        ?? throw new InvalidOperationException("a clause operand's occurrence was read before the procedure phase bound its subscripts");

    /// <summary>The positions read again over the settled storage, or read for the first time by the procedure phase (the type's
    /// remarks): the same subscripts, so the same count.</summary>
    internal void Rebind(IReadOnlyList<Position> positions)
    {
        if (positions.Count != Arity)
            throw new InvalidOperationException($"a clause operand's subscripts read again as {positions.Count} positions, not {Arity}");
        _positions = positions;
    }

    /// <summary>The occurrence of a <see cref="Pending"/> operand whose subscripts the procedure phase read and refused, with its report:
    /// the first of each level, so that every place the rest of the unit builds has positions. The program is refused, and nothing reads
    /// them when it runs.</summary>
    internal void Recover() => _positions ??= [.. Enumerable.Repeat<Position>(new PositionConstant(1), Arity)];

    /// <summary>No subscript: the item's own place.</summary>
    public static readonly ClauseOccurrence None = new([]);

    /// <summary>The occurrence integer-literal <paramref name="subscripts"/> select, fixed when the program is compiled.</summary>
    public static ClauseOccurrence Of(IReadOnlyList<int> subscripts) =>
        subscripts.Count == 0 ? None : new([.. subscripts.Select(n => (Position)new PositionConstant(n))]);

    /// <summary>The occurrence numbers when every subscript is an integer constant (the occurrence is then fixed when the program is
    /// compiled, and two references are one item exactly when these are equal); null when a subscript is read at run time.</summary>
    public IReadOnlyList<int>? Constants =>
        _positions is { } positions && positions.All(p => p.Int32Literal is not null) ? [.. positions.Select(p => p.Int32Literal!.Value)] : null;

    /// <summary>The data items the subscripts read when the occurrence is identified: a contained program's input-output statement on a GLOBAL
    /// file identifies the occurrence too (§2002:12.3.4.7.3 GR1's NOTE), so these join the items its place table holds
    /// (<c>FileModel.ClauseOperandItems</c>). A pending occurrence and an evaluated position name none: a member of the declaring program's class
    /// reads them (<see cref="GlobalClauseOccurrences"/>).</summary>
    public IEnumerable<DataItem> ItemsRead => _positions?.SelectMany(ItemsReadBy) ?? [];

    private static IEnumerable<DataItem> ItemsReadBy(Position position) => position switch
    {
        PositionItemRead read => [read.Item],
        PositionBinary binary => ItemsReadBy(binary.Left).Concat(ItemsReadBy(binary.Right)),
        PositionNegate negate => ItemsReadBy(negate.Operand),
        PositionGroup group => ItemsReadBy(group.Inner),
        PositionLiteralExpression literals => ItemsReadBy(literals.Value),
        _ => [],
    };
}
