// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;
using WiseOwl.Cobol.Runtime.IO.Store;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// An OPEN under commit control that gives a relative or indexed file new content: an OPEN OUTPUT, or an OPEN that creates the file (§2023:14.9.27.4 GR17, GR18). The new content is a part of the run unit's
/// transaction in the store itself (<see cref="KeyedStore.ReplaceContent"/>). A file that is not there is made first, with an empty store in it, and the transaction notes that it made it, so that a ROLLBACK
/// or the death of the run unit removes it (<see cref="CreatedFile"/>).
/// <para>A file that holds something else than such a store, the records of a sequential file, what another program wrote or a store that is damaged, has no place for it. The transaction then does what a DELETE FILE and a
/// creation do: it removes the file, which stays where it is until the COMMIT, and makes another one beside it (<see cref="FileChanges.MakeTheNewFile"/>), which takes its path with the COMMIT. An OPEN OUTPUT
/// does not ask what the file held (§2023:14.9.27.4 GR18), with or without commit control.</para>
/// <para>The same is done with an indexed file of other attributes in whose log a run unit that is gone has left changes: only who knows that file's keys can bring them into its trees, and until then
/// the log of the store would grow with everything the transaction writes. Where somebody has the file open it is not done: he makes the checkpoints.</para>
/// </summary>
internal abstract partial class KeyedConnector
{
    /// <summary>The OPEN in progress made the file.</summary>
    private bool _madeTheFile;

    /// <summary>The OPEN in progress put another file in the place of the one at the path; null when it did not. <c>Removed</c>: what the transaction had removed before.</summary>
    private (FileChanges Changes, LoggedFile? Removed, PhysicalFileIdentity? Before)? _putInPlace;

    /// <inheritdoc/>
    private protected sealed override bool PutsAnotherFileInPlace(FileOpenMode mode, FilePresence presence)
    {
        bool creates = mode is FileOpenMode.Output || (mode is not FileOpenMode.Input && IsOptional && presence is FilePresence.Absent);
        var standing = Changes;
        // Where the transaction has changed the file through a connector of another organization the body refuses the OPEN.
        if (!CommitControlled || !creates || !FormatHolds() || standing is { Changes: { NewFile: not null } or { Removed: null, Form: not null } }
            || StoreFormatAt(HostPath, out var recorded) is var format && format is StoreFormat.Empty) return false;
        bool isStore = format is StoreFormat.Described;
        if (isStore && !(recorded!.Conflicts(DeclaredAttributes, KeyCheck) && Asks(HostPath, PagedFile.IsLeftBehindFor))) return false;
        if (!HostFile.PermitsRemoval(HostPath) || (presence is FilePresence.Present && !HostFile.PermitsWrite(HostPath)))
            throw new UnauthorizedAccessException($"'{HostPath}' is not to be replaced");   // '37' (§2023:14.9.27.4 GR3)
        var identity = HostFile.IdentityAt(HostPath);
        var changes = RunUnitChanges.Begin(HostPath, identity);
        _putInPlace = (changes, standing?.Changes.Removed, Physical?.Identity);
        try { changes.HoldAlone(Medium); }
        catch (IOException refusal) when (isStore && HostFaultClassifier.IsSharingRefusal(refusal))
        {
            TakeBackWhatWasPutInPlace();
            return false;
        }
        try { changes.HoldTheNote(RunUnitChanges.Id); }   // by it the next program removes the new file when this run unit dies
        catch (UnauthorizedAccessException e) { throw new IOException(e.Message, e); }   // nothing can be made beside the file: '30' (§2023:9.1.13.6 GR1)
        changes.Log.Removed(new(identity));   // a link that the transaction had removed stays: it leads to the new file
        Physical?.StandFor(changes.MakeTheNewFile(RunUnitChanges.Id));
        return true;
    }

    /// <summary>The body of such an OPEN. Returns the failing I-O status, or null.</summary>
    private string? OpenWithNewContent(FilePresence presence)
    {
        if (!FormatHolds()) return FileStatusCode.FixedAttributeConflict;
        var changes = Changes;
        string held = SharingFacilityInEffect ? FileStatusCode.FileSharingConflict : FileStatusCode.PermanentError;
        // The transaction has changed the file through a connector of another organization, whose view of it this OPEN would void.
        if (changes is { Changes: { Removed: null, Form: not null } }) return held;
        if (_putInPlace is null && presence is not FilePresence.Present && changes is not { Changes.Removed: not null })
        {
            RunUnitChanges.Create(HostPath, () =>
            {
                Lock(FileTaking.Creating);
                return _storeHandle!.Stream;
            });
            _madeTheFile = true;
        }
        else if (Lock(FileTaking.Existing) is { } refused) return refused;
        if (Attach(create: false) is { } unattached) return unattached;
        var replaced = InStoreMutex(() => AttachedStore.ReplaceContent(DeclaredAttributes, Orders, _storeHandle!.Regions, isCreated: Changes is { Changes.Created: not null }));
        if (replaced == StoreStatus.UnfinishedTransaction) return held;
        if (Failed(replaced) is { } failed) return failed;
        if (changes is { Changes: { Removed: not null, NewFile: null } })
        {
            // The transaction had removed the file. To give it new content is the same, and it stays where it is.
            changes.Log.NotRemoved();
            EndWithoutChanges(changes);
        }
        return null;
    }

    private void TakeBackWhatWasPutInPlace()
    {
        if (_putInPlace is not { } put) return;
        _putInPlace = null;
        if (Modes.IsOpen) return;
        put.Changes.DropTheNewFile();
        Physical?.StandFor(put.Before);
        if (put.Removed is { } before)
        {
            put.Changes.Log.Removed(before);
            return;
        }
        put.Changes.Log.NotRemoved();
        put.Changes.LetGo();
        EndWithoutChanges(put.Changes);
    }

    /// <summary>The transaction has nothing to do to the file beside what its store does.</summary>
    private void EndWithoutChanges(FileChanges changes)
    {
        if (!changes.Changes.IsEmpty) return;
        changes.RemoveTheNote();
        RunUnitChanges.End(changes);
    }

    /// <inheritdoc/>
    /// <remarks>An unsuccessful OPEN leaves no file that it made (§2023:14.9.27.4 GR25).</remarks>
    private protected sealed override void OpenEnded()
    {
        TakeBackWhatWasPutInPlace();
        if (!_madeTheFile) return;
        _madeTheFile = false;
        if (Modes.IsOpen || Changes is not { Changes.Created: { } created } changes) return;
        try { CreatedFile.Remove(Medium, changes.HostPath, created.Identity); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }   // the OPEN has its status; the note tells the next program
        changes.Log.NotCreated();
        EndWithoutChanges(changes);
    }
}
