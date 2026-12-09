// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Tests.Conformance.Census;

/// <summary>
/// THE MOVE CLASSIFIER'S COVERAGE (kb/Work PB6861; the plan's F5 and section 4.5 item 7: "the MoveClassifier kind x category coverage column reaches every pair the binder can
/// produce that the replay and generated corpora reach, and the note lists each pair not reached"). A cell is the dispatch kind <see cref="MoveClassifier"/> chose for a store
/// and the ISO §2023:14.9.25.3 Table 16 positions of its sender (<see cref="MoveTable16.SenderPosition"/>) and receiver (<see cref="Table16Operand.Of(WiseOwl.Cobol.Compiler.Binding.Model.Place)"/>);
/// <see cref="Table16Category.None"/> is a group, a figurative constant or a class SR1 governs. The <see cref="Universe"/> is every cell the classifier can produce, so the
/// census lists the cells no case reached.
/// </summary>
internal static class MoveCoverage
{
    /// <summary>The cell's key, <c>Kind|sender|receiver</c>.</summary>
    public static string Key(MoveKind kind, Table16Category sender, Table16Category receiver) => $"{kind}|{sender}|{receiver}";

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
                        cells.Add(Key(kind, sender, receiver));
        return cells.ToImmutable();
    }

    /// <summary>How many of <paramref name="stores"/> each cell holds.</summary>
    public static ImmutableSortedDictionary<string, int> Of(ImmutableArray<MoveStoreSite> stores)
    {
        var cells = new SortedDictionary<string, int>(StringComparer.Ordinal);
        foreach (MoveStoreSite site in stores)
        {
            string key = Key(site.Store.Kind, MoveTable16.SenderPosition(site.Store.Sender).Heading, Table16Operand.Of(site.Target).Heading);
            cells[key] = cells.GetValueOrDefault(key) + 1;
        }
        return cells.ToImmutableSortedDictionary(StringComparer.Ordinal);
    }
}
