// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Store;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>The physical file that an OPEN of a transaction created. It is made at once, because a file lock needs a file: empty, or with a store that has no
/// record. Its records come at the COMMIT; a transaction that is not
/// committed takes it back (§2023:14.9.36.4 GR3).</summary>
internal static class CreatedFile
{
    /// <summary>Remove the file at <paramref name="hostPath"/> if it is still the one with <paramref name="identity"/>, still has no record, and nobody has it open. Any other is somebody's: it stays.</summary>
    internal static void Remove(IHostMedium medium, string hostPath, PhysicalFileIdentity? identity)
    {
        if (HostFile.IdentityAt(hostPath) is not { } there || (identity is not null && there != identity)) return;
        if (HostFile.ShareModesAreMandatory)
        {
            // A handle that refuses every other one and admits the removal: nobody opens the file between the question and the removal.
            try
            {
                using var alone = HostFile.OpenHeldFile(hostPath, FileAccess.Read);
                if (!HasNoRecord(medium, hostPath, alone)) return;
                medium.DeleteFile(hostPath);
            }
            catch (FileNotFoundException) { return; }   // another program removed it
            catch (IOException e) when (HostFaultClassifier.IsSharingRefusal(e)) { return; }
            medium.SyncDirectory(Path.GetDirectoryName(hostPath)!);
            return;
        }
        // The lock of a DELETE FILE: whoever has the file open refuses this.
        if (RunUnitFileLock.Take(hostPath, FileSharing.NoOther, FileOpenMode.IO, out var held) is RunUnitFileLock.Outcome.Refused) return;
        try
        {
            using (var file = HostFile.OpenAuxiliary(hostPath, FileMode.Open, FileAccess.Read))
                if (!HasNoRecord(medium, hostPath, file)) return;
            if (HostFile.IsWrittenOrExcludedByAnother(hostPath)) return;
            medium.DeleteFile(hostPath);
        }
        catch (FileNotFoundException) { return; }   // another program removed it
        finally { held?.Dispose(); }
        medium.SyncDirectory(Path.GetDirectoryName(hostPath)!);
    }

    /// <summary>A relative or indexed file has pages all the same; whether others have written to it while the transaction had it is asked of its store, and whether the COMMIT of the transaction, over several
    /// files, was decided and has not come to this one.</summary>
    private static bool HasNoRecord(IHostMedium medium, string hostPath, FileStream file)
    {
        var pages = PageMediumObserver.AtPath?.Invoke(hostPath);
        if (pages is null && file.Length == 0) return true;
        pages ??= new HandlePageMedium(file.SafeFileHandle);
        return PagedFile.HasNoRecords(pages) && !DecidedTransactions.AreAwaited(medium, pages);
    }
}
