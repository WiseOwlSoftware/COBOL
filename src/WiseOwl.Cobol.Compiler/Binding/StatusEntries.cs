// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>One entry that contains VALIDATE-STATUS clauses: its clauses, <paramref name="Container"/>, the bindings of the containing program that declares it (null for the asking element's own), and the clauses as the
/// declaring element's screen read them.</summary>
internal readonly record struct StatusEntry(ValidationClauses Clauses, ValidationClauseBindings? Container, IReadOnlyList<ValidateStatusFacts> Facts);

/// <summary>The entries that contain VALIDATE-STATUS clauses, by the record each one is in and by the records its FOR phrases name items of (§2023:13.18.62), so that a question about an item reads the entries that
/// concern its record. An entry of a nearer element is before one of an element round it, and those of one element are in data-division order.</summary>
internal sealed class StatusEntries
{
    private static readonly ImmutableDictionary<DataItem, GlobalTier<StatusEntry>> Nothing = ImmutableDictionary.Create<DataItem, GlobalTier<StatusEntry>>(ReferenceEqualityComparer.Instance);

    private readonly ImmutableDictionary<DataItem, GlobalTier<StatusEntry>> _within, _naming;

    private StatusEntries(ImmutableDictionary<DataItem, GlobalTier<StatusEntry>> within, ImmutableDictionary<DataItem, GlobalTier<StatusEntry>> naming) => (_within, _naming) = (within, naming);

    internal static readonly StatusEntries None = new(Nothing, Nothing);

    /// <summary>The entries of one element that contain the clause, as its screen has read them so far.</summary>
    internal static IEnumerable<StatusEntry> Of(ValidationClauseBindings element, bool container) =>
        element.Entries.Where(static c => c.Status.Count > 0).Select(c => new StatusEntry(c, container ? element : null, element.StatusOf(c.Item)));

    /// <summary>These entries, those of the elements round it, with <paramref name="own"/> before them.</summary>
    internal StatusEntries With(IEnumerable<StatusEntry> own)
    {
        List<StatusEntry> entries = [.. own];
        return entries.Count == 0 ? this
            : new(Add(_within, static e => [e.Clauses.Item.Root]), Add(_naming, static e => e.Facts.SelectMany(static f => f.For).Select(static t => t.Item.Root)));

        ImmutableDictionary<DataItem, GlobalTier<StatusEntry>> Add(ImmutableDictionary<DataItem, GlobalTier<StatusEntry>> outer, Func<StatusEntry, IEnumerable<DataItem>> recordsOf)
        {
            var all = outer.ToBuilder();
            foreach (var record in entries.SelectMany(e => recordsOf(e).Distinct().Select(root => (Root: root, Entry: e))).GroupBy(static p => p.Root, static p => p.Entry))
                all[record.Key] = GlobalTier<StatusEntry>.Over(outer.GetValueOrDefault(record.Key), record)!;
            return all.ToImmutable();
        }
    }

    /// <summary>The entries of the record <paramref name="item"/> is in.</summary>
    internal IEnumerable<StatusEntry> WithinRecordOf(DataItem item) => GlobalTier<StatusEntry>.All(_within.GetValueOrDefault(item.Root));

    /// <summary>The entries with a FOR phrase that names an item of the record <paramref name="item"/> is in.</summary>
    internal IEnumerable<StatusEntry> NamingRecordOf(DataItem item) => GlobalTier<StatusEntry>.All(_naming.GetValueOrDefault(item.Root));
}
