// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// WHAT A TREE-PRINTING BACK END TELLS AN OBSERVER ABOUT THE PROGRAM IT LOWERED (kb/Work PB6861; <see cref="TreePrinterBackend.Lowered"/>): the module that will be printed, and the
/// bound program's MOVE classification coverage, the two facts of a compile the architecture oracle's CIL census reads and no output file carries.
/// </summary>
/// <param name="Module">The lowered module, the tree <see cref="Tree.Admission"/> and <see cref="Tree.EmitTreeChecker"/> read.</param>
/// <param name="Moves">How many MOVE stores of the program each (<see cref="MoveKind"/>, sending category, receiving category) cell holds, keyed by <see cref="MoveCell.Key"/>.</param>
public sealed record LoweredProgram(EmitModule Module, ImmutableSortedDictionary<string, int> Moves);

/// <summary>One cell of the MOVE coverage: the dispatch kind <see cref="MoveClassifier"/> chose for a store, the sending operand's data category and the receiving place's.</summary>
public static class MoveCell
{
    /// <summary>The cell's key, <c>Kind|sender|receiver</c>.</summary>
    public static string Key(MoveKind kind, string sender, string receiver) => $"{kind}|{sender}|{receiver}";
}

/// <summary>
/// THE MOVE CLASSIFIER'S COVERAGE OF A BOUND PROGRAM (kb/Work PB6861; the plan's F5 and section 4.5 item 7): every <see cref="MoveStore"/> of every <see cref="BoundMove"/> the
/// bound tree holds (the explicit MOVE and every implicit phrase move alike: they are one node), counted by the <see cref="MoveKind"/> <see cref="MoveClassifier"/> chose and the
/// two data categories, so a family's promotion can list the (kind, category) pairs the replay and generated corpora never reached.
/// </summary>
internal static class MoveCoverage
{
    /// <summary>The coverage of every statement of <paramref name="program"/>: units, class units (object and factory halves), declaratives and methods.</summary>
    public static ImmutableSortedDictionary<string, int> Of(BoundCompilation program)
    {
        var cells = new SortedDictionary<string, int>(StringComparer.Ordinal);
        foreach (BoundUnit unit in program.Units) Walk(unit.Bound, cells);
        foreach (OoClassUnit cls in program.ClassUnits)
        {
            Walk(cls.Bound, cells);
            Walk(cls.FactoryBound, cells);
        }
        return cells.ToImmutableSortedDictionary(StringComparer.Ordinal);
    }

    private static void Walk(BoundProgram bound, SortedDictionary<string, int> cells)
    {
        foreach (BoundParagraph paragraph in bound.Paragraphs)
            foreach (var sentence in paragraph.Sentences)
                foreach (BoundStatement statement in sentence)
                    Visit(statement, cells);
    }

    private static void Visit(BoundStatement statement, SortedDictionary<string, int> cells)
    {
        if (statement is BoundMove move)
        {
            for (int i = 0; i < move.Stores.Count; i++)
            {
                MoveStore store = move.Stores[i];
                string key = MoveCell.Key(store.Kind, CategoryOf(store.Sender), CategoryOfPlace(move.Targets[i]));
                cells[key] = cells.GetValueOrDefault(key) + 1;
            }
        }
        foreach (BoundStatement child in statement.StatementChildren())
            Visit(child, cells);
    }

    /// <summary>The sending operand's data category, or the operand kind where it states none (a figurative constant, a numeric literal, a computed value).</summary>
    private static string CategoryOf(BoundOperand operand) => operand switch
    {
        BoundFieldOperand f => CategoryOfPlace(f.Place),
        BoundStringLiteral s => s.Category.ToString(),
        BoundNumericLiteral => "NumericLiteral",
        BoundFigurative => "Figurative",
        BoundCurrentRecord => "Group",
        BoundComputedOperand => "Computed",
        _ => operand.GetType().Name,
    };

    private static string CategoryOfPlace(Place place) => (place.Pic?.Category ?? PicCategory.Group).ToString();
}
