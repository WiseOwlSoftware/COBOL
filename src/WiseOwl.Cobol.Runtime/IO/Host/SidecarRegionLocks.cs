// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Microsoft.Win32.SafeHandles;
using WiseOwl.Cobol.Runtime.IO.Sharing;

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>
/// The region locks of a host with no open-file-description locks: macOS above all. ISO §2023:9.1.16:
/// <i>"While locked by a given file connector, a record is not accessible to another file connector in the same or a
/// different run unit"</i>; §2023:9.1.13.8 GR1: the access answers I-O status 51. Without this class a record lock and the
/// store mutex of a shared RELATIVE or INDEXED file would have no expression off Linux and Windows: two run units sharing
/// such a file under <c>SHARING WITH ALL OTHER</c> would both read '00' for a record one of them held, write over each
/// other's store and lose updates, silently.
/// <para><b>The mechanism is <see cref="SidecarLockFiles"/>'s, with a different NAME.</b> A "byte" is held by publishing a
/// lock file in the physical file's lock directory (the one <see cref="SidecarColumnLockHost"/> publishes its columns
/// in) named <c>r&lt;offset as 16 hex digits&gt;-&lt;S|X&gt;-&lt;guid&gt;</c>: the byte, the mode (<c>S</c> shared,
/// <c>X</c> exclusive) and a name no other holder shares. (A WIRE VALUE: two runtime versions must find each other.)
/// Classic <c>fcntl</c> record locks cannot stand in: they belong to the process and are dropped when any descriptor the
/// process holds on the file closes, so a second connector's CLOSE in the same run unit would release the first's locks;
/// and <c>fcntl</c> is variadic, which Apple's arm64 ABI passes differently from a fixed P/Invoke signature.</para>
/// <para><b>Publish, then test, as <see cref="RunUnitFileLock"/> does.</b> A hold publishes its file and then looks for
/// another live holder of the same byte that conflicts with it (any holder for an exclusive hold, an exclusive holder
/// for a shared one) skipping only its own file. Two exclusive requests at the same instant cannot both pass, because
/// whichever completes its publication second finds the first; both may be refused (each saw the other), which is a
/// refused statement and not a violated lock, and a waiting request retries after a jittered pause, so one of them
/// goes through. A refused or unavailable hold leaves no file behind.
/// <para>A waiting exclusive request that only shared holders stand in the way of leaves its file published while it waits: the next
/// shared request meets it and waits, so the shared holders, each of which holds for a part of one statement, run out. Taken back
/// between two looks, it would wait for an instant at which no reader holds the byte, which readers in number never leave it.</para></para>
/// <para><b>Dead holders refuse nobody, and holders this process cannot observe refuse everybody.</b> A file whose
/// lock nobody holds is a killed run unit's leftover and is swept by whoever finds it; a file the process may not open
/// is <see cref="HostFile.LockFileState.Unobservable"/> and is neither: a non-waiting hold reports it
/// <see cref="RegionLockResult.Held"/>, and a waiting one reports <see cref="RegionLockResult.Unavailable"/> because it
/// cannot wait for a release it cannot see, the run unit then has only its own protection for that statement, the
/// same degradation a directory it may not write has. A lock directory this user may enter but not LIST hides every
/// holder in it and is unobservable as a whole (read as a lock the host cannot hold instead, it would give a
/// READ WITH LOCK the record §2023:9.1.13.8 GR1 refuses with '51').</para>
/// <para><b>Release and close.</b> A released byte's file is deleted before its descriptor closes
/// (<see cref="SidecarLockFiles.LockFileHolder"/>), the endpoint's disposal releases every byte it still holds, and a
/// run unit that is killed holds nothing, the kernel dropped its locks with its descriptors.</para>
/// <para><b>Parking.</b> An endpoint that holds one byte once per statement for its whole life (the store mutex of <see cref="Host"/>'s endpoints, the entry mutex of
/// <see cref="ParkingForPath"/>'s) does not retire that byte when it releases it: the
/// holder's file is renamed to <c>i&lt;offset as 16 hex digits&gt;-&lt;guid&gt;</c> with its lock still held, a name no
/// <see cref="Look"/> reads, so it holds against no one, and the next hold of the byte renames it back and then looks, which is the
/// publish-then-test protocol over a file already published. Every other byte, a record's above all, is retired when it is
/// released: an endpoint holds a new one for each record, and a parked file for each would grow with the file. Where share modes are mandatory (Windows) the holder is not renamed at all: it toggles its hold byte in
/// place (<see cref="ToggleLockFile"/>), and a parked holder keeps its held name, read by a prober as <see cref="HostFile.LockFileState.Idle"/>. Its first publication sweeps the dead idle files of the byte (a killed holder leaves one), and
/// its disposal retires the parked file and, with the last file, the lock directory.</para>
/// </summary>
internal sealed class SidecarRegionLocks : RegionLocks
{
    /// <summary>The host of the lock-file expression.</summary>
    internal static readonly IRegionLockHost Host = new SidecarHost();

