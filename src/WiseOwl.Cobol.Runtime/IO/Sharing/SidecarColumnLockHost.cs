// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// ⛔ THE HOST OF <see cref="RunUnitFileLock"/> WHERE THE KERNEL HAS NO OPEN-FILE-DESCRIPTION LOCKS — macOS above all
/// (kb/Work PB2484). ISO §2023:9.1.15 GR2: <i>"The sharing with read only mode restricts concurrent access to a physical
/// file through file connectors other than this one, to input mode"</i> binds other RUN UNITS too, and on such a host
/// the only thing a connector met was .NET's one advisory <c>flock</c> (<c>LOCK_EX</c> for
/// <see cref="FileShare.None"/>, <c>LOCK_SH</c> for everything else), which says rule 1 and nothing of rules 2 and 3.
/// <para><b>The mechanism: one lock FILE per holder</b> (<see cref="SidecarLockFiles"/> — the directory, the atomic
/// publication, the probe, the CLOSE). An OPEN publishes <c>&lt;column&gt;-&lt;guid&gt;</c>
/// (<see cref="RunUnitFileLock.WireNumber"/> is the column) and then looks for a holder of a column its request row
/// refuses, other than itself.</para>
/// <para><b>Why one file per holder and not one per column.</b> The protocol publishes first and then asks "does any
/// OTHER holder have a column my row refuses", and a request row can refuse its own column (SHARING WITH READ ONLY
/// beside a READ ONLY connector that writes; every OUTPUT). A <c>flock</c> cannot answer "anybody but me" about a file
/// the asker itself holds, but it can answer it about a file the asker does NOT hold — so every holder owns a file of
/// its own and a tester skips only its own. That keeps Linux's property, with no mutex: two OPENs at the same instant
/// cannot both pass, because whichever completes its publication second enumerates the directory and finds the first
/// (both may be refused — each saw the other — which is a refused OPEN, not a violated lock).</para>
/// <para><b>A holder this process cannot observe is a holder (kb/Work PB2917).</b> A column file the process may not
/// open — another user's, under a umask that gave this user no read access, or an entry that is not a file — is neither
/// free nor swept: <see cref="HostFile.LockFileState.Unobservable"/> refuses a request row that refuses its column, as a
/// live holder does. The alternative, to read "may not open" as "nobody holds it", sweeps another user's live holder and
/// grants the OPEN §2023:9.1.15 requires refused. The price is a leftover this process can neither read nor remove (a killed
/// run unit's file in a sticky directory, owned by someone else) refusing OPENs until its owner or an administrator
/// deletes the <c>.wolk-*</c> directory; a refusal is loud and a silent grant is not (docs/CONFORMANCE.md DOC-A.1-75).
/// A user who may not WRITE the lock directory cannot publish, but can still look: a live or unobservable conflicting
/// holder refuses, and with none the OPEN has no file lock of its own beyond the share mode (<see cref="RunUnitFileLock.Outcome.Unavailable"/>).
/// <b>A publication every try of which lost its race is the same case</b> (kb/Work PB3632): the OPEN cannot publish, but the holders already
/// there are still seen, so one Table 19 refuses is refused ('61') and with none the OPEN is Unavailable; only a host that
/// takes no lock at all (<see cref="RegionLockResult.Unavailable"/> from <see cref="SidecarLockFiles.Publish"/>) sees no holder, and
/// is Unavailable without a test.
/// A user who may enter the lock directory but not LIST it cannot look either: every holder is unobservable to it, so
/// its request is refused whenever its row refuses a column.</para>
/// </summary>
internal sealed class SidecarColumnLockHost : ColumnLockProtocol
{
    internal static readonly SidecarColumnLockHost Instance = new();

    /// <summary>A request in the physical file's lock directory, beside <paramref name="supersedes"/>'s file when it is one
    /// this host published: a superseded hold's file stays published until the replacement's test has passed (the contract
    /// on <see cref="IColumnLockHost.Establish"/>), and the test skips both files, which are the asker's own.
    /// <c>owesWrites</c> is not published: the share mode of this host is one advisory <c>flock</c> that no writable handle
    /// refuses a reader of (<see cref="HostFile.ShareModesAreMandatory"/>), so no share mode yields.</summary>
    private protected override ColumnRequest? Begin(string hostPath, ExistingSharingColumn own, IDisposable? supersedes,
        out RunUnitFileLock.Outcome failure)
    {
        failure = RunUnitFileLock.Outcome.Unavailable;
        return new Request(SidecarLockFiles.LockDirectoryOf(hostPath), supersedes as SidecarLockFiles.LockFileHolder);
    }

