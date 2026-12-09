// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>What one host's publication of a Table 19 column came to (<see cref="ColumnRequest.Publish"/>).</summary>
internal enum ColumnPublication
{
    /// <summary>The column (and the owed-writes mark, where the host carries one) is published beside whatever the
    /// superseded hold publishes.</summary>
    Published,

    /// <summary>Another holder holds the very thing this request publishes, in a way the protocol never does (a byte of the
    /// column held EXCLUSIVELY, on the Linux host): not the protocol, and not the asker's to override — refused.</summary>
    Conflict,

    /// <summary>Every try lost its race, or the host may not write where it publishes: the request cannot publish, but the
    /// holders already there are still seen (kb/Work PB2917, PB3518, PB3632).</summary>
    Exhausted,

    /// <summary>The host carries no lock here: nothing can be published, and nothing tested.</summary>
    Unavailable,
}

/// <summary>⛔ ONE HOST'S PRIMITIVES FOR ONE REQUEST of <see cref="ColumnLockProtocol.Establish"/> (kb/Work PB6546): made by the
/// host's <see cref="ColumnLockProtocol.Begin"/> over the resource it publishes through (a new one, or the superseded hold's), and
/// asked by the protocol exactly once each, in this order: <see cref="Publish"/>, <see cref="OthersHold"/> (also after an
/// <see cref="ColumnPublication.Exhausted"/> publication), then <see cref="Keep"/> when the request stands or
/// <see cref="Abandon"/> when it does not. A request keeps what it has added, so the last two know what to give back.</summary>
internal abstract class ColumnRequest
{
    /// <summary>Publish <paramref name="own"/> — and, on a host whose share modes are mandatory, the owed-writes mark
    /// (<see cref="IColumnLockHost.Establish"/>'s <c>owesWrites</c>) — beside whatever the superseded hold publishes.</summary>
    public abstract ColumnPublication Publish(ExistingSharingColumn own, bool owesWrites);

    /// <summary>Does a holder OTHER than this request and the hold it supersedes publish a column in
    /// <paramref name="refused"/>? <see cref="RegionLockResult.Held"/> when one lives or cannot be observed (a holder this
    /// host cannot observe is a holder), <see cref="RegionLockResult.Ok"/> when none does, <see cref="RegionLockResult.Unavailable"/>
    /// when the host cannot carry the test.</summary>
    public abstract RegionLockResult OthersHold(IReadOnlyList<ExistingSharingColumn> refused);

    /// <summary>The request stands: give back what the superseded hold published that this request replaced, and answer
    /// the hold (the superseded one moved, or a new one).</summary>
    public abstract IDisposable Keep();

    /// <summary>The request does not stand: give back exactly what it added, leaving the superseded hold as it was.</summary>
    public abstract void Abandon();
}
