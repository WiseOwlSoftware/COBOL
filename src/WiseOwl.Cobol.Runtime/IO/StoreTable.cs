// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The run unit's open stores, one per physical file (ISO §2023:14.9.10.4 GR5, "the identified record has been logically removed from THE
/// PHYSICAL FILE and can no longer be accessed").
/// Every connector of the run unit over one physical file attaches to the
/// one keyed store engine handle for it (<see cref="KeyedStore"/>: the run unit's page I/O, the page cache, the log and
/// the trees), found by the physical file as the <see cref="PhysicalFileTable"/> finds the one it arbitrates sharing and locks
/// by, so a sibling's change is visible at once: there is one cache and one set of trees. The first opener opens the
/// store through its handle, later openers attach to the live store, and the last detach drops the entry, so a later OPEN
/// opens the file again. Position and key state (the file position indicator, the key of reference, the sequential-WRITE
/// slot, GR38's high key) stays per connector. Two SELECTs to one ASSIGN target need no SHARING clause to reach this, so
/// the table is unconditional for the keyed organizations; sequential connectors keep their streams (the file system is
/// their shared store). Across run units the file is the truth, and each run unit's store follows it through the log.
/// Owned by the <see cref="FileRegistry"/>; cleared at run-unit Reset.
/// <para>A path names a physical file only at the instant it is asked. Each entry remembers the host's
/// identity of the file its store was opened on (<see cref="HostFile.IdentityOf"/>, from the attaching connector's handle) and is
/// found by it, so a connector that comes by another name of the file (a hard link) attaches to the same store. The path finds an
/// entry only while one of the two identities is not known. An attachment through a handle on another file at the same path (the
/// first one removed or renamed away and another made there outside the run unit, which Linux permits under an open handle) gets
/// a store of its own; the displaced store stays its connectors'. Attaching to that one would read the removed file's records
/// through the new file's connector.</para>
/// </summary>
internal sealed class StoreTable
{
    private sealed class Entry
    {
        public required KeyedStore Store;
        public required string Host;
        public int Attached = 1;
        /// <summary>The host's identity of the physical file <see cref="Store"/> was opened on, or null while no attaching handle
        /// has told it (an absent OPTIONAL file's store has no file) or the host cannot.</summary>
        public PhysicalFileIdentity? Identity;
    }

    /// <summary>The store last entered at each path.</summary>
    private readonly Dictionary<string, Entry> _byHost = new(HostFile.PhysicalFileComparer);

    /// <summary>The store of every physical file the host could tell, whatever the file is named.</summary>
    private readonly Dictionary<PhysicalFileIdentity, Entry> _byIdentity = [];

    private readonly Dictionary<KeyedStore, Entry> _byStore = new(ReferenceEqualityComparer.Instance);

    /// <summary>The last <see cref="KeyedStore.OpenOrder"/> stamped: every store that becomes the run unit's for its physical
    /// file takes the next one, so the stamps are the order of the run unit's open stores.</summary>
    private long _opened;

    /// <summary>The next place in the order of the run unit's open files: a store that becomes the run unit's takes one
    /// (<see cref="Enter{T}"/>), and so does a sequential file's transaction when it begins (<see cref="RunUnitChanges"/>),
    /// so a COMMIT and a ROLLBACK reach the keyed and the sequential files in one order.</summary>
    internal long NextOrder() => ++_opened;

    /// <summary>Make <paramref name="store"/> the run unit's for <paramref name="host"/>, the physical file of
    /// <paramref name="identity"/>, stamped with its place in the order of the open stores. An entry it displaces was of a file the
    /// path does not name any more.</summary>
    private T Enter<T>(string host, PhysicalFileIdentity? identity, T store) where T : KeyedStore
    {
        store.OpenOrder = NextOrder();
        var entry = _byHost[host] = _byStore[store] = new Entry { Store = store, Host = host };
        Learn(entry, identity);
        return store;
    }

