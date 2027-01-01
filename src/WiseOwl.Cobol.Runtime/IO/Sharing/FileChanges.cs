// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The changes of the run unit's transaction to one physical file (§2023:9.1.18), which the file gets when the COMMIT is decided and not before. Every connector under commit control on
/// the file shares it and sees the file through it (<see cref="FileViewStream"/>); a connector that is not, in this run unit or another, sees the file alone.
/// <para>A ROLLBACK drops it (§2023:14.9.36.4 GR3): the file was never changed, except that a file the transaction created is there, empty, so that its file lock has something to
/// hold.</para>
/// </summary>
/// <param name="medium">The run unit's host medium.</param>
/// <param name="hostPath">The physical file's absolute host path.</param>
/// <param name="order">The place of the file in the order in which the run unit came to its files.</param>
internal sealed class FileChanges(IHostMedium medium, string hostPath, long order) : IDisposable
{
    /// <summary>The physical file's absolute host path.</summary>
    internal string HostPath { get; } = hostPath;

    /// <summary>The place of the file in the order in which the run unit came to its files.</summary>
    internal long Order { get; } = order;

    /// <summary>The absolute paths by which the run unit came to the file in this transaction, <see cref="HostPath"/> first.</summary>
    internal List<string> Names { get; } = [];

    /// <summary>Where the run unit finds the file by another path of its name, and, unless it has the file at <see cref="HostPath"/> made, by another name (<see cref="RunUnitChanges.OfFull"/>).</summary>
    internal (LogLockPlace Place, PhysicalFileIdentity? Identity) FoundAt { get; init; }

    /// <summary>What is to be done to the file.</summary>
    internal LoggedChanges Changes => Log.Changes;

    /// <summary>Takes each change as a statement makes it. Nobody else sees one before the COMMIT.</summary>
    internal ChangeBuffer Log { get; } = new(medium, hostPath);

    /// <summary>Another run unit may have written to the file since this one came to it: what the file held where a record is rewritten was perhaps never on the medium.</summary>
    internal bool AdmitsAnotherWriter { get; set; }

    /// <summary>Where the COMMIT put the first appended record: the file's length then, behind what ended its last line. Told by the COMMIT (<see cref="NoteApplied"/>), for the connectors
    /// that stay open and whose position is in the appended records.</summary>
    internal long? AppendedAt { get; private set; }

    /// <summary>The COMMIT wrote the changes to the file, the first appended record at <paramref name="appendedAt"/>.</summary>
    internal void NoteApplied(long appendedAt) => AppendedAt = appendedAt;

    /// <summary>The view through which the last record was added (<see cref="FileViewStream"/>): of the connectors that write a line sequential or print file, the one whose line may be open.</summary>
    internal object? LastAppender { get; set; }

    // ── What the transaction did beside the file ──────────────────────────────────────────────────────────────────

    private TransactionNote? _note;

    /// <summary>Make the note of transaction <paramref name="id"/>, by which its death is known (<see cref="TransactionNote"/>), unless it is there.</summary>
    internal TransactionNote HoldTheNote(TransactionId id) => _note ??= TransactionNote.Create(medium, HostPath, id);

    /// <summary>The path of the note that <see cref="NoteTheReplacement"/> made.</summary>
    private string? _replacement;

    /// <summary>An OPEN OUTPUT of transaction <paramref name="id"/> gives the plain file new content: make the note by which a connector that opens it before the COMMIT learns of that
    /// (<see cref="ReplacementNote"/>), unless it is there. Nobody else can have the file open yet.</summary>
    internal void NoteTheReplacement(TransactionId id)
    {
        if (_replacement is not null) return;
        HoldTheNote(id);
        string path = ReplacementNote.PathOf(SidecarLockFiles.LockDirectoryOf(HostPath), id);
        ReplacementNote.Create(medium, path);
        _replacement = path;
    }

