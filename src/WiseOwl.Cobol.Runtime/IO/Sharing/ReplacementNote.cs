// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// Beside a plain file: an OPEN OUTPUT of a transaction has given it new content that waits for the COMMIT. An OPEN OUTPUT under SHARING WITH ALL OTHER or READ ONLY admits other connectors before
/// that (§2023:14.9.27.4 GR4, Table 19), and one of them can stand in the old content when it goes. Its file position indicator is a record number (§2023:9.1.11), which a COMMIT does not change, so
/// it has to look for its record in the new content: the byte where it stood means nothing there.
/// <para>The transaction makes the note, empty, while nobody else can have the file open. Its COMMIT, or whoever finishes that, writes one byte into it (<see cref="Tell"/>) once the old content is
/// gone and before the COMMIT counts as applied. A connector whose first look at the file finds the note keeps a handle of it, which answers after the note was removed too. An OPEN OUTPUT needs a
/// file that nobody has open, so an open file meets one replacement at most, and a connector that found no note has nothing to ask.</para>
/// <para>Readers have the note open, so its owner cannot hold it alone: whether the owner lives, its <c>made-</c> note tells.</para>
/// </summary>
internal sealed class ReplacementNote : IDisposable
{
    /// <summary>A WIRE VALUE: what the name begins with; the transaction's identification follows.</summary>
    internal const string Prefix = "out-";

    private readonly FileStream _note;

    private ReplacementNote(FileStream note) => _note = note;

    /// <summary>The note's path for transaction <paramref name="id"/> in the lock directory <paramref name="directory"/>.</summary>
    internal static string PathOf(string directory, TransactionId id) => Path.Combine(directory, Prefix + id);

    /// <summary>Make the note at <paramref name="path"/>. Throws what the host refuses.</summary>
    internal static void Create(IHostMedium medium, string path)
    {
        using var _ = medium.OpenTransient(path, FileMode.CreateNew, FileAccess.Write);
    }

    /// <summary>The old content is gone, if there is a note that waits for it. For the caller who holds <see cref="HostRegionLocks.AppendByte"/> of the file exclusively from before the cut until after this. To be told twice does no
    /// harm.</summary>
    internal static void Tell(IHostMedium medium, string path)
    {
        FileStream note;
        try { note = medium.OpenTransient(path, FileMode.Open, FileAccess.Write); }
        catch (Exception e) when (e is FileNotFoundException or DirectoryNotFoundException) { return; }   // the run unit is dead, and an entry step has removed it when nobody could use it
        using (note)
        {
            note.WriteByte((byte)'R');
            note.Flush();
        }
    }

    /// <summary>The note of another transaction in <paramref name="directory"/> whose COMMIT is still to come; null when there is none. <paramref name="own"/> is the caller's own transaction, whose
    /// new content its view has already. For the caller who holds <see cref="HostRegionLocks.AppendByte"/>.</summary>
    internal static ReplacementNote? Find(IHostMedium medium, string directory, TransactionId? own)
    {
        foreach (string name in medium.ListNames(directory, Prefix))
        {
            if (own is { } id && name == Prefix + id) continue;
            FileStream note;
            try { note = medium.OpenTransient(Path.Combine(directory, name), FileMode.Open, FileAccess.Read); }
            catch (Exception e) when (e is FileNotFoundException or DirectoryNotFoundException) { continue; }   // the transaction has just ended without a COMMIT
            var found = new ReplacementNote(note);
            if (!found.IsTold) return found;
            found.Dispose();
        }
        return null;
    }

    /// <summary>Whether the content that the file had when the note was found is gone.</summary>
    internal bool IsTold => RandomAccess.GetLength(_note.SafeFileHandle) > 0;

    /// <inheritdoc/>
    public void Dispose() => _note.Dispose();
}

/// <summary>The bytes asked for are of content that a COMMIT has replaced (<see cref="FileViewStream.TakeTheContentAsItIs"/>).</summary>
internal sealed class ContentReplacedException(string hostPath) : IOException($"a COMMIT has replaced the content of '{hostPath}'");