    private sealed class SidecarHost : IRegionLockHost
    {
        public RegionLocks Open(SafeFileHandle handle, string hostPath, bool writable) => new SidecarRegionLocks(hostPath, writable, HostRegionLocks.StoreMutexByte);

        public HoldCost HoldCost => HoldCost.PerByte;
    }

    /// <summary>An endpoint on the physical file at <paramref name="hostPath"/> that is held through no handle on it: the
    /// one kind of endpoint that serves a file that may not exist (<see cref="HostRegionLocks.EntryMutexByte"/>).
    /// Writable: a lock file holds an exclusive byte whatever the access to the physical file
    /// (<see cref="ExclusiveNeedsWritableHandle"/>).</summary>
    internal static RegionLocks ForPath(string hostPath) => new SidecarRegionLocks(hostPath, writable: true, parkedByte: null);

    /// <summary>An endpoint that parks the entry mutex: like <see cref="ForPath"/>, but the byte released is not
    /// retired, it is renamed to an idle name no prober reads and kept, its lock still held, until the byte is held again (one
    /// rename back) or the endpoint is disposed. For a holder who takes and gives back the same byte once per statement for the
    /// life of a connector (<see cref="HostRegionLocks.KeptEntryMutex"/>): a publication and a retirement of the file and of the
    /// lock directory per statement is what this avoids.</summary>
    internal static RegionLocks ParkingForPath(string hostPath) => new SidecarRegionLocks(hostPath, writable: true, HostRegionLocks.EntryMutexByte);

    /// <summary>The lock directory, or null for a path no lock directory can be named beside (every operation is then
    /// <see cref="RegionLockResult.Unavailable"/>).</summary>
    private readonly string? _directory;

    private readonly Dictionary<long, Held> _holds = [];

    /// <summary>The byte this endpoint holds once per statement, which is parked when it is released and not retired; null when it has none.</summary>
    private readonly long? _parkedByte;

    /// <summary>The holder of <see cref="_parkedByte"/> while the byte is released: its file carries the idle name (<see cref="IdleName"/>), its
    /// lock still held.</summary>
    private Parked? _parked;

    private bool _disposed;

    /// <summary>Whether the last <see cref="Look"/> listed the file it was asked to exclude (<c>ownName</c>): a toggling holder's
    /// proof that its name is still visible to the other holders.</summary>
    private bool _lastLookSawOwn;

    /// <summary>Whether the last <see cref="Look"/> that met a live holder met an exclusive one.</summary>
    private bool _lastLookSawExclusive;

    private readonly record struct Held(SidecarLockFiles.LockFileHolder Holder, bool Exclusive, Guid Id);

    private readonly record struct Parked(SidecarLockFiles.LockFileHolder Holder, Guid Id);

    private enum Conflict { None, Live, Unobservable }

    private SidecarRegionLocks(string hostPath, bool writable, long? parkedByte) : base(writable)
    {
        _parkedByte = parkedByte;
        try { _directory = SidecarLockFiles.LockDirectoryOf(hostPath); }
        catch (ArgumentException) { }
        catch (NotSupportedException) { }
        catch (PathTooLongException) { }
    }

    /// <summary>A lock file's name carries no mode a lock file could not hold, so a shared hold needs no read-only
    /// handle and an exclusive one no writable handle.</summary>
    internal override bool ExclusiveNeedsWritableHandle => false;

