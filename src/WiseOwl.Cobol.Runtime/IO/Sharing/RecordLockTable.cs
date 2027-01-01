// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The record locks on one physical file (ISO §2023:9.1.16), and every rule of who holds one: the owner test
/// (<see cref="HeldBy"/>), the two maxima of §2023:12.4.5.9.4 GR7 (<see cref="Preflight"/>), the grant (<see cref="Acquire"/>), the
/// releases, and what of them other run units see through the host's region locks. When a statement asks which of these is
/// the statement's rule, not the table's.
/// </summary>
/// <param name="files">The run unit's physical files, whose locks together are what the run-unit maximum counts.</param>
internal sealed class RecordLockTable(PhysicalFileTable files)
{
    /// <summary>The per-file-connector record-lock ceiling (§2023:12.4.5.9.4 GR7, implementor max, ≥15) → status 54.</summary>
    private const int ConnectorLockMax = 15;
    /// <summary>The per-run-unit record-lock ceiling (§2023:12.4.5.9.4 GR7, implementor max, ≥255) → status 53.</summary>
    private const int RunUnitLockMax = 255;

    /// <summary>The file connector that holds a lock, and whether the lock is one of those the two maxima count: a lock set
    /// under commit control is not (<see cref="ExemptFromMaxima"/>).</summary>
    private readonly record struct LockOwner(string Connector, bool Counted);

    /// <summary>record-id → the holder of its lock.</summary>
    private readonly Dictionary<string, LockOwner> _owners = new(StringComparer.Ordinal);

    /// <summary>File connector → the records it has locked: <see cref="_owners"/> from the other side, so what one connector asks of its own locks (their count at a
    /// grant, their release at the beginning of a statement) does not walk those of every other.</summary>
    private readonly Dictionary<string, HashSet<string>> _heldBy = new(CobolNames.Comparer);

    /// <summary>The records <see cref="ReleaseAll"/> goes through; empty between its calls.</summary>
    private readonly List<string> _releasing = [];

    /// <summary>A lock that other run units see: the endpoint that holds it, and the record's byte (<see cref="HostRegionLocks.RecordLockByte"/>, a hash that is not worked out again to give
    /// the byte back).</summary>
    private readonly record struct Publication(RegionLocks Endpoint, long Byte);

    /// <summary>record-id → the handle through which that lock is published to other run units, a subset of <see cref="_owners"/>:
    /// a lock taken through a connector with no <c>RecordLocks</c>, or on a host that cannot carry the
    /// region lock, is this run unit's alone. Every release gives the published byte back.</summary>
    private readonly Dictionary<string, Publication> _published = new(StringComparer.Ordinal);

    /// <summary>How many of <see cref="_published"/>'s locks each endpoint holds. An endpoint that is listed holds
    /// <see cref="HostRegionLocks.LockPresenceByte"/>; it is listed with a count of zero only while a statement is executed (<see cref="EndStatement"/>).</summary>
    private readonly Dictionary<RegionLocks, int> _publishedPerEndpoint = [];

    /// <summary>Whether a governed statement is being executed, and the endpoints that gave back their last lock in it.</summary>
    private bool _inStatement;
    private readonly List<RegionLocks> _withoutLocks = [];

    /// <summary>A governed statement begins. Under single record locking each READ gives back the lock of the READ before it and takes its own
    /// (§2023:12.4.5.9.4 GR6), so an endpoint without a lock keeps the presence byte until the statement ends: it says that a record MAY be locked, and
    /// who finds it asks about the record itself.</summary>
    public void BeginStatement() => _inStatement = true;

    /// <summary>The statement ends: an endpoint it left without a lock gives the presence byte back.</summary>
    public void EndStatement()
    {
        _inStatement = false;
        if (_withoutLocks.Count == 0) return;
        foreach (var endpoint in _withoutLocks) GiveBackPresence(endpoint);
        _withoutLocks.Clear();
    }