    /// <summary>One request's file in <paramref name="directory"/>, beside <paramref name="previous"/>'s.</summary>
    private sealed class Request(string directory, SidecarLockFiles.LockFileHolder? previous) : ColumnRequest
    {
        private SidecarLockFiles.LockFileHolder? _mine;

        /// <summary>A user who may not write the lock directory (PB2917), and a publication every try of which lost its race
        /// (PB3632), cannot publish but can still refuse: <see cref="ColumnPublication.Exhausted"/>. A host that takes no lock
        /// here (<see cref="RegionLockResult.Unavailable"/>) sees no holder either.</summary>
        public override ColumnPublication Publish(ExistingSharingColumn own, bool owesWrites)
        {
            RegionLockResult publication;
            try { publication = SidecarLockFiles.Publish(directory, id => $"{RunUnitFileLock.WireNumber(own)}-{id:N}", out _mine); }
            catch (UnauthorizedAccessException) { return ColumnPublication.Exhausted; }
            return publication switch
            {
                RegionLockResult.Unavailable => ColumnPublication.Unavailable,
                RegionLockResult.Held => ColumnPublication.Exhausted,
                _ => ColumnPublication.Published,
            };
        }

        public override RegionLockResult OthersHold(IReadOnlyList<ExistingSharingColumn> refused)
        {
            string[] own = (_mine, previous) switch
            {
                ({ } mine, { } old) => [mine.Name, old.Name],
                ({ } mine, null) => [mine.Name],
                (null, { } old) => [old.Name],
                _ => [],
            };
            return TestOthers(directory, own, refused) == RunUnitFileLock.Outcome.Refused ? RegionLockResult.Held : RegionLockResult.Ok;
        }

        /// <summary>The replacement stands; the column it replaced goes. A file the host will not remove is a dead holder's
        /// litter the next tester reaps (its lock dies with the descriptor), never a reason to undo the replacement.</summary>
        public override IDisposable Keep()
        {
            var mine = _mine!;
            try { previous?.Dispose(); }
            catch (IOException) { }
            catch (UnauthorizedAccessException) { }
            return mine;
        }

        public override void Abandon() => _mine?.Dispose();
    }

    /// <summary>Test every column in <paramref name="refused"/> for a holder other than the files in
    /// <paramref name="ownNames"/> (empty: this process published nothing):
    /// <see cref="RunUnitFileLock.Outcome.Held"/> when there is none (the caller keeps its lock),
    /// <see cref="RunUnitFileLock.Outcome.Refused"/> when one lives or cannot be observed. ⛔ A LOCK DIRECTORY THIS USER
    /// MAY ENTER BUT NOT LIST hides every holder in it, so it is unobservable as a whole and refuses a request row that
    /// refuses any column (the train 1056b review: a <c>0711</c> parent, whose mode the lock directory copies, made the
    /// listing throw, which read as a lock this host cannot hold and granted the OPEN §2023:9.1.15 GR2 refuses).</summary>
    private static RunUnitFileLock.Outcome TestOthers(string directory, IReadOnlyList<string> ownNames,
        IReadOnlyList<ExistingSharingColumn> refused)
    {
        List<string> entries;
        try { entries = Directory.EnumerateFileSystemEntries(directory).ToList(); }
        catch (UnauthorizedAccessException) { return refused.Count == 0 ? RunUnitFileLock.Outcome.Held : RunUnitFileLock.Outcome.Refused; }
        foreach (string path in entries)
        {
            string name = Path.GetFileName(path);
            if (ownNames.Contains(name, StringComparer.Ordinal)) continue;
            if (SidecarLockFiles.IsRetired(name)) { SidecarLockFiles.TryDelete(path); continue; }   // a crash's leftover between rename and delete
            bool pending = SidecarLockFiles.IsPending(name);
            if (!pending && !IsRefused(refused, name)) continue;
            switch (SidecarLockFiles.Observe(path))
            {
                case HostFile.LockFileState.Live:
                case HostFile.LockFileState.Unobservable:
                    if (!pending) return RunUnitFileLock.Outcome.Refused;   // a pending file is a publisher still racing us, which tests us after its rename
                    break;
            }
        }
        return RunUnitFileLock.Outcome.Held;
    }

    /// <summary>Does the holder file <paramref name="name"/> (<c>&lt;column&gt;-&lt;guid&gt;</c>) carry a column the
    /// request row refuses?</summary>
    private static bool IsRefused(IReadOnlyList<ExistingSharingColumn> refused, string name)
    {
        int dash = name.IndexOf('-');
        if (dash <= 0 || !int.TryParse(name.AsSpan(0, dash), out int wire)) return false;
        for (int i = 0; i < refused.Count; i++)
            if (RunUnitFileLock.WireNumber(refused[i]) == wire) return true;
        return false;
    }
}
