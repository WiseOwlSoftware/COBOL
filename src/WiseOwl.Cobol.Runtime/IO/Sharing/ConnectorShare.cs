// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>A connector's declared sharing posture (from its SELECT's SHARING / LOCK MODE clauses).
/// <see cref="Sharing"/> is NULL when the connector carries a LOCK MODE clause but no SHARING clause — a LOCK
/// MODE clause is not a sharing specification, so such a connector's sharing mode is the same undetermined
/// implementor default a clause-less connector has (<see cref="FileRegistry.ImplementorDefaultSharing"/>).
/// <para>⛔ It holds NO host path, because a copy taken at RegisterSharing time would be stale: every
/// physical-file-table lookup would read that copy, which is right only while the host path could
/// not change. ISO §2023:12.4.5.3 GR3 makes it change at every OPEN (dynamic file assignment, §2023:9.1.21), so the
/// connector's own <see cref="FileConnector.HostPath"/> is the ONE answer.</para></summary>
internal readonly record struct ConnectorShare(FileSharing? Sharing, FileLockMode LockMode, bool Multiple)
{
    /// <summary>⛔ THE §2023:12.4.5.9.4 GR1b.2 IMPLEMENTOR DEFAULT — the record-locking posture of a file
    /// connector whose file control entry writes NEITHER a LOCK MODE clause NOR a SHARING clause and whose OPEN
    /// carried no SHARING phrase. The standard hands the choice to the implementor in as many words —
    /// <i>"the type of record locking for that opening of a shared file associated with that file connector is
    /// defined by the implementor … or specify that the default is no record locking"</i> — and this
    /// compiler's determination is the third option it names: <see cref="FileLockMode.None"/>, so such a
    /// connector SETS no record lock even when an I-O statement writes an explicit LOCK phrase.
    /// <para>⛔ IT SAYS NOTHING ABOUT WHETHER THE CONNECTOR *SEES* OTHER CONNECTORS' LOCKS, and that asymmetry
    /// is the standard's own. §2023:9.1.16 states the visibility rule with no qualification at all:
    /// <i>"While locked by a given file connector, a record is not accessible to another file connector in the
    /// same or a different run unit, except by the execution of a READ statement with the IGNORING LOCK
    /// phrase."</i> §2023:12.4.5.9.4 GR1 a) and b) 1. are careful to say only that no record locks are <b>set</b>,
    /// and GR2 — <i>"If the processor does not support record locking, record locks have no effect for the
    /// associated file connector"</i> — is the clause that would disable the CHECK, which does not apply here.
    /// So this default is the value a clause-less connector is governed under,
    /// NOT a licence to skip the governance: it is why every governed verb reads
    /// <c>FileRegistry.ShareOf</c> instead of returning early on a miss.</para></summary>
    public static readonly ConnectorShare ImplementorDefault = new(Sharing: null, FileLockMode.None, Multiple: false);

    /// <summary>⛔ THE ONE RULE FOR WHEN A CONNECTOR SETS RECORD LOCKS, asked per statement by
    /// <c>GovernedStatement.LocksEffective</c> and per OPEN by <c>FileRegistry.SharedOpenAttempt</c> (which hands the answer to
    /// <see cref="FileConnector.AssociatePhysical"/> as the connector's record-locking participation — the §2023:9.1.16
    /// lock identity a sequential <c>OPEN EXTEND</c> numbers its releases by), so the two cannot disagree. §2023:12.4.5.9.4
    /// GR1: with no LOCK MODE clause <i>"no record locks are set"</i> — whether the file control entry has a SHARING
    /// clause (a), or the OPEN has a SHARING phrase (b 1.), or neither (b 2., the implementor default, which here is
    /// <see cref="FileLockMode.None"/>); GR3: <i>"If a physical file is open in the sharing with no other mode, the
    /// LOCK MODE clause has no effect."</i> A SHARING or RETRY phrase therefore never makes a connector a
    /// participant; only a LOCK MODE clause under a sharing mode other than NO OTHER does.</summary>
    public bool RecordLocksSetUnder(FileSharing openSharing) =>
        LockMode != FileLockMode.None && openSharing != FileSharing.NoOther;   // GR1 a)/b) 1., GR3

    /// <summary>ISO §2023:14.9.30.4 GR11 c)/d) — does this READ set a record lock on the record it makes available?
    /// GR11 c): under automatic locking every READ does; GR11 d): under manual locking only a READ carrying the
    /// LOCK phrase does.
    /// <para>⛔ RETENTION IS DECIDED BY THE RETENTION BRACKET ALONE. IGNORING LOCK says nothing
    /// about whether THIS connector keeps a lock — it is §2023:14.9.30.4 GR12, "the requested record is made
    /// available, even if it is locked", which the caller applies by skipping the conflict check. It is not
    /// a fourth member of this switch mapping to "never lock", which would agree with GR11 d) only because
    /// §2023:14.9.30.3 SR4 bars IGNORING LOCK under automatic locking; it would also make the legal
    /// <c>IGNORING LOCK WITH NO LOCK</c> unable to reach GR11 b)'s release.</para></summary>
    public bool ReadSetsRecordLock(FileRecordLock phrase) => phrase switch
    {
        FileRecordLock.WithNoLock => false,
        FileRecordLock.WithLock => true,
        _ => LockMode == FileLockMode.Automatic,   // no phrase: AUTOMATIC auto-locks (§2023:12.4.5.9.4 GR4), MANUAL does not (GR5)
    };
}
