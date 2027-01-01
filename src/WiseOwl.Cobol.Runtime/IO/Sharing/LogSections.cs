// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The COMMITs in a log since its last checkpoint. Every unit is about the last of them, so those before it do not change any more: only the last one is kept, and what the others add up to. A COMMIT
/// then costs the same, in time and in memory, however many came before it. Whoever needs each of them reads them from the log (<see cref="TransactionLog.ReadWithEverySection"/>).
/// </summary>
/// <param name="every">Takes every section too; null: nobody asks for them.</param>
internal sealed class LogSections(List<LogSection>? every = null)
{
    private readonly HashSet<CommitParticipant> _othersBeforeTheLast = [];
    private Sum _beforeTheLast;

    /// <summary>What sections say together.</summary>
    /// <param name="End">Where the file ends with them.</param>
    /// <param name="Placed">The last one that is committed and puts bytes behind the file's last record.</param>
    /// <param name="HasRecords">Whether one of them changes records.</param>
    /// <param name="HasChanges">Whether one of them is committed and changes the file.</param>
    /// <param name="IsAnothers">Whether the log of another file decides one of them.</param>
    /// <param name="Form">How the records lie in the file, as the last of them has it that changes some.</param>
    private readonly record struct Sum(long End, LogSection? Placed, bool HasRecords, bool HasChanges, bool IsAnothers, RecordForm Form)
    {
        internal Sum With(LogSection next) => new(
            next.IsNotCommitted ? End : next.Space?.End ?? (next.Before is { } before ? before.Offset + before.Length : End),
            next is { Space.Length: > 0, IsNotCommitted: false } ? next : Placed,
            HasRecords || next.Changes.Form is not null,
            HasChanges || (!next.IsNotCommitted && !next.Changes.IsEmpty),
            IsAnothers || next.First is not null,
            next.Changes.Form ?? Form);
    }

    private Sum All => Last is { } last ? _beforeTheLast.With(last) : _beforeTheLast;

    /// <summary>How many of the file's first bytes were on the medium at the last checkpoint.</summary>
    internal long Base { get; private set; }

    /// <summary>How many there are.</summary>
    internal int Count { get; private set; }

    /// <summary>The last section, or null.</summary>
    internal LogSection? Last { get; private set; }

    /// <summary>The end of what the medium or the log holds of the file.</summary>
    internal long KnownEnd => All.End;

    /// <summary>The last section that is committed and has a space in the file, or null.</summary>
    internal LogSection? LastPlaced => All.Placed;

    /// <summary>How the records lie in the file, as the last section has it that changes some.</summary>
    internal RecordForm Form => All.Form;

    /// <summary>Whether a section changes records of the file.</summary>
    internal bool HasRecords => All.HasRecords;

    /// <summary>Whether a section is committed and changes the file.</summary>
    internal bool HasChanges => All.HasChanges;

    /// <summary>Whether the log of another file decides a section.</summary>
    internal bool IsAnothers => All.IsAnothers;

    /// <summary>The other files of the COMMITs, each once, that may still need the log's answer.</summary>
    internal IEnumerable<CommitParticipant> Others => Last is { } last ? _othersBeforeTheLast.Concat(last.UnsettledOthers).Distinct() : _othersBeforeTheLast;

    /// <summary>Everything before is over: the file has <paramref name="length"/> bytes, and no section is left.</summary>
    internal void BeginAt(long length)
    {
        every?.Clear();
        _othersBeforeTheLast.Clear();
        (Base, _beforeTheLast, Last, Count) = (length, new(length, null, false, false, false, All.Form), null, 0);
    }

    internal void Add(LogSection section)
    {
        every?.Add(section);
        _beforeTheLast = All;
        if (Last is { } last) _othersBeforeTheLast.UnionWith(last.UnsettledOthers);
        (Last, Count) = (section, Count + 1);
    }
}
