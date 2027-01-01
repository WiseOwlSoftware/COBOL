// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The files whose sync the host has refused. An operating system may forget what a refused sync did not write and answer the next one with success, so the next sync of such a file, by whichever part
/// of this process, first writes again what it is to make durable. The one place where that is remembered.
/// </summary>
internal static class DoubtfulSyncs
{
    private static readonly HashSet<string> Refused = [];

    /// <summary>What a file is remembered by.</summary>
    internal static string KeyOf(FileStream file, string path) => KeyOf(HostFile.IdentityOf(file.SafeFileHandle), path);

    /// <summary>What the file with <paramref name="identity"/> at <paramref name="path"/> is remembered by.</summary>
    internal static string KeyOf(PhysicalFileIdentity? identity, string path) => identity?.ToString() ?? path;

    /// <summary>Whether this process has met a refusal for what <paramref name="key"/> stands for, and no sync since.</summary>
    internal static bool Has(string key)
    {
        lock (Refused) return Refused.Contains(key);
    }

    /// <summary>Sync <paramref name="file"/>, after <paramref name="writeAgain"/> when its last sync was refused, here or, as its log says, in another process.</summary>
    internal static void Sync(FileStream file, string key, bool wasRefusedElsewhere, Action writeAgain)
    {
        if (wasRefusedElsewhere || Has(key)) writeAgain();
        try { file.Flush(flushToDisk: true); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException)
        {
            lock (Refused) Refused.Add(key);
            throw;
        }
        Forget(key);
    }

    /// <summary>Nothing rests on what the medium has of the file any more: it is as every file that no COMMIT has changed.</summary>
    internal static void Forget(string key)
    {
        lock (Refused) Refused.Remove(key);
    }
}
