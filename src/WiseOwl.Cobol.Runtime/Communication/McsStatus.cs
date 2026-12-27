// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.ComponentModel;

namespace WiseOwl.Cobol.Runtime.Communication;

/// <summary>What the <c>mcs.json</c> of an MCS directory is to the message control system.</summary>
[EditorBrowsable(EditorBrowsableState.Never)]
public enum McsDefinitionsState
{
    /// <summary>There is no file: every symbolic name is unknown.</summary>
    Absent,
    /// <summary>The file cannot be used: every statement answers status 91.</summary>
    Unusable,
    /// <summary>The file defines the MCS.</summary>
    Usable,
}

/// <summary>What the <c>mcs.store</c> of an MCS directory is.</summary>
[EditorBrowsable(EditorBrowsableState.Never)]
public enum McsStoreState
{
    /// <summary>There is no file: no statement has run over definitions yet.</summary>
    Absent,
    /// <summary>A store no statement has seeded since it was created: the next statement seeds it from <c>mcs.json</c>.</summary>
    Unseeded,
    /// <summary>A store that holds the MCS's endpoints and messages.</summary>
    Seeded,
    /// <summary>The host cannot lock the file, so every statement answers status 92 and nothing of it is read here.</summary>
    LocksUnavailable,
    /// <summary>The file cannot be read or is no message store: every statement answers status 92.</summary>
    Refused,
}

/// <summary>What a queue, source, destination or terminal of the store is.</summary>
[EditorBrowsable(EditorBrowsableState.Never)]
public enum McsEndpointKind
{
    /// <summary>A queue or a sub-queue.</summary>
    Queue,
    /// <summary>A source.</summary>
    Source,
    /// <summary>A destination.</summary>
    Destination,
    /// <summary>A terminal.</summary>
    Terminal,
}

/// <summary>One endpoint the store holds.</summary>
/// <param name="Kind">What it is.</param>
/// <param name="Name">Its symbolic name; for a queue its levels separated by <c>/</c>.</param>
/// <param name="Enabled">Whether its own flag is enabled.</param>
/// <param name="Messages">For a queue the complete messages in it and in the queues below it, for a destination the messages waiting to be sent; null for the others.</param>
[EditorBrowsable(EditorBrowsableState.Never)]
public sealed record McsEndpointStatus(McsEndpointKind Kind, string Name, bool Enabled, ulong? Messages);

/// <summary>One device the store transmits to, the file <c>&lt;name&gt;.out</c>.</summary>
/// <param name="Name">The destination's or terminal's name.</param>
/// <param name="CommittedLength">The bytes of output the store has committed.</param>
/// <param name="FileLength">The file's length, or null when there is no file. More than the committed bytes is what a statement left that did not complete.</param>
[EditorBrowsable(EditorBrowsableState.Never)]
public sealed record McsDeviceStatus(string Name, long CommittedLength, long? FileLength);

/// <summary>One RECEIVE that waits for data.</summary>
/// <param name="Kind">What it waits on: a queue or a terminal.</param>
/// <param name="Name">The queue's levels separated by <c>/</c>, or the terminal's name.</param>
/// <param name="RunId">The waiting run unit's run id.</param>
/// <param name="Stamp">The stamp of its last ask.</param>
/// <param name="BellPath">The socket the run unit is rung at.</param>
/// <param name="BellExists">Whether the socket's file exists.</param>
[EditorBrowsable(EditorBrowsableState.Never)]
public sealed record McsWaitStatus(McsEndpointKind Kind, string Name, string RunId, ulong Stamp, string BellPath, bool BellExists);

/// <summary>What a message control system holds, as <see cref="McsOperator.Status"/> reads it in one hold of the store's mutex.</summary>
[EditorBrowsable(EditorBrowsableState.Never)]
public sealed record McsStatus
{
    /// <summary>The MCS directory, absolute.</summary>
    public required string Directory { get; init; }

    /// <summary>Whether <c>mcs.json</c> is there and usable.</summary>
    public required McsDefinitionsState Definitions { get; init; }

    /// <summary>Why <c>mcs.json</c> cannot be used; null when it can, or is absent.</summary>
    public string? DefinitionsProblem { get; init; }

    /// <summary>What <c>mcs.store</c> is. Every member below but <see cref="LockHost"/> and <see cref="StoreProblem"/> says something only for <see cref="McsStoreState.Seeded"/>.</summary>
    public required McsStoreState Store { get; init; }

    /// <summary>Why the store cannot be read; null when it can.</summary>
    public string? StoreProblem { get; init; }

    /// <summary>How this host locks the store: <c>file handles</c> where a lock belongs to an open handle, <c>lock files</c> where it is a file beside the store.</summary>
    public required string LockHost { get; init; }

    /// <summary>The store's identity, 32 hexadecimal digits drawn when it was first seeded.</summary>
    public string? Identity { get; init; }

    /// <summary>The SHA-256 of the <c>mcs.json</c> the store was last seeded from, in hexadecimal.</summary>
    public string? DefinitionsHash { get; init; }

    /// <summary>Whether <c>mcs.json</c> is the file the store was last seeded from. When it is not, the next run unit reads it in.</summary>
    public bool DefinitionsMatch { get; init; }

    /// <summary>Every queue, source, destination and terminal the store holds.</summary>
    public IReadOnlyList<McsEndpointStatus> Endpoints { get; init; } = [];

    /// <summary>Every device the store has a committed length for.</summary>
    public IReadOnlyList<McsDeviceStatus> Devices { get; init; } = [];

    /// <summary>Every RECEIVE that waits for data.</summary>
    public IReadOnlyList<McsWaitStatus> Waits { get; init; } = [];

    /// <summary>How often a waiting RECEIVE asked again because its backstop interval ended.</summary>
    public ulong BackstopFires { get; init; }

    /// <summary>How many of those asks found data: each is a ring that was lost.</summary>
    public ulong BackstopFinds { get; init; }

    /// <summary>How many run units could not make a bell, and waited on the backstop alone.</summary>
    public ulong BellUnavailable { get; init; }
}

/// <summary>What <see cref="McsOperator.Reset"/> did.</summary>
[EditorBrowsable(EditorBrowsableState.Never)]
public enum McsResetOutcome
{
    /// <summary>The store is empty, and the next statement seeds it from <c>mcs.json</c>.</summary>
    Reset,
    /// <summary>There is no store, so there is nothing to reset.</summary>
    NoStore,
    /// <summary>Nothing was changed: a run unit has the message control system open.</summary>
    InUse,
    /// <summary>Nothing was changed: the host cannot lock the store, so it cannot tell whether a run unit has it open.</summary>
    LocksUnavailable,
    /// <summary>The host refused the store's file.</summary>
    Refused,
}

/// <summary>The answer of <see cref="McsOperator.Reset"/>.</summary>
/// <param name="Directory">The MCS directory, absolute.</param>
/// <param name="Outcome">What was done.</param>
/// <param name="BellsRemoved">How many leftover bell sockets were deleted.</param>
/// <param name="Problem">What the host reported for <see cref="McsResetOutcome.Refused"/>, else null.</param>
[EditorBrowsable(EditorBrowsableState.Never)]
public sealed record McsResetResult(string Directory, McsResetOutcome Outcome, int BellsRemoved, string? Problem);
