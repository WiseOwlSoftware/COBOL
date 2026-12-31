// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>The physical file that an OPEN of a transaction created. It is made at once, empty, because a file lock needs a file, and its records come at the COMMIT; a transaction that is not
/// committed takes it back (§2023:14.9.36.4 GR3).</summary>
internal static class CreatedFile
{
    /// <summary>Remove the file at <paramref name="hostPath"/> if it is still the one with <paramref name="identity"/>, still empty, and nobody has it open. Any other is somebody's: it stays.</summary>
    internal static void Remove(IHostMedium medium, string hostPath, PhysicalFileIdentity? identity)
    {
        if (HostFile.IdentityAt(hostPath) is not { } there || (identity is not null && there != identity)) return;
        // The lock of a DELETE FILE: whoever has the file open refuses this.
        if (RunUnitFileLock.Take(hostPath, FileSharing.NoOther, FileOpenMode.IO, out var held) is RunUnitFileLock.Outcome.Refused) return;
        try
        {
            if (new FileInfo(hostPath).Length > 0 || HostFile.IsWrittenOrExcludedByAnother(hostPath)) return;
            if (!OperatingSystem.IsWindows()) medium.DeleteFile(hostPath);
        }
        catch (FileNotFoundException) { return; }   // another program removed it
        finally { held?.Dispose(); }
        try { if (OperatingSystem.IsWindows()) medium.DeleteFile(hostPath); }   // the lock is a handle there, which refuses the removal
        catch (IOException e) when (HostFaultClassifier.IsSharingRefusal(e)) { return; }   // opened in between
        medium.SyncDirectory(Path.GetDirectoryName(hostPath)!);
    }
}