    private void GiveBackPresence(RegionLocks endpoint)
    {
        if (!_publishedPerEndpoint.TryGetValue(endpoint, out int locks) || locks > 0) return;
        _publishedPerEndpoint.Remove(endpoint);
        endpoint.Release(HostRegionLocks.LockPresenceByte);
    }

    /// <summary>How many records of the file this run unit's connectors have locked.</summary>
    public int Count => _owners.Count;

    /// <summary>How many of them the run-unit maximum counts (<see cref="PhysicalFileTable.RunUnitLocks"/>).</summary>
    public int CountedLocks { get; private set; }

    /// <summary>Whether a file connector of this run unit, whichever it is, holds the lock on <paramref name="recId"/>.</summary>
    public bool IsHeld(string recId) => _owners.ContainsKey(recId);

    /// <summary>The one owner test: does the file connector <paramref name="name"/> hold the lock on <paramref name="recId"/>
    /// (§2023:9.1.16, <i>"While locked by a given file connector"</i>)? A connector is its registry key, compared as COBOL
    /// compares names.</summary>
    public bool HeldBy(string name, string recId) =>
        _owners.TryGetValue(recId, out var owner) && CobolNames.Same(owner.Connector, name);

    /// <summary>How many record locks the file connector <paramref name="name"/> holds on the file: what its maximum counts
    /// (<see cref="Preflight"/>).</summary>
    public int HeldCount(string name) => _heldBy.TryGetValue(name, out var held) ? held.Count : 0;

    /// <summary>Acquire a lock on <paramref name="recId"/> for connector <paramref name="name"/>; re-locking a
    /// record the connector already holds is idempotent (§2023:9.1.16: <i>"A locked record may be re-accessed by the same
    /// file connector that holds the lock"</i>). Enforces the connector ceiling (54) and the run-unit ceiling (53).
    /// Returns 00 on grant.
    /// <para>And publishes it to every other run unit through <paramref name="holder"/>'s
    /// <c>RecordLocks</c>: §2023:9.1.16 makes a locked record inaccessible to a file connector
    /// <i>"in the same or a different run unit"</i>, and this table is one run unit's. A byte another run unit
    /// already holds refuses the grant with '51': the host's answer is the arbiter between run units, exactly as
    /// this table is within one.</para></summary>
    public string Acquire(string name, string recId, FileConnector? holder)
    {
        if (IsHeld(recId))
            return HeldBy(name, recId)
                ? FileStatusCode.Success                     // self re-lock (§2023:9.1.16): idempotent
                : FileStatusCode.RecordLocked;               // 51: another connector holds it
        if (Preflight(name, holder) is var ceiling && ceiling != FileStatusCode.Success) return ceiling;
        if (holder?.RecordLocks is { } regions && !holder.IsOfTheRunUnitAlone(recId))
        {
            long recordByte = HostRegionLocks.RecordLockByte(recId);
            switch (PublishAfterAnyChange(regions, recordByte, holder))
            {
                case RegionLockResult.Held: return FileStatusCode.RecordLocked;   // 51: another run unit holds it
                case RegionLockResult.Ok: Announce(recId, new Publication(regions, recordByte)); break;
            }
        }
        bool counted = !ExemptFromMaxima(holder);
        _owners[recId] = new LockOwner(name, counted);
        if (!_heldBy.TryGetValue(name, out var held)) _heldBy.Add(name, held = new HashSet<string>(StringComparer.Ordinal));
        held.Add(recId);
        if (counted) CountedLocks++;
        return FileStatusCode.Success;
    }

    /// <summary>Take the record's byte for this run unit: exclusively wherever the host allows it, through a
    /// writable handle, and through any handle on Windows; through a read-only handle where an exclusive lock needs a
    /// writable one (an <c>OPEN INPUT</c> connector on Linux, <see cref="RegionLocks.CanHoldExclusive"/>)
    /// as a shared hold that is then tested, and given back if another handle holds the byte too, publish, then test,
    /// the <see cref="RunUnitFileLock"/> pattern, so two run units can never both believe they hold it.</summary>
    private static RegionLockResult Publish(RegionLocks regions, long recordByte)
    {
        bool exclusive = regions.CanHoldExclusive;
        var taken = regions.Hold(recordByte, exclusive, wait: false);
        if (taken != RegionLockResult.Ok || exclusive) return taken;
        if (regions.HeldByAnother(recordByte) != RegionLockResult.Held) return taken;
        regions.Release(recordByte);
        return RegionLockResult.Held;
    }