    private void Learn(Entry entry, PhysicalFileIdentity? identity)
    {
        if (entry.Identity is not null || identity is not { } file) return;
        entry.Identity = file;
        _byIdentity[file] = entry;
    }

    /// <summary>The entry of the physical file that an attaching handle is open on, or null.</summary>
    private Entry? Find(string host, PhysicalFileIdentity? identity)
    {
        if (identity is { } file && _byIdentity.TryGetValue(file, out var known)) return known;
        return _byHost.TryGetValue(host, out var named) && (identity is null || named.Identity is null) ? named : null;
    }

    /// <summary>Attach to the store of organization <typeparamref name="T"/> for <paramref name="host"/>, through a handle on the
    /// physical file of <paramref name="identity"/>: the live store when one exists for that file (its trees are the truth,
    /// nothing is re-read), else a new store with no file, which the attaching connector opens through its own handle
    /// (<see cref="KeyedStore.Open"/>; a failed OPEN detaches again).</summary>
    public T Attach<T>(string host, PhysicalFileIdentity? identity) where T : KeyedStore, new()
    {
        if (Find(host, identity) is { } e)
        {
            if (e.Store is not T live)
                throw new InvalidOperationException(
                    $"physical file '{host}' is open under two different organizations ({e.Store.GetType().Name} vs {typeof(T).Name}) — a compiler/registration defect");
            e.Attached++;
            Learn(e, identity);
            return live;
        }
        return Enter(host, identity, new T());
    }

    /// <summary>Attach to a store that is being created, <c>OPEN OUTPUT</c>, §2023:14.9.27.4 GR18: a new, empty store
    /// for <paramref name="host"/> that no other connector of this run unit holds.
    /// <para>Emptying a store is a change every attached connector would see instantly, so it is
    /// only ever done here, where the precondition that makes it safe is checked rather than remembered: Table 19
    /// refuses every OUTPUT open beside any other open connector (§2023:9.1.13.9 GR1e, <i>"An attempt is made to open a
    /// physical file in the output mode and the physical file is currently open by another file connector"</i>)
    /// and <c>FileRegistry.OpenShared</c> runs that arbitration before the connector's OPEN body. An entry that
    /// still exists here therefore means the arbitration was bypassed, and the answer is a loud defect, never a
    /// silent emptying of records another connector is reading (the analogous impossible state in
    /// <see cref="Attach{T}"/> is answered the same way).</para>
    /// <para>At COBOL-85, where Table 19 is not asked, the precondition holds by 1985's own rule: an OPEN of a physical file
    /// another connector of the run unit holds open answers '41' (§1985:VII.1.3.5) before any body runs.</para></summary>
    public T AttachCreated<T>(string host, PhysicalFileIdentity? identity, T created) where T : KeyedStore
    {
        if (Find(host, identity) is { } e)
            throw new InvalidOperationException(
                $"physical file '{host}' is being created by OPEN OUTPUT while {e.Attached} other connector(s) of this "
                + "run unit hold it open; Table 19 refuses that OPEN (§2023:9.1.13.9 GR1e), so reaching here is an "
                + "arbitration defect");
        return Enter(host, identity, created);
    }

    /// <summary>Detach one connector from <paramref name="store"/>; the last detach drops the entry, so a later OPEN opens the
    /// file again. An unbalanced detach is ignored (a failed OPEN never attached).</summary>
    public void Detach(KeyedStore store)
    {
        if (!_byStore.TryGetValue(store, out var e) || --e.Attached > 0) return;
        _byStore.Remove(store);
        if (_byHost.GetValueOrDefault(e.Host) == e) _byHost.Remove(e.Host);
        if (e.Identity is { } file && _byIdentity.GetValueOrDefault(file) == e) _byIdentity.Remove(file);
    }

    /// <summary>Run-unit start hygiene.</summary>
    public void Clear()
    {
        _byHost.Clear();
        _byIdentity.Clear();
        _byStore.Clear();
    }
}
