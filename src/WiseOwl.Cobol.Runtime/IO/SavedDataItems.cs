// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The saved state of the run unit's data items under COMMIT control: what COMMIT saves (ISO §2023:14.9.7.4 GR5) and ROLLBACK restores
/// (§2023:14.9.36.4 GR3).
/// <para><b>One state per storage, not one per clause.</b> GR3 restores an item to "the state they were in at the execution of the last COMMIT
/// statement or the start of the run unit". That is a fact of the item's storage, and several clauses can name one storage: an external item, a
/// container's global item, an argument and the formal that stands for it. So the state is kept by cell, taken whole the first time any clause names a
/// position of it after a COMMIT or ROLLBACK, and a clause activated later adds the positions it names and never a second, later state.</para>
/// <para><b>A linkage item is each argument it has stood for.</b> An activation binds a linkage item to its argument's storage (§2023:14.2.3 GR8), so
/// the argument becomes subject at that activation, saved as it is then unless a clause has named it since the last COMMIT, and it stays subject after a
/// later activation binds the item to another argument. A ROLLBACK restores each of them. After a COMMIT or a ROLLBACK the item stands for the last one
/// alone.</para>
/// <para><b>Storage that has ended is not restored</b> (§2023:14.9.36.4 GR4, GR5): the cell's generation tells (<see cref="StorageCell.Generation"/>),
/// so a canceled element's items, an exited initial program's and an exited activation's local-storage are left alone.</para>
/// </summary>
/// <typeparam name="TClause">The clause that names an item.</typeparam>
/// <param name="isRetired">Whether the clause's element has been canceled or, an initial program, has exited.</param>
internal sealed class SavedDataItems<TClause>(Func<TClause, bool> isRetired) where TClause : class
{
    /// <summary>One item as one clause names it.</summary>
    private readonly record struct Subject(TClause Clause, bool OfContainer, bool OfArgument);

    /// <summary>A cell as it was, and the positions of it that are subject, each with the clauses that name it.</summary>
    private sealed class SavedCell(StorageCell cell)
    {
        public int Generation { get; } = cell.Generation;
        public StorageCell State { get; } = cell.CopyWhole();
        public Dictionary<CommitExtent, HashSet<Subject>> Subjects { get; } = [];
    }

    /// <summary>A formal known by its carrier alone, and the value it had.</summary>
    private sealed record SavedValue(ManagedPointer Carrier, object? Value, Subject Subject);

    /// <summary>A formal's identity when its carrier is all there is: the area its argument begins at, or the carrier itself.</summary>
    private readonly record struct ValueKey(object Storage, int Offset);

    /// <summary>What a clause's items were bound to when they were last asked for, to forget the storage that has ended since.</summary>
    private sealed class Bindings(int items)
    {
        public StorageCell?[] Cells { get; } = new StorageCell?[items];
        public ValueKey?[] Carriers { get; } = new ValueKey?[items];
    }

    private readonly Dictionary<StorageCell, SavedCell> _cells = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<ValueKey, SavedValue> _values = [];
    private readonly Dictionary<TClause, Bindings> _bound = new(ReferenceEqualityComparer.Instance);

    /// <summary>Make <paramref name="items"/> subject as <paramref name="clause"/> names them now.</summary>
    public void Save(TClause clause, CommitItem[] items)
    {
        if (!_bound.TryGetValue(clause, out var bound)) _bound[clause] = bound = new Bindings(items.Length);
        for (int i = 0; i < items.Length; i++)
        {
            var item = items[i];
            var subject = new Subject(clause, item.OfContainer, item.OfArgument);
            if (item.Carrier is { } carrier)
            {
                var key = new ValueKey(item.Cell ?? (object)carrier, item.Extent.Offset);
                // the record of an ended activation (§2023:14.2.3 GR9, GR10) can be referenced by nothing now
                if (bound.Carriers[i] is { Storage: ManagedPointer } gone && gone != key) _values.Remove(gone);
                bound.Carriers[i] = key;
                _values.TryAdd(key, new SavedValue(carrier, carrier.Content, subject));
            }
            else if (item.Cell is { } cell)
            {
                if (bound.Cells[i] is { } before && !ReferenceEquals(before, cell)) ForgetEnded(before);
                bound.Cells[i] = cell;
                if (!_cells.TryGetValue(cell, out var saved) || saved.Generation != cell.Generation) _cells[cell] = saved = new SavedCell(cell);
                if (!saved.Subjects.TryGetValue(item.Extent, out var subjects)) saved.Subjects[item.Extent] = subjects = [];
                subjects.Add(subject);
            }
        }
    }

    /// <summary>Forget every state: a COMMIT or a ROLLBACK is about to save anew.</summary>
    public void Clear()
    {
        _cells.Clear();
        _values.Clear();
        _bound.Clear();
    }

    /// <summary>The element of <paramref name="clause"/> has ended: the states of the storage that ended with it are of no more use.</summary>
    public void Ended(TClause clause)
    {
        if (!_bound.Remove(clause, out var bound)) return;
        foreach (var cell in bound.Cells)
            if (cell is not null) ForgetEnded(cell);
    }

    /// <summary>Restore every subject item whose storage still exists (§2023:14.9.36.4 GR3) and whose clause's element has not been canceled or, an
    /// initial program, exited (GR4, GR5). An item several clauses name is restored while one of them is left, which is those rules' "unless they are
    /// external items for which another defining entry … still exists". A containing program's item always is: the canceled element does not contain it.</summary>
    public void Restore()
    {
        foreach (var (cell, saved) in _cells)
        {
            if (cell.Generation != saved.Generation) continue;
            foreach (var (extent, subjects) in saved.Subjects)
                if (subjects.Any(IsRestored))
                    cell.StoreArea(extent.Offset, saved.State.CopyArea(extent.Offset, extent.Width, extent.FirstComponent, extent.Components),
                        extent.FirstComponent, extent.Components);
        }
        foreach (var saved in _values.Values)
            if (IsRestored(saved.Subject)) saved.Carrier.TryAssign(saved.Value);
    }

    /// <summary>Whether a linkage item of an active clause stands for storage within the <paramref name="width"/> positions at <paramref name="at"/>, which
    /// are the positions of one data item: the argument, or an item that contains it (§2023:12.4.6.3.4 GR6).</summary>
    public bool HoldsArgument(CellPointer at, int width)
    {
        bool Within(int start, int length) => start >= at.Offset && start + (long)length <= at.Offset + width;
        return _cells.TryGetValue(at.Cell, out var saved) && saved.Generation == at.Generation
                && saved.Subjects.Any(s => Within(s.Key.Offset, s.Key.Width) && s.Value.Any(static subject => subject.OfArgument))
            || _values.Keys.Any(k => ReferenceEquals(k.Storage, at.Cell) && Within(k.Offset, 0));
    }

    private bool IsRestored(Subject subject) => subject.OfContainer || !isRetired(subject.Clause);

    private void ForgetEnded(StorageCell cell)
    {
        if (_cells.TryGetValue(cell, out var saved) && saved.Generation != cell.Generation) _cells.Remove(cell);
    }
}