    /// <summary><see cref="Publish"/>, when the change of another run unit that has the byte for a moment (<see cref="HoldForChange"/>) has ended. Such a change is no record lock, so no statement
    /// answers '51' for it (§2023:14.9.35.4 GR11, §2023:14.9.30.4 GR10 speak of a locked record). While no other run unit has a lock on the file (its presence byte, which a lock's owner takes
    /// just after the record's) the byte can only be a change, and the statement waits for it, as long as for the end of a file (<see cref="LogLocks.LongestWait"/>). While one has, the
    /// byte may be that lock: it is asked for again a few times, a matter of milliseconds. A relative or indexed file changes under its store mutex, so there the byte is always a lock.</summary>
    private static RegionLockResult PublishAfterAnyChange(RegionLocks regions, long recordByte, FileConnector holder)
    {
        long started = 0;
        for (int tries = 1, besideLocks = 0; ; tries++)
        {
            var taken = Publish(regions, recordByte);
            if (taken != RegionLockResult.Held || holder is KeyedConnector) return taken;
            if (tries == 1) started = Environment.TickCount64;
            else if (Environment.TickCount64 - started > LogLocks.LongestWait.TotalMilliseconds) return taken;
            if (regions.HeldByAnother(HostRegionLocks.LockPresenceByte) == RegionLockResult.Held && ++besideLocks > TriesBesideLocks) return taken;
            SidecarLockFiles.PauseBeforeRetry(Math.Min(tries, LongestPauseForAChange));
        }
    }

    /// <summary>How often a record's byte is asked for again while another run unit has locks on the file.</summary>
    private const int TriesBesideLocks = 3;

    /// <summary>The retry whose pause is the longest one while another run unit changes the record.</summary>
    private const int LongestPauseForAChange = 4;

    /// <summary>Hold the record for the length of a change that sets no lock: its byte, through <paramref name="holder"/>'s handle, exactly
    /// as <see cref="Acquire"/> takes it, so another run unit's lock and this hold exclude each other. It is no record lock (§2023:12.4.5.9.4
    /// GR5): no ceiling, no entry in this table, and no presence byte, so a run unit that finds no lock on the file goes on
    /// asking nothing about the record. <see cref="RegionLockResult.Held"/>: another run unit has the record locked
    /// (<see cref="PublishAfterAnyChange"/>);
    /// <see cref="RegionLockResult.Ok"/>: held until <see cref="EndChange"/>.</summary>
    public static RegionLockResult HoldForChange(string recId, FileConnector holder) =>
        holder.RecordLocks is { } regions && !holder.IsOfTheRunUnitAlone(recId) ? PublishAfterAnyChange(regions, HostRegionLocks.RecordLockByte(recId), holder) : RegionLockResult.Unavailable;

    /// <summary>Give back the record <see cref="HoldForChange"/> held.</summary>
    public static void EndChange(string recId, FileConnector holder)
    {
        if (!holder.IsOfTheRunUnitAlone(recId)) holder.RecordLocks?.Release(HostRegionLocks.RecordLockByte(recId));
    }