    /// <summary>The prefix of every file holding <paramref name="offset"/>: <c>r</c> and the offset as 16 hex digits.</summary>
    private static string Prefix(long offset) => $"r{offset:x16}-";

    /// <summary>A WIRE VALUE: the name of a holder file that holds <paramref name="offset"/> (<see cref="Prefix"/>, the mode, the id).</summary>
    private static string HeldName(long offset, bool exclusive, Guid id) => $"{Prefix(offset)}{(exclusive ? 'X' : 'S')}-{id:N}";

    /// <summary>The prefix of every parked file of <paramref name="offset"/> : <c>i</c> and the offset
    /// as 16 hex digits. No <see cref="Look"/> reads it, so a parked file holds nothing against anyone, and no older runtime
    /// reads it either.</summary>
    private static string IdlePrefix(long offset) => $"i{offset:x16}-";

    /// <summary>A WIRE VALUE: the name a released byte's file is parked under (<see cref="IdlePrefix"/> and the id).</summary>
    private static string IdleName(long offset, Guid id) => $"{IdlePrefix(offset)}{id:N}";

    /// <summary>Give back the holder of <paramref name="offset"/> that is not a hold (or has ceased to be one): parked under its idle
    /// name when it is this endpoint's byte per statement and the host renames it, else closed and retired.</summary>
    private void GiveBack(long offset, SidecarLockFiles.LockFileHolder holder, Guid id)
    {
        if (offset == _parkedByte && !_disposed && (holder.Toggles ? holder.Idle() : holder.Rename(IdleName(offset, id)))) _parked = new Parked(holder, id);
        else holder.Dispose();
    }

    /// <summary>The parked holder of <paramref name="offset"/> named a hold in this mode again, or null (nothing parked, or the host
    /// refused the rename: the parked holder is then closed, and the caller publishes).</summary>
    private Held? TakeParked(long offset, bool exclusive)
    {
        if (offset != _parkedByte || _parked is not { } parked) return null;
        _parked = null;
        // A toggling holder keeps its published name: it is taken again in place when the mode is the one it was published in.
        bool taken = parked.Holder.Toggles
            ? parked.Holder.Name == HeldName(offset, exclusive, parked.Id) && parked.Holder.Reclaim()
            : parked.Holder.Rename(HeldName(offset, exclusive, parked.Id));
        if (taken) return new Held(parked.Holder, exclusive, parked.Id);
        parked.Holder.Dispose();
        return null;
    }

    /// <summary>Retire the parked files of <paramref name="offset"/> whose holders are dead (a run unit killed while it kept one),
    /// which nothing else reads: a live one is another endpoint's and is left alone. Asked once per publication of the
    /// parked byte, so a killed run unit's litter is swept by the next one to publish and never grows.</summary>
    private void SweepIdle(long offset)
    {
        try
        {
            foreach (string path in Directory.EnumerateFileSystemEntries(_directory!, IdlePrefix(offset) + "*").ToList())
                SidecarLockFiles.Observe(path);
        }
        catch (DirectoryNotFoundException) { }       // no holder has ever published here
        catch (UnauthorizedAccessException) { }      // a directory this user may enter but not list: nothing to sweep
    }

