// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The physical-file sharing/record-lock registry (ISO §2023:9.1.15 sharing / §2023:9.1.16 record locking; the sharing/locking statuses 51/52/61 are defined over <em>"another file connector"</em> (§2023:9.1.13.9), and two
/// SELECTs bound to one resolved host path are two connectors over one physical file within one run unit).
/// One
/// instance owned by the <see cref="FileRegistry"/>: the per-host open-connector table (sharing mode + open mode,
/// the Table-19 conflict inputs) and the record locks (owner connector per record id).
/// <para>The table is keyed by the physical file, not by its path (the twin of <see cref="StoreTable"/>'s rule):
/// a path names a physical file only at the instant it is asked. A state remembers the host's identity of the
/// file it stands for (<see cref="State.Identity"/>) and is found by it (<see cref="For"/>): a file removed or renamed away and
/// another made at its path outside the run unit, which a host that lets a file be unlinked under an open handle (Linux)
/// permits, gets a state of its own, so the new file meets none of the old file's Table 19 entries, file locks or record locks;
/// and the old file, reached under its new name, meets them all. The path finds a state only for a file that is absent or whose
/// identity the host cannot tell. A state stays what its connectors reach through their association
/// (<see cref="FileConnector.Physical"/>) and what a CLOSE under commit control kept (<see cref="KeptFile.Physical"/>).</para>
/// </summary>
internal sealed class PhysicalFileTable
{
    /// <summary>The live state of one physical file (<see cref="For"/>).</summary>
    internal sealed class State(PhysicalFileTable table)
    {
        /// <summary>The host's identity of the physical file this state stands for (<see cref="HostFile.IdentityOf"/>), or null
        /// while no connector's handle or the path has told it (an absent file, or a host that cannot tell). Set once, by
        /// <see cref="PhysicalFileTable.Learn"/>, which also makes the state findable by it.</summary>
        public PhysicalFileIdentity? Identity { get; internal set; }

        /// <summary>The run unit's transaction puts the file of <paramref name="identity"/> in the place of the one this state stood for, which no connector has open.</summary>
        internal void StandFor(PhysicalFileIdentity? identity)
        {
            if (Identity is { } before && table._byIdentity.GetValueOrDefault(before) == this) table._byIdentity.Remove(before);
            Identity = null;
            table.Learn(this, identity);
        }

        /// <summary>connector name → the (sharing mode, open mode) it is currently open under: Table 19's two
        /// conflict inputs. Every successful OPEN is here, not only the connectors that wrote a SHARING or LOCK
        /// MODE clause (§2023:9.1.15's gate is written over the physical file); a connector with
        /// neither clause nor phrase is recorded under the implementor default of its open mode
        /// (<see cref="SharingPolicy.ImplementorDefaultSharing"/>).
        /// <para><c>WithoutFile</c>: the OPEN found the optional file absent, so it associated the connector with no file: §2023:14.9.27.4
        /// GR4 associates it <i>"with a file if the file is available"</i>. The entry stays as it is when another connector makes the file.</para></summary>
        public readonly Dictionary<string, (FileSharing Sharing, FileOpenMode Mode, bool WithoutFile)> Open =
            new(CobolNames.Comparer);

        /// <summary>Whether a connector other than <paramref name="name"/> has this physical file open.</summary>
        public bool IsOpenByAnother(string name)
        {
            foreach (var (other, existing) in Open)
                if (!existing.WithoutFile && !CobolNames.Same(other, name)) return true;
            return false;
        }

        /// <summary>The record locks on this physical file (§2023:9.1.16): who holds each, and what of them other run units see.</summary>
        public RecordLockTable Locks { get; } = new(table);

        /// <summary>The sequential release-ordinal mint for this physical file: the ordinal
        /// of the record most recently released to the operating environment through any sharing-active
        /// connector over this path, so the next release takes <c>++ReleasedOrdinal</c>.
        /// <para>It is here, on the one object that stands for the physical file, for the reason §2023:14.9.51.4
        /// GR19 gives, <i>"If two or more file connectors for a sequential file add records by sharing the
        /// physical file after opening it in extend mode, the added records follow the records present in the
        /// physical file when it was opened"</i>: the records present are the records every connector has
        /// released, so a per-connector counter cannot name them. If two shared <c>OPEN EXTEND</c> connectors each
        /// kept their own base plus their own count, both would give their first appended record the same ordinal,
        /// and §2023:9.1.16's <i>"While locked by a given file connector, a record is not accessible to another file
        /// connector"</i> is written over exactly that identity, so the locks would land on the wrong records.</para>
        /// <para>Seeded by a sharing-active <c>OPEN EXTEND</c> from the records already in the physical file
        /// (§2023:14.9.51.4 GR18) and reset to 0 by a sharing-active <c>OPEN OUTPUT</c>, which truncates. The keyed
        /// organizations do not use it: their release identity is a key or an RRN minted from the shared record
        /// store, which is their physical file.</para>
        /// <para>only the file's only writer reads it. The mint is one run unit's, and a writer
        /// whose file lock admits another writer may meet one in another run unit, whose appends this mint never
        /// counts; such a writer numbers its release off the medium (<c>SequentialConnector.ReleaseRecord</c>), and
        /// so does every writer Table 19 admits beside it, so this field is neither seeded nor read for them.</para></summary>
        public long ReleasedOrdinal;