    /// <summary>Record a lock whose record byte <see cref="Publish"/> took, announcing the first
    /// one of an endpoint on the presence byte.
    /// <para>An endpoint never holds a published record byte without its presence byte. Every other run unit asks
    /// the presence byte first and skips the per-record question when it is not held (<see cref="AnotherRunUnitHoldsLocks"/>), so
    /// a record byte published under an absent presence byte reads as free to them, with no diagnostic: §2023:9.1.16's
    /// <i>"While locked by a given file connector, a record is not accessible to another file connector"</i> broken in silence.
    /// A presence byte the host refuses (a full volume, descriptor exhaustion, a lock directory removed under it or one it cannot
    /// observe: every <see cref="RegionLockResult"/> but <see cref="RegionLockResult.Ok"/> a waiting hold answers) is therefore a failed publication of the record: its byte
    /// is given back and the lock is this run unit's table alone, exactly as a record byte the host cannot take
    /// (<see cref="RegionLockResult.Unavailable"/> from <see cref="Publish"/>) already leaves it. The count is not raised, so the
    /// endpoint's next lock asks for the presence byte again. Its result is never discarded.</para>
    /// <para>the presence hold waits. Every holder takes the byte shared, so the one hold
    /// it can conflict with is another run unit's question: on Windows <see cref="RegionLocks.HeldByAnother"/> takes the byte
    /// exclusively for an instant and gives it back, and a hold that did not wait would read that instant as
    /// <see cref="RegionLockResult.Held"/> and give the record byte back, losing the record's exclusion against every other run
    /// unit for a refusal the host would lift a moment later. Waiting outlasts the question and nothing else: no holder
    /// keeps the byte exclusively, the open-file-description host (Linux) asks without holding, and the lock-file host
    /// (<see cref="SidecarRegionLocks"/>) answers a waiting hold it cannot observe <see cref="RegionLockResult.Unavailable"/>
    /// instead of waiting.</para></summary>
    private void Announce(string recId, Publication lockTaken)
    {
        var regions = lockTaken.Endpoint;
        if (!_publishedPerEndpoint.TryGetValue(regions, out int held) && regions.Hold(HostRegionLocks.LockPresenceByte, exclusive: false, wait: true) != RegionLockResult.Ok)
        {
            regions.Release(lockTaken.Byte);
            return;
        }
        _published[recId] = lockTaken;
        _publishedPerEndpoint[regions] = held + 1;
    }

    /// <summary>Whether a file connector of another run unit holds any record lock on the physical file
    /// <paramref name="asker"/>'s handle is open on: the presence byte, one host question.</summary>
    public static bool AnotherRunUnitHoldsLocks(FileConnector asker) =>
        asker.RecordLocks is { } regions
        && regions.HeldByAnother(HostRegionLocks.LockPresenceByte) == RegionLockResult.Held;

    /// <summary>The one question "is <paramref name="recId"/> locked by a file connector OTHER than
    /// <paramref name="name"/>?": and by whom. This run unit's table answers for this run unit; for a record it
    /// does not list, the host answers for every other run unit, asked through <paramref name="asker"/>'s
    /// <c>RecordLocks</c> (§2023:9.1.16, <i>"in the same or a different run unit"</i>). A connector
    /// with no such endpoint can only learn about its own run unit.</summary>
    public RecordLockHolder HolderOf(string name, string recId, FileConnector? asker)
    {
        if (IsHeld(recId)) return HeldBy(name, recId) ? RecordLockHolder.None : RecordLockHolder.ThisRunUnit;
        return asker?.RecordLocks is { } regions && !asker.IsOfTheRunUnitAlone(recId)
            && regions.HeldByAnother(HostRegionLocks.RecordLockByte(recId)) == RegionLockResult.Held
            ? RecordLockHolder.AnotherRunUnit
            : RecordLockHolder.None;
    }

    /// <summary>Release every record lock <paramref name="name"/> holds (UNLOCK, CLOSE, the GR6 release at the beginning of a
    /// statement), except one on <paramref name="keepId"/> when the caller names it: under the single-lock discipline
    /// (§2023:12.4.5.9.4 GR6) a REWRITE/DELETE releases a self-lock held on a record OTHER than its target at the beginning of
    /// execution (§2023:14.9.35.4 GR12a.2 / §2023:14.9.10.4 GR7a.2), and the target's own lock survives to the completion
    /// rules.</summary>
    public void ReleaseAll(string name, string? keepId = null)
    {
        if (!_heldBy.TryGetValue(name, out var held) || held.Count == 0) return;   // no list for a connector that holds none: every CLOSE of every file asks
        _releasing.AddRange(held);
        foreach (var recId in _releasing)
            if (recId != keepId) Unlock(recId);
        _releasing.Clear();
    }

