// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;
using WiseOwl.Cobol.Runtime.IO.Store;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// A relative or indexed file whose content a transaction makes anew: an OPEN OUTPUT, or an OPEN that creates the file (§2023:14.9.27.4 GR17, GR18). The new content is a paged store of its own
/// beside the log (<see cref="FileChanges.NewContentPath"/>), on which every connector under commit control works, and the COMMIT copies it over the file. Until then the file has the bytes of
/// the last COMMIT, or none when the transaction created it, so a ROLLBACK and the death of the run unit have only the new store to remove.
/// <para>The transaction holds the file alone meanwhile (<see cref="FileChanges.HoldAlone"/>), whatever sharing mode the OPEN has: what another run unit wrote to the old content would be lost
/// with it. Its OPEN is unsuccessful, '61', until the COMMIT or ROLLBACK, for which a RETRY waits.</para>
/// </summary>
internal abstract partial class KeyedConnector
{
    /// <summary>The path of the paged store that a handle of this connector's OPEN is taken on: the physical file's, or that of the new content which the transaction gives it.</summary>
    private string PathToTake => Changes?.NewContentPath ?? HostPath;

    /// <summary>The share mode of that handle. The new content is the run unit's alone, and its connectors are arbitrated before any handle is taken (<see cref="Table19"/>).</summary>
    private FileShare ShareToTake => Changes?.NewContentPath is null ? HostShare : FileShare.ReadWrite;

    /// <summary>The path at which the run unit's table of stores knows the store this connector is attached to.</summary>
    private protected string StorePath => _storeHandle?.Path ?? HostPath;

    /// <inheritdoc/>
    private protected sealed override bool TransactionHoldsTheFile(FileOpenMode mode, FilePresence presence) =>
        CommitControlled && (mode is FileOpenMode.Output || (presence is FilePresence.Absent && mode is not FileOpenMode.Input) || Changes?.NewContentPath is not null);

    /// <summary>What the OPEN in progress began, until it is known whether it is successful (<see cref="OpenEnded"/>).</summary>
    private NewContentBegun? _begun;

    /// <param name="GivenBack">The handle a CLOSE kept on the file as it was.</param>
    /// <param name="Kept">What that CLOSE kept.</param>
    private sealed record NewContentBegun(KeptHandleGiveBack? GivenBack, KeptFile? Kept)
    {
        internal FileChanges? Changes { get; set; }

        /// <summary>The transaction had removed the file before (<see cref="LoggedChanges.Removed"/>).</summary>
        internal LoggedFile? Removed { get; set; }

        /// <summary>The OPEN made the file.</summary>
        internal bool HasMadeTheFile { get; set; }
    }

    /// <summary>The first step of an OPEN under commit control that gives the file new content: hold the file alone, make it when there is none, and tell the transaction where the new content is.
    /// Returns the failing I-O status, or null; what the host refuses is thrown, for the one place that gives each refusal its status (<see cref="FileConnector.Open"/>).</summary>
    private string? BeginNewContent()
    {
        if (!FormatHolds()) return FileStatusCode.FixedAttributeConflict;
        var standing = Changes;
        // The transaction has changed the file through a connector of another organization, whose view of it this OPEN would void.
        if (standing is { Changes.Removed: null }) return SharingFacilityInEffect ? FileStatusCode.FileSharingConflict : FileStatusCode.PermanentError;
        var identity = HostFile.IdentityAt(HostPath);
        bool isThere = identity is not null || HostFile.Probe(HostPath) is FilePresence.Present;
        var givenBack = GiveBackForRemoval();
        var begun = _begun = new NewContentBegun(givenBack, _kept) { Removed = standing?.Changes.Removed };
        (_kept, _attached) = (null, false);
        ForgetStore();
        givenBack?.SuspendFileLock();   // a column published through a handle on the file is another handle on it
        if (!isThere)
        {
            RunUnitChanges.Create(HostPath, LoggedOrganization.Keyed, () => RunUnitChanges.Of(HostPath)!.HoldAlone(Medium, FileMode.CreateNew, FileAccess.ReadWrite));
            begun.HasMadeTheFile = true;
        }
        FileChanges changes;
        try
        {
            begun.Changes = changes = RunUnitChanges.Begin(HostPath, identity);
            changes.HoldTheNote(RunUnitChanges.Id);   // a run unit that is killed leaves the new store, and whoever comes next removes it by this
        }
        catch (UnauthorizedAccessException e) { throw new IOException(e.Message, e); }   // nothing can be made beside the file: '30' (§2023:9.1.13.6 GR1)
        var file = changes.HoldAlone(Medium, FileMode.Open, FileAccess.ReadWrite);
        changes.Log.Replaced(new(LoggedOrganization.Keyed, ContentSignature.Of(file), TransactionLogFormat.NewContentName(RunUnitChanges.Id)));
        if (File.Exists(changes.NewContentPath)) Medium.DeleteFile(changes.NewContentPath!);   // of an earlier OPEN of the transaction, which could not remove it
        return null;
    }

