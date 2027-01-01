// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>
/// The transactions that a relative or indexed file has prepared for COMMITs over several files (<see cref="PreparedCommit"/>), looked at by the log of another file that decided them and is about to
/// forget it. The file gets the answer in its own log, and whoever opens it next commits (<see cref="KeyedStore.SettleDeadOwner"/>). To commit here would need the collating sequences of the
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
        try { return HostRegionLocks.InStoreMutex(handle.Regions, () => Note(path, handle, isDecided)); }
        finally { handle.Close(); }
    }

    /// <summary>Whether the store in <paramref name="pages"/> has a transaction that is prepared and was not refused by the log that decides (<see cref="Sharing.CommitAnswers.Ask"/>): what it did is the file's, and whoever
    /// opens the file commits it.</summary>
    internal static bool AreAwaited(IHostMedium medium, IPageMedium pages)
    {
        if (!PagedFile.TryAskWhetherNeverMade(pages, out bool never)) return true;
        if (never) return false;
        if (PagedFile.Open(pages, writable: false, coherent: false, StoreOrders.OfTransactions, out var store) != StoreStatus.Ok || KeyedStore.TransactionIds(store!, out var ids) != StoreStatus.Ok) return true;
        foreach (ulong id in ids)
        {
            if (TransactionEntry.Of(store!, id, out var entry) != StoreStatus.Ok) return true;
            if (entry?.Prepared is { } commit && (commit.IsDecided || CommitAnswers.Ask(medium, commit.First, commit.Id) is not CommitDecision.NotCommitted)) return true;
        }
        return false;
    }

    private static bool Note(string path, StoreHandle handle, Predicate<TransactionId> isDecided)
    {
        var file = new RunUnitPageMedium();
        file.Attach(handle.Handle, writable: true);
        file.LetOthersIn();
        var medium = PageMediumObserver.AtPath?.Invoke(path) ?? file;
        if (!PagedFile.TryAskWhetherNeverMade(medium, out bool never)) return false;
        if (never) return true;
        if (PagedFile.Open(medium, writable: true, coherent: true, StoreOrders.OfTransactions, out var store) != StoreStatus.Ok) return false;
        try
        {
            if (KeyedStore.TransactionIds(store!, out var ids) != StoreStatus.Ok) return false;
            var edits = new StatementEdits();
            foreach (ulong id in ids)
            {
                if (TransactionEntry.Of(store!, id, out var entry) != StoreStatus.Ok) return false;
                if (entry?.Prepared is { IsDecided: false } commit && isDecided(commit.Id)) (entry with { Prepared = commit with { IsDecided = true } }).PutInto(edits, id);
            }
            if (edits.Count > 0 && store!.Execute(edits, out _) != StoreStatus.Ok) return false;
            // A transaction that is not there any more was committed by a record that may be on its way still: the medium has to have that as well.
            return store!.Sync() == StoreStatus.Ok;
        }
        finally
        {
            store!.ReleaseViews();
            store.Pages.CloseCache();
        }
    }
}