    internal override RegionLockResult Hold(long offset, bool exclusive, bool wait)
    {
        if (_disposed || _directory is null) return RegionLockResult.Unavailable;
        try
        {
            if (_holds.TryGetValue(offset, out var mine))
            {
                if (mine.Exclusive || !exclusive) return RegionLockResult.Ok;   // held at least as strongly already
                Release(offset);                                                 // shared -> exclusive: give back, then take
            }
            bool lastRoundWasTheExtraOne = false;
            for (int pause = 0; ; pause++)
            {
                // The extra round is owed to every lost round, not once per call: only a lost round that
                // follows another lost round with nothing in between is refused it. A round that saw a live holder (and
                // waited for it) is progress, so the next lost round beside a holder that has since left earns its own.
                bool extraRoundSpent = lastRoundWasTheExtraOne;
                lastRoundWasTheExtraOne = false;
                // After a conflict, look before publishing again so a waiting request does not churn lock files.
                if (pause > 0)
                {
                    var plain = Look(offset, exclusive, ownName: null);
                    if (plain == Conflict.Unobservable) return wait ? RegionLockResult.Unavailable : RegionLockResult.Held;
                    if (plain == Conflict.Live) { if (!wait) return RegionLockResult.Held; Backoff(pause); continue; }
                }
                // A parked holder is named a holder again, not published again: one rename, after which the
                // look below is the publish-then-test protocol exactly as for a fresh file.
                SidecarLockFiles.LockFileHolder? holder;
                bool reusedInPlace = false;
                Guid published = default;
                RegionLockResult publication;
                if (TakeParked(offset, exclusive) is { } reused)
                {
                    (holder, published, publication) = (reused.Holder, reused.Id, RegionLockResult.Ok);
                    reusedInPlace = reused.Holder.Toggles;
                }
                else
                {
                    bool parks = offset == _parkedByte;
                    if (parks && pause == 0) SweepIdle(offset);
                    // Where share modes are mandatory a parked holder is held and given back in place (ToggleLockFile): a rename there costs a journaled metadata operation per statement.
                    publication = SidecarLockFiles.Publish(_directory, id => HeldName(offset, exclusive, published = id), out holder, toggling: parks && HostFile.ShareModesAreMandatory);
                }
                if (publication == RegionLockResult.Unavailable) return RegionLockResult.Unavailable;   // a host that takes no lock here sees no holder
                if (publication == RegionLockResult.Held)
                {
                    // Every try lost its race: no hold of ours, but the holders already published are still
                    // seen, so a conflicting one is a conflict ('Held', a wait goes on waiting) and not a lock this host cannot
                    // carry; only with nothing in the way is the hold Unavailable.
                    switch (Look(offset, exclusive, ownName: null))
                    {
                        case Conflict.Live:
                            if (!wait) return RegionLockResult.Held;
                            Backoff(pause);
                            continue;
                        case Conflict.Unobservable:
                            return wait ? RegionLockResult.Unavailable : RegionLockResult.Held;
                        default:
                            // A waiting hold publishes one more round before it gives up: the holder that made its tries lose
                            // (its rmdir of the last file) may have let go during the round, so a lock that was free by the
                            // time we looked is not a lock this host cannot carry. Two lost rounds in a row
                            // with nothing in the way are a host that cannot carry it, so the wait stays bounded.
                            if (wait && !extraRoundSpent) { lastRoundWasTheExtraOne = true; continue; }
                            return RegionLockResult.Unavailable;
                    }
                }
                // A holder published is held or given back on every path: a look that throws (a listing that fails
                // mid-enumeration, a sharing or network error) must not leave the published, locked file in neither _holds nor
                // _parked, where nothing could release it and every other run unit would see a live holder until this process
                // ended; the shape SidecarColumnLockHost.Establish gives its own publication. The failure still reaches the
                // catches below, which answer Unavailable.
                Conflict seen;
                try { seen = Look(offset, exclusive, holder!.Name); }
                catch
                {
                    GiveBack(offset, holder!, published);
                    throw;
                }
                if (reusedInPlace && !_lastLookSawOwn)
                {
                    // A toggling holder was taken again in place, but its file is not listed under its name (an operator moved
                    // or removed it): its hold is invisible to every other holder, so it is no hold. Publish a fresh one.
                    holder!.Dispose();
                    continue;
                }
                for (int drain = 0; wait && exclusive && seen == Conflict.Live && !_lastLookSawExclusive; drain++)
                {
                    Backoff(Math.Min(drain, 2));
                    try { seen = Look(offset, exclusive, holder!.Name); }
                    catch
                    {
                        GiveBack(offset, holder!, published);
                        throw;
                    }
                }
                switch (seen)
                {
                    case Conflict.None:
                        _holds[offset] = new Held(holder, exclusive, published);
                        return RegionLockResult.Ok;
                    case Conflict.Unobservable:
                        GiveBack(offset, holder, published);
                        return wait ? RegionLockResult.Unavailable : RegionLockResult.Held;
                    default:
                        GiveBack(offset, holder, published);
                        if (!wait) return RegionLockResult.Held;
                        Backoff(pause);
                        continue;
                }
            }
        }
        catch (IOException) { return RegionLockResult.Unavailable; }
        catch (UnauthorizedAccessException) { return RegionLockResult.Unavailable; }
        catch (ArgumentException) { return RegionLockResult.Unavailable; }
        catch (NotSupportedException) { return RegionLockResult.Unavailable; }
    }

