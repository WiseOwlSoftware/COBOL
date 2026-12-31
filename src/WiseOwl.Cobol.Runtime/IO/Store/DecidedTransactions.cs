// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>
/// The transactions that a relative or indexed file has prepared for COMMITs over several files (<see cref="PreparedCommit"/>), looked at by the log of another file that decided them and is about to
/// forget it. The file gets the answer in its own pages, and whoever opens it next commits (<see cref="KeyedStore.SettleDeadOwner"/>). To commit here would need the collating sequences of the
/// file's keys, which only a program that describes the file has.
/// </summary>
internal static class DecidedTransactions
{
    /// <summary>Note, on the medium, for every prepared transaction in the file at <paramref name="path"/> that <paramref name="isDecided"/> says was decided, that it was. False when it cannot be done
    /// now. Throws <see cref="IOException"/> or <see cref="UnauthorizedAccessException"/> when the host does not give the file.</summary>
    internal static bool Note(string path, Predicate<TransactionId> isDecided)
    {
        StoreHandle handle;
        try { handle = StoreHandle.Take(path, FileMode.Open, FileAccess.ReadWrite, FileLockPosture.ForSettling); }
        catch (FileNotFoundException) { return true; }   // the file was removed, and its transactions with it
        try { return HostRegionLocks.InStoreMutex(handle.Regions, () => Note(handle, isDecided)); }
        finally { handle.Close(); }
    }

    private static bool Note(StoreHandle handle, Predicate<TransactionId> isDecided)
    {
        var file = new RunUnitPageMedium();
        file.Attach(handle.Handle, writable: true);
        var medium = PageMediumObserver.AtPath?.Invoke(handle.Path) ?? file;
        if (medium.Length == 0) return true;
        if (PagedFile.Open(medium, writable: false, coherent: true, NoOrder.Instance, out var store) != StoreStatus.Ok
            || KeyedStore.TransactionIds(store!, out var ids) != StoreStatus.Ok) return false;
        var decided = new List<(ulong Id, PreparedCommit Commit)>();
        foreach (ulong id in ids)
        {
            if (store!.PreparedFor(id, out var commit) != StoreStatus.Ok) return false;
            if (commit is not null && isDecided(commit.Id)) decided.Add((id, commit));
        }
        if (store!.Adoption is { WorkAdopted: false } && store.Meta.Committing is not 0 and var landed)
        {
            // The COMMIT of one of them has landed, and its run unit died before it was cleared away. That needs the order of the keys.
            handle.Stream.Flush(flushToDisk: true);
            decided.RemoveAll(d => d.Id == landed);
            return decided.Count == 0;
        }
        if (decided.Count == 0) return true;
        if (PagedFile.Open(medium, writable: true, coherent: true, NoOrder.Instance, out store) != StoreStatus.Ok) return false;
        return decided.TrueForAll(d => store!.Prepare(d.Id, d.Commit with { IsDecided = true }) == StoreStatus.Ok);
    }

    /// <summary>The order of the keys, which is not known here: nothing that needs it is done.</summary>
    private sealed class NoOrder : IKeyOrder
    {
        internal static readonly NoOrder Instance = new();

        private static InvalidOperationException Unknown => new("the order of the file's keys is not known here");

        public bool PrefixNarrows(int prefixLength) => throw Unknown;
        public int Compare(ReadOnlySpan<byte> left, ReadOnlySpan<byte> right) => throw Unknown;
        public int ComparePrefix(ReadOnlySpan<byte> stored, ReadOnlySpan<byte> prefix) => throw Unknown;
        public PreparedProbe? Prepare(ReadOnlySpan<byte> probe, bool prefix) => throw Unknown;
        public TreeMarks MarksOf(ReadOnlySpan<byte> key) => throw Unknown;
        public int[] BoundOf(ReadOnlySpan<byte> prefix, TreeMarks marks) => throw Unknown;
        public int CompareBound(ReadOnlySpan<byte> stored, int[] bound) => throw Unknown;
    }
}