        /// <summary>The release generation of this physical file: a count of the logical
        /// records that have been released to the operating environment through this path and have reached the
        /// physical file. A reader records the value its read-ahead was filled at and re-anchors when they
        /// differ, so it can never serve an image a sibling connector has since replaced.
        /// <para>It is the READ-SIDE twin of <see cref="ReleasedOrdinal"/>, and it counts both verbs that
        /// release, because the standard gives them the same sentence: §2023:14.9.51.4 GR12, <i>"The successful
        /// execution of a WRITE statement releases a logical record to the operating environment"</i>, and
        /// §2023:14.9.35.4 GR4, <i>"The successful execution of the REWRITE statement releases a logical record to
        /// the operating environment"</i>. What a READ owes against that is §2023:14.9.30.4 GR21 c) and d): the
        /// record selected is <i>"the first existing record IN THE PHYSICAL FILE whose relative key number is
        /// greater than the file position indicator"</i> and it is that record that <i>"is made available in
        /// the record area"</i>, the physical file as it stands at the READ, never a snapshot of what it said
        /// when a buffer was filled.</para>
        /// <para>it counts releases that have reached the file, not WRITE statements. A connector whose
        /// §2023:9.1.15 file lock admits no other writer keeps its buffered writer and flushes at CLOSE (see
        /// <c>SequentialConnector.ReleaseRecord</c>), so its records are not in the physical file yet and a
        /// reader told to re-anchor for them would read a half-written frame instead of a stale whole one.
        /// The generation moves exactly where the bytes do.</para>
        /// <para>The keyed organizations do not use it, because their record images
        /// live in the one <see cref="StoreTable"/> store for the path, so a sibling's
        /// REWRITE is visible to every attached connector the instant it happens.
        /// This is the same rule for the organization whose medium is the host file itself.</para></summary>
        public long ReleaseGeneration;

        /// <summary>A COBOL-85 CLOSE with lock has locked this physical file: §1985:IX.4.2.4 GR2 <i>"The file is
        /// locked and cannot be opened again during this execution of this run unit."</i>, and §1985:II.2 makes "file" the physical
        /// file whatever file-name the program uses, so every OPEN of it through any connector answers 38 (§1985:IX.1.3.4). Set by
        /// <c>CloseStatement.ExecuteWithLock</c> and read by <c>CloseStatement.LockPreventsOpen</c>; the run unit's <see cref="Clear"/>
        /// ends it. From COBOL-2002 the file connector is locked instead (§2014:14.9.26.3 GR24), and this stays false.</summary>
        public bool ClosedWithLock;
    }

    /// <summary>The state of a path whose file is absent, or whose identity the host cannot tell (the path is
    /// compared under the host's case rule).</summary>
    private readonly Dictionary<string, State> _byHost = new(HostFile.PhysicalFileComparer);

    /// <summary>The state of every physical file the host could tell, by the file, whatever it is named.</summary>
    private readonly Dictionary<PhysicalFileIdentity, State> _byIdentity = [];

    /// <summary>The state of the physical file <paramref name="host"/> names at this instant, whose host identity is
    /// <paramref name="identity"/> (<see cref="HostFile.IdentityAt"/>; null: the path names no file, or the host cannot tell),
    /// created on first reference. A file the table knows by its identity has its state, under whatever name; a file it does not
    /// know takes the state the path held for it while it was absent, or a new one. A path that names no file has the state of
    /// the absent path (one the table never learned a file for: the file this state belonged to is gone).</summary>
    public State For(string host, PhysicalFileIdentity? identity)
    {
        if (identity is { } id)
        {
            if (_byIdentity.TryGetValue(id, out var known)) return known;
            var named = _byHost.TryGetValue(host, out var held) && held.Identity is null ? held : _byHost[host] = new State(this);
            Learn(named, id);
            return named;
        }
        if (_byHost.TryGetValue(host, out var st) && st.Identity is null) return st;
        return _byHost[host] = new State(this);
    }

    /// <summary>Record that <paramref name="st"/> stands for the physical file of <paramref name="identity"/> (null: the host
    /// cannot tell) unless it already knows its file, and make it findable by it. A connector's open handle tells it once the
    /// OPEN has made the file (<c>OpenStatement.Attempt</c>), which an OPEN OUTPUT of an absent path creates.
    /// <para>A file's number can outlive the file (<see cref="PhysicalFileIdentity"/>): a host
    /// that gives the number of a removed file to the next one made (Linux ext4 does, at once) hands this state's file the number
    /// another state still claims. A state no connector has open (<see cref="State.Open"/>) holds no handle on its file, so
    /// nothing keeps the number its own, and a file made now cannot be one that already existed: the number is the new file's
    /// and the claim yields. The old state keeps what its holders reach through their association
    /// (<see cref="FileConnector.Physical"/>, <see cref="KeptFile.Physical"/>) and is found by the number no more. A state a
    /// connector has open keeps its claim: its handle keeps its file alive, so the number cannot have been given again, and the
    /// first state to know an identity keeps it.</para></summary>
    public void Learn(State st, PhysicalFileIdentity? identity)
    {
        if (st.Identity is not null || identity is not { } id) return;
        if (_byIdentity.TryGetValue(id, out var claimant))
        {
            if (claimant.Open.Count > 0) return;
            claimant.Identity = null;
        }
        _byIdentity[id] = st;
        st.Identity = id;
    }

    /// <summary>Drop every physical-file state (run-unit start hygiene).</summary>
    public void Clear()
    {
        _byHost.Clear();
        _byIdentity.Clear();
    }

    /// <summary>How many record locks of this run unit, on all its physical files, §2023:12.4.5.9.4 GR7's run-unit maximum
    /// counts (<see cref="RecordLockTable.Preflight"/>): every one but those of a connector under commit control.</summary>
    internal int RunUnitLocks()
    {
        int n = 0;
        foreach (var st in _byIdentity.Values) n += st.Locks.CountedLocks;
        foreach (var st in _byHost.Values)
            if (st.Identity is null) n += st.Locks.CountedLocks;   // the others are counted above
        return n;
    }
}