    internal override RegionLockResult HeldByAnother(long offset)
    {
        if (_disposed || _directory is null) return RegionLockResult.Unavailable;
        try
        {
            string? own = _holds.TryGetValue(offset, out var mine) ? mine.Holder.Name : null;
            return Look(offset, exclusive: true, own) == Conflict.None ? RegionLockResult.Ok : RegionLockResult.Held;
        }
        catch (IOException) { return RegionLockResult.Unavailable; }
        catch (UnauthorizedAccessException) { return RegionLockResult.Unavailable; }
    }

    internal override void Release(long offset)
    {
        if (_holds.Remove(offset, out var held)) GiveBack(offset, held.Holder, held.Id);
    }

    public override void Dispose()
    {
        _disposed = true;
        foreach (var held in _holds.Values) held.Holder.Dispose();
        _holds.Clear();
        _parked?.Holder.Dispose();
        _parked = null;
    }

    /// <summary>Is there a holder of <paramref name="offset"/>, other than the file <paramref name="ownName"/>, that a
    /// request in this mode conflicts with: any holder for an exclusive request, an exclusive holder for a shared one?
    /// A dead holder's file is swept on the way and conflicts with nothing.</summary>
    private Conflict Look(long offset, bool exclusive, string? ownName)
    {
        ListingObserver.Value?.Invoke(ownName);
        string prefix = Prefix(offset);
        (_lastLookSawOwn, _lastLookSawExclusive) = (false, false);
        IEnumerable<string> entries;
        try { entries = Directory.EnumerateFileSystemEntries(_directory!, prefix + "*").ToList(); }
        catch (DirectoryNotFoundException) { return Conflict.None; }   // no holder has ever published here, or the last one closed
        catch (UnauthorizedAccessException) { return Conflict.Unobservable; }   // a directory this user may enter but not list hides every holder
        Conflict found = Conflict.None;
        _lastLookSawOwn = ownName is not null && entries.Any(path => string.Equals(Path.GetFileName(path), ownName, StringComparison.Ordinal));
        foreach (string path in entries)
        {
            string name = Path.GetFileName(path);
            if (string.Equals(name, ownName, StringComparison.Ordinal)) continue;
            bool otherExclusive = name.Length > prefix.Length && name[prefix.Length] == 'X';
            if (!exclusive && !otherExclusive) continue;   // shared beside shared
            switch (SidecarLockFiles.Observe(path))
            {
                case HostFile.LockFileState.Live:
                    found = Conflict.Live;
                    if (!otherExclusive) break;
                    _lastLookSawExclusive = true;
                    return found;
                case HostFile.LockFileState.Unobservable when found != Conflict.Live: found = Conflict.Unobservable; break;
            }
        }
        return found;
    }

    /// <summary>The pause between two attempts of a waiting hold: jittered, so two requests that refused each other
    /// at the same instant do not retry in step.</summary>
    private static void Backoff(int attempt)
    {
        if (BackoffObserver.Value is { } observer) { observer(attempt); return; }
        Thread.Sleep(Random.Shared.Next(1, 3 + Math.Min(attempt, 18)));
    }

    /// <summary>Test seam: when set, the pause of a waiting hold is reported (the attempt number) instead of performed, so a
    /// test lets a holder go between two attempts of one waiting hold without a thread or a timed sleep (the precedent of
    /// <see cref="SidecarLockFiles.PauseObserver"/>). An <see cref="AsyncLocal{T}"/>: only the calling test's
    /// own flow observes.</summary>
    internal static readonly AsyncLocal<Action<int>?> BackoffObserver = new();

    /// <summary>Test seam: when set, every <see cref="Look"/> first REPORTS the name of the holder file it excludes (null for a look
    /// before any file of ours is published) and the action may throw, as a listing that fails mid-enumeration does, so a test
    /// drives the post-publication look failing without a host that fails a directory listing on demand. An
    /// <see cref="AsyncLocal{T}"/>: only the calling test's own flow observes.</summary>
    internal static readonly AsyncLocal<Action<string?>?> ListingObserver = new();
}