    /// <summary>What the transaction did beside the file is undone, or in it: nothing is left to tell. A name that the host does not give up says nothing any more, and the entry step removes
    /// it.</summary>
    internal void RemoveTheNote()
    {
        try
        {
            if (_replacement is { } path) medium.RetireName(path);
            _note?.Remove();
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { _note?.Dispose(); }
        (_replacement, _note) = (null, null);
    }

    // ── When another run unit replaces the content ────────────────────────────────────────────────────────────────

    private ReplacementNote? _byAnother;

    /// <summary>A record is about to be rewritten in the content that the file has, which transaction <paramref name="own"/> does not replace but another one will. The caller holds the end of the
    /// file.</summary>
    internal void RewritesContentThatAnotherReplaces(TransactionId own)
    {
        DropTheRewritesOfReplacedContent();
        _byAnother ??= ReplacementNote.Find(medium, SidecarLockFiles.LockDirectoryOf(HostPath), own);
    }

    /// <summary>The records that the transaction rewrote went with the old content when the COMMIT of another run unit replaced that, and so did their changes: it is as if this transaction had been
    /// committed before. The new content is not touched for them.</summary>
    internal void DropTheRewritesOfReplacedContent()
    {
        if (_byAnother is not { IsTold: true }) return;
        Changes.VoidTheRewrites();
        ForgetTheOther();
    }

    private void ForgetTheOther()
    {
        _byAnother?.Dispose();
        _byAnother = null;
    }

    /// <summary>The handle by which the transaction holds the physical file alone (<see cref="HoldAlone"/>); null when it does not.</summary>
    internal FileStream? Alone { get; private set; }

    /// <summary>Whether no file connector outside the transaction may have the file open until the transaction is over: it removes the file.</summary>
    internal bool ExcludesOthers => Changes.Removed is not null;

    /// <summary>Hold the physical file, which the transaction removes, against every other file connector until the transaction is over (§2023:14.9.10.4 GR15's NOTE: <i>"file and record
    /// locking persists"</i>). Throws the host's sharing refusal (<see cref="HostFaultClassifier.IsSharingRefusal"/>) when another handle is on it.</summary>
    internal FileStream HoldAlone(IHostMedium medium, FileMode mode = FileMode.Open, FileAccess access = FileAccess.Read) =>
        Alone ??= medium.OpenConnectorStream(HostPath, mode, access, FileShare.None, FileOptions.None);

    /// <summary>Let go of what <see cref="HoldAlone"/> holds: an OPEN of the transaction takes the file, or the COMMIT removes it, or the transaction is over.</summary>
    internal void LetGo()
    {
        Alone?.Dispose();
        Alone = null;
    }

    /// <summary>Whether a connector under commit control finds the file there, which the host answers with <paramref name="isThere"/>.</summary>
    internal bool FindsTheFile(bool isThere) => NewFilePath is not null || (isThere && Changes.Removed is null);

    /// <summary>Where the file is that the transaction has put in the place of the one it removes; null when there is none. Until the COMMIT it is the run unit's alone.</summary>
    internal string? NewFilePath => Changes.NewFile is { Name: var name } ? Path.Combine(SidecarLockFiles.LockDirectoryOf(HostPath), name) : null;

    /// <summary>Put an empty file in the place of the one that the transaction removes, which <see cref="HoldAlone"/> holds. Throws what the host refuses, and then there is none.</summary>
    internal PhysicalFileIdentity? MakeTheNewFile(TransactionId id)
    {
        string name = TransactionLogFormat.NewFileName(id), path = Path.Combine(SidecarLockFiles.LockDirectoryOf(HostPath), name);
        if (File.Exists(path)) medium.DeleteFile(path);   // of an earlier OPEN of the transaction, which could not remove it
        medium.OpenTransient(path, FileMode.CreateNew, FileAccess.ReadWrite).Dispose();
        var identity = HostFile.IdentityAt(path);
        Log.NewFile(new(name, identity));
        return identity;
    }

    /// <summary>The new file is not wanted any more, and the run unit has no handle on it. One that the host does not give up is the entry step's (<see cref="TransactionNote.EndTheDead"/>).</summary>
    internal void DropTheNewFile()
    {
        if (NewFilePath is not { } path) return;
        Log.NewFile(null);
        try { medium.DeleteFile(path); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }
    }

    /// <summary>The transaction is over, or its run unit is. A note that still says something stays beside the file.</summary>
    public void Dispose()
    {
        LetGo();
        ForgetTheOther();
        _note?.Dispose();
        _note = null;
        try { Log.Dispose(); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }   // the entry step removes it
    }
}