    /// <inheritdoc/>
    /// <remarks>A successful OPEN with new content ends what a CLOSE kept of the old. An unsuccessful one leaves the file, the transaction and what was kept as they were (§2023:14.9.27.4 GR25).</remarks>
    private protected sealed override void OpenEnded()
    {
        if (_begun is not { } begun) return;
        _begun = null;
        if (Modes.IsOpen)
        {
            begun.GivenBack?.Removed();
            begun.Kept?.Release();
            return;
        }
        try { if (begun.Changes is { } changes) TakeBack(changes, begun); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }   // the OPEN has its status; a transaction whose new content is missing cannot be committed
        finally
        {
            if (begun.Kept is { } kept && InheritStore(kept.Store)) (_kept, _attached) = (kept, true);
            begun.GivenBack?.Dispose();
        }
    }

    private void TakeBack(FileChanges changes, NewContentBegun begun)
    {
        string? newContent = changes.NewContentPath;
        var created = changes.Changes.Created;
        if (begun.Removed is { } removed)
        {
            if (newContent is not null) changes.Log.Removed(removed.Identity);
        }
        else
        {
            changes.LetGo();
        }
        if (newContent is not null) FileChanges.RemoveNewContent(Medium, newContent);
        if (begun.HasMadeTheFile) CreatedFile.Remove(Medium, HostPath, created?.Identity);
        if (begun.Removed is not null) return;
        changes.RemoveTheNote();
        RunUnitChanges.End(changes);
    }

    // ── The COMMIT ────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The connector is open, or was closed under commit control, on the new content.</summary>
    internal bool IsOnNewContent => (_storeHandle ?? _kept?.Handle) is { IsNewContent: true };

    /// <summary>Make what the statements wrote to the new content its committed state, as a CLOSE does (<see cref="PagedFile.Close"/>), and give the handle; null, with nothing done, for a
    /// connector whose handle only reads.</summary>
    internal FileStream? PromoteNewContent()
    {
        var handle = _storeHandle is { IsNewContent: true } own ? (own.Stream.CanWrite ? own.Stream : null) : _kept?.NewContentHandle;
        if (handle is null) return null;
        var status = _storeHandle is null ? _kept!.PromoteNewContent() : InStoreMutex(() => AttachedStore.File?.Close() ?? StoreStatus.Ok);
        return status == StoreStatus.Ok ? handle : throw new IOException($"the medium refused the new content of '{HostPath}'");
    }

    /// <summary>The COMMIT has copied the new content over the file, and the transaction holds the file no more: the open connector goes on in the file, which has the same pages, where its position,
    /// a key or a record number, stands as it did; and it takes the file lock of its OPEN (§2023:9.1.15). Where another program was faster, or the medium refuses, the connector has no file to
    /// go on in, and a permanent error is in effect.</summary>
    internal void MoveIntoTheFile()
    {
        if (!Modes.IsOpen || _storeHandle is not { IsNewContent: true } old) return;
        try
        {
            _ = Detach();
            _storeHandle = StoreHandle.Take(HostPath, FileMode.Open, old.Access, HostShare);
            if (Attach(create: false) is null && TakeTheFileLockOfTheOpen())
            {
                if (Physical is { } physical)
                    InStoreMutex(() =>
                    {
                        physical.Locks.Rehome(old.Regions, _storeHandle.Regions);
                        return StoreStatus.Ok;
                    });
                return;
            }
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }
        finally { old.Close(); }
        if (ReferenceEquals(_storeHandle, old)) _storeHandle = null;
        LeaveTheRemovedFile();
        SetStatus(FileStatusCode.PermanentError);
    }
}
