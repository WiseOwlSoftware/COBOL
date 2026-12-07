// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// WHAT A TREE-PRINTING BACK END TELLS AN OBSERVER ABOUT THE PROGRAM IT LOWERED (kb/Work PB6861; <see cref="TreePrinterBackend.Lowered"/>): the module that will be printed, and the
/// facts of the bound program the architecture oracle's CIL census reads and no output file carries.
/// </summary>
/// <param name="Module">The lowered module, the tree <see cref="Tree.Admission"/> and <see cref="Tree.EmitTreeChecker"/> read.</param>
/// <param name="Moves">How many MOVE stores of the program each (<see cref="MoveKind"/>, sending position, receiving position) cell holds, keyed by <see cref="MoveCell.Key"/>.</param>
/// <param name="AfterUnconditionalEnd">The span of every statement that follows an unconditional STOP RUN or GOBACK in its paragraph (<see cref="StatementReachability"/>): the
/// statements PB6834 decision 11 gives a CIL sequence point the Roslyn image lacks.</param>
/// <param name="EndsBeforeUnreachable">The span of each unconditional STOP RUN or GOBACK that such a statement follows: the statement whose range in the Roslyn image also holds
/// the paragraph's code after the unreachable statements, which a CIL image places in the unreachable statements' own ranges.</param>
public sealed record LoweredProgram(EmitModule Module, ImmutableSortedDictionary<string, int> Moves, ImmutableArray<StatementSpan> AfterUnconditionalEnd,
    ImmutableArray<StatementSpan> EndsBeforeUnreachable);

/// <summary>One cell of the MOVE coverage: the dispatch kind <see cref="MoveClassifier"/> chose for a store, and the ISO §2023:14.9.25.3 Table 16 position of the sending operand
/// and of the receiving place (<see cref="Table16Category"/>; <see cref="Table16Category.None"/> is a group, a figurative constant or a class SR1 governs).</summary>
public static class MoveCell
{
    /// <summary>The cell's key, <c>Kind|sender|receiver</c>.</summary>
    public static string Key(MoveKind kind, Table16Category sender, Table16Category receiver) => $"{kind}|{sender}|{receiver}";
}

/// <summary>
/// THE MOVE CLASSIFIER'S COVERAGE OF A BOUND PROGRAM (kb/Work PB6861; the plan's F5 and section 4.5 item 7): every <see cref="MoveStore"/> of every <see cref="BoundMove"/> the
/// bound tree holds (the explicit MOVE and every implicit phrase move alike: they are one node), counted by the <see cref="MoveKind"/> <see cref="MoveClassifier"/> chose and the
/// two Table 16 positions; and the <see cref="Universe"/> of cells the classifier can produce, so a family's promotion lists the cells the replay and generated corpora never reached.
/// </summary>
public static class MoveCoverage
{
    /// <summary>
    /// Every cell the binder can produce, derived, never listed: each <see cref="MoveKind"/> by each pair of <see cref="Table16Category"/> positions that Table 16 admits
    /// (<see cref="MoveValidity.Table16Refusal"/> answers no refusal) and that the kind's arm of <see cref="MoveClassifier.Kind"/> can answer
    /// (<see cref="MoveClassifier.CanClassify"/>). A new kind, a new heading or a new table cell reaches it with no edit here.
    /// </summary>
    public static ImmutableSortedSet<string> Universe { get; } = BuildUniverse();

    private static ImmutableSortedSet<string> BuildUniverse()
    {
        var cells = ImmutableSortedSet.CreateBuilder<string>(StringComparer.Ordinal);
        foreach (MoveKind kind in Enum.GetValues<MoveKind>())
            foreach (Table16Category sender in Enum.GetValues<Table16Category>())
                foreach (Table16Category receiver in Enum.GetValues<Table16Category>())
                    if (MoveValidity.Table16Refusal(sender, receiver, MoveCitations.Iso2023) is null && MoveClassifier.CanClassify(kind, sender, receiver))
                        cells.Add(MoveCell.Key(kind, sender, receiver));
        return cells.ToImmutable();
    }