    /// <summary>The RELEASE of every record lock published through <paramref name="endpoint"/> (out of this run unit's
    /// table and given back to every other run unit) for the one owner of a lock that outlives its connector's CLOSE: the
    /// endpoint a CLOSE under commit control kept (§2023:14.9.6.4 GR9, §2023:9.1.16). It names the endpoint and not the connector, because
    /// the endpoint is what carries the lock to the other run units. It is the release of a re-OPEN that carried the kept state
    /// on (<c>KeyedConnector.CarryKeptOver</c>): a lock that was never published (a host that cannot carry it) is this run
    /// unit's table alone and stays, with the connector that re-opened. The ending of a kept state releases every lock its
    /// connector holds by name, published or not (<see cref="KeptFile.Release"/>, <see cref="ReleaseAll"/>).</summary>
    public void ReleaseThrough(RegionLocks endpoint)
    {
        foreach (var recId in PublishedThrough(endpoint)) Unlock(recId);
    }

    /// <summary>MOVE every record lock published through <paramref name="from"/> to <paramref name="to"/>, the endpoint of the
    /// handle a commit-controlled connector's re-OPEN took after its CLOSE kept the first (§2023:14.9.6.4 GR9: the record locks
    /// of a file in an APPLY COMMIT clause are not released by the CLOSE; §2023:9.1.16: only COMMIT and ROLLBACK release them): the
    /// kept handle is given back when the re-OPEN has succeeded, and every byte it holds goes with it, so the locks must
    /// already be the new handle's. The caller holds the store mutex, which every other run unit's lock-taking statement
    /// takes too (<c>KeyedConnector.BeginStatement</c>), so no other run unit takes a byte in the instant it is free; a byte
    /// it did take beforehand (the share-mode window of a kept handle given back early) leaves the lock recorded in this
    /// table alone, as a lock a host cannot carry is. The table entries stay: only the endpoint they are published through
    /// changes. <paramref name="from"/> may be a disposed endpoint (releasing through it is then a no-op).</summary>
    public void Rehome(RegionLocks from, RegionLocks to)
    {
        if (ReferenceEquals(from, to)) return;
        Republish(Unpublish(from), to);
    }

    /// <summary>Publish again, through <paramref name="to"/>, the record locks <paramref name="ids"/> names that this run
    /// unit's table still holds and no endpoint publishes: the second half of <see cref="Rehome"/>, and what a re-OPEN's
    /// unsuccessful end does with the locks <see cref="Unpublish"/> took off its own handle once the handle a CLOSE under
    /// commit control kept is taken again (<c>KeyedConnector.RetakeKeptHandle</c>; §2023:14.9.27.4 GR25, <i>"If the execution of
    /// the OPEN statement is unsuccessful, the file is not affected"</i>; §2023:14.9.6.4 GR9). A byte another run unit took
    /// meanwhile leaves its lock recorded in this table alone, as a lock a host cannot carry is.</summary>
    public void Republish(IEnumerable<string> ids, RegionLocks to)
    {
        foreach (var recId in ids)
            if (IsHeld(recId) && !_published.ContainsKey(recId) && HostRegionLocks.RecordLockByte(recId) is var recordByte
                && Publish(to, recordByte) == RegionLockResult.Ok)
                Announce(recId, new Publication(to, recordByte));
    }

