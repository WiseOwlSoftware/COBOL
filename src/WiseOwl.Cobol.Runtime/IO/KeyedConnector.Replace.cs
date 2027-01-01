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
/// </summary>
internal abstract partial class KeyedConnector
{
    /// <summary>The OPEN in progress made the file.</summary>
    private bool _madeTheFile;

    /// <summary>The body of such an OPEN. A file that holds something else than a store of this runtime is the file attribute conflict, '39' (§2023:14.9.27.4 GR10: <i>"the attributes of the file connector
    /// … are compared with the fixed file attributes of the file"</i>): its bytes have no place in the transaction, which could not give them back. Returns the failing I-O status, or null.</summary>
    private string? OpenWithNewContent(FilePresence presence)
    {
        if (!FormatHolds()) return FileStatusCode.FixedAttributeConflict;
        var changes = Changes;
        string held = SharingFacilityInEffect ? FileStatusCode.FileSharingConflict : FileStatusCode.PermanentError;
        // The transaction has changed the file through a connector of another organization, whose view of it this OPEN would void.
        if (changes is { Changes: { Removed: null, Form: not null } }) return held;
        if (presence is not FilePresence.Present && changes is not { Changes.Removed: not null })
        {
            RunUnitChanges.Create(HostPath, () =>
            {
                Lock(FileTaking.Creating);
                return _storeHandle!.Stream;
            });
            _madeTheFile = true;
        }
        else if (StoreFormatAt(HostPath, out _) is StoreFormat.Foreign or StoreFormat.Message) return FileStatusCode.FixedAttributeConflict;
        else if (Lock(FileTaking.Existing) is { } refused) return refused;
        if (Attach(create: false) is { } unattached) return unattached;
        var replaced = InStoreMutex(() => AttachedStore.ReplaceContent(DeclaredAttributes, Orders, _storeHandle!.Regions));
        if (replaced == StoreStatus.UnfinishedTransaction) return held;
        if (Failed(replaced) is { } failed) return failed;
        if (changes is { Changes.Removed: not null })
        {
            // The transaction had removed the file. To give it new content is the same, and it stays where it is.
            changes.Log.NotRemoved();
            EndWithoutChanges(changes);
        }
        return null;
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
        if (!_madeTheFile) return;
        _madeTheFile = false;
        if (Modes.IsOpen || Changes is not { Changes.Created: { } created } changes) return;
        try { CreatedFile.Remove(Medium, HostPath, created.Identity); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }   // the OPEN has its status; the note tells the next program
        changes.Log.NotCreated();
        EndWithoutChanges(changes);
    }
}