    /// <summary>The coverage of every statement of <paramref name="program"/>: units, class units (object and factory halves), declaratives and methods.</summary>
    internal static ImmutableSortedDictionary<string, int> Of(BoundCompilation program)
    {
        var cells = new SortedDictionary<string, int>(StringComparer.Ordinal);
        foreach (BoundProgram bound in StatementReachability.Programs(program))
            foreach (BoundParagraph paragraph in bound.Paragraphs)
                foreach (BoundStatement statement in paragraph.Statements)
                    Visit(statement, cells);
        return cells.ToImmutableSortedDictionary(StringComparer.Ordinal);
    }

    private static void Visit(BoundStatement statement, SortedDictionary<string, int> cells)
    {
        if (statement is BoundMove move)
        {
            for (int i = 0; i < move.Stores.Count; i++)
            {
                MoveStore store = move.Stores[i];
                string key = MoveCell.Key(store.Kind, MoveTable16.SenderPosition(store.Sender).Heading, Table16Operand.Of(move.Targets[i]).Heading);
                cells[key] = cells.GetValueOrDefault(key) + 1;
            }
        }
        foreach (BoundStatement child in statement.StatementChildren())
            Visit(child, cells);
    }
}

/// <summary>
/// ⛔ WHICH STATEMENTS NO CONTROL FLOW REACHES BY FALLING THROUGH: those that follow an unconditional STOP RUN or GOBACK in their paragraph (kb/Work PB6834 decision 11, PB6861).
/// The one reading of it: the CIL family tests (<c>CilPdbTests</c>) and the CIL census both excuse the sequence point such a statement has in a CIL image and lacks in the Roslyn
/// image (Roslyn drops the code after the throw that ends the run unit; that the CIL lowering emits it at all is kb/Work PB6867).
/// </summary>
public static class StatementReachability
{
    /// <summary>Every bound program of <paramref name="program"/> whose paragraphs hold statements: units, and each class unit's object and factory halves.</summary>
    internal static IEnumerable<BoundProgram> Programs(BoundCompilation program)
    {
        foreach (BoundUnit unit in program.Units) yield return unit.Bound;
        foreach (OoClassUnit cls in program.ClassUnits)
        {
            yield return cls.Bound;
            yield return cls.FactoryBound;
        }
    }

    /// <summary>Each top-level statement of <paramref name="bound"/>'s paragraphs, in order, with whether an unconditional STOP RUN or GOBACK precedes it in its paragraph.</summary>
    public static IEnumerable<(BoundStatement Statement, bool AfterUnconditionalEnd)> Of(BoundProgram bound)
    {
        foreach (BoundParagraph paragraph in bound.Paragraphs)
        {
            bool ended = false;
            foreach (BoundStatement statement in paragraph.Statements)
            {
                yield return (statement, ended);
                ended |= statement is BoundStop or BoundGoback;
            }
        }
    }

    /// <summary>The spans of the statements of <paramref name="program"/> that follow an unconditional STOP RUN or GOBACK (a statement with no span has no point to excuse).</summary>
    internal static ImmutableArray<StatementSpan> AfterUnconditionalEnd(BoundCompilation program) =>
        [.. Programs(program).SelectMany(Of).Where(s => s.AfterUnconditionalEnd && s.Statement.Span is not null).Select(s => s.Statement.Span!)];

    /// <summary>The spans of the unconditional STOP RUN or GOBACK statements of <paramref name="program"/> that a statement follows in their paragraph: each is the last reachable
    /// statement before code no fall-through reaches.</summary>
    internal static ImmutableArray<StatementSpan> EndsBeforeUnreachable(BoundCompilation program)
    {
        var ends = ImmutableArray.CreateBuilder<StatementSpan>();
        foreach (BoundProgram bound in Programs(program))
        {
            BoundStatement? previous = null;
            bool previousEnded = false;
            foreach (var (statement, ended) in Of(bound))
            {
                if (ended && !previousEnded && previous?.Span is { } span) ends.Add(span);
                (previous, previousEnded) = (statement, ended);
            }
        }
        return ends.ToImmutable();
    }
}