    /// <summary>Give back to the host every record lock published through <paramref name="endpoint"/> and leave this run
    /// unit's table as it is: the locks stay held by their connectors, unpublished, as a lock a host cannot carry is. It is
    /// the half of <see cref="Rehome"/> that frees the bytes, and what an unsuccessful OPEN does with the locks a CLOSE under
    /// commit control kept, when the handle it took over goes (§2023:14.9.27.4 GR25, <i>"If the execution of the OPEN statement is
    /// unsuccessful, the file is not affected"</i>; §2023:14.9.6.4 GR9): the handle goes, the locks do not - only the COMMIT or the
    /// ROLLBACK ends them - and the kept handle, once taken again, publishes them again (<see cref="Republish"/>). Returns the
    /// record ids that were published.</summary>
    public List<string> Unpublish(RegionLocks endpoint)
    {
        var ids = PublishedThrough(endpoint);
        if (ids.Count == 0) return ids;
        foreach (var recId in ids)
        {
            _published.Remove(recId, out var published);
            endpoint.Release(published.Byte);
        }
        _publishedPerEndpoint.Remove(endpoint);
        endpoint.Release(HostRegionLocks.LockPresenceByte);
        return ids;
    }

    /// <summary>The record ids whose locks are published through <paramref name="endpoint"/>.</summary>
    private List<string> PublishedThrough(RegionLocks endpoint)
    {
        var ids = new List<string>();
        if (!_publishedPerEndpoint.ContainsKey(endpoint)) return ids;   // the common case: it published none
        foreach (var (recId, published) in _published)
            if (ReferenceEquals(published.Endpoint, endpoint)) ids.Add(recId);
        return ids;
    }

    /// <summary>Release a single record lock a connector holds (the LOCK MODE single-lock discipline, §2023:12.4.5.9.4 GR6).</summary>
    public void Release(string name, string recId)
    {
        if (HeldBy(name, recId)) Unlock(recId);
    }

    /// <summary>The one release of a record lock: out of this run unit's table, and its published byte given back to
    /// every other run unit.</summary>
    private void Unlock(string recId)
    {
        if (_owners.Remove(recId, out var owner))
        {
            if (owner.Counted) CountedLocks--;
            _heldBy[owner.Connector].Remove(recId);
        }
        if (!_published.Remove(recId, out var published)) return;
        published.Endpoint.Release(published.Byte);
        int left = _publishedPerEndpoint[published.Endpoint] -= 1;
        if (left > 0) return;
        if (_inStatement) _withoutLocks.Add(published.Endpoint);
        else GiveBackPresence(published.Endpoint);
    }

    /// <summary>Would acquiring one NEW lock (a record <paramref name="name"/> does not already hold) exceed a
    /// §2023:12.4.5.9.4 GR7 ceiling? Returns 54/53/00 without acquiring: the one statement of the two ceilings, asked by
    /// <see cref="Acquire"/> at the grant and, before it, by a verb whose statement must be unsuccessful with the operation not
    /// performed (§2023:14.9.51.4 GR15 / §2023:14.9.35.4 GR14) rather than lock-fail after the record already changed.
    /// <para>READ, WRITE and REWRITE WITH LOCK ask it here, so no verb refuses a lock the grant would give.</para></summary>
    public string Preflight(string name, FileConnector? holder)
    {
        if (ExemptFromMaxima(holder)) return FileStatusCode.Success;
        if (HeldCount(name) >= ConnectorLockMax) return FileStatusCode.ConnectorLockLimit;       // 54 (§2023:12.4.5.9.4 GR7)
        if (files.RunUnitLocks() >= RunUnitLockMax) return FileStatusCode.RunUnitLockLimit;      // 53 (§2023:12.4.5.9.4 GR7)
        return FileStatusCode.Success;
    }

    /// <summary>The locks of a connector under commit control are outside both maxima, whatever the file's organization: they
    /// have no limit but the host's, and the run unit's maximum does not count them, so a long transaction takes no lock from
    /// the run unit's other connectors. Such a connector locks every record it reads and only a COMMIT or ROLLBACK
    /// releases the locks (§2023:9.1.16); §2023:12.4.5.9.4 GR7 lets the implementor set the maxima (DOC-A.1-154, DOC-A.1-155).</summary>
    private static bool ExemptFromMaxima(FileConnector? holder) => holder is { CommitControlled: true };
}
