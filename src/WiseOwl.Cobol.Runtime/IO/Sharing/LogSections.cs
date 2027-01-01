// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Collections;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The COMMITs in a log since its last checkpoint, in their order. Every unit is about the last of them, so those before it do not change any more, and what they add up to is kept: a COMMIT asks for
/// the end of the file and for the last records at a cost that does not grow with their number.
/// </summary>
internal sealed class LogSections : IReadOnlyList<LogSection>
{
    private readonly List<LogSection> _sections = [];
    private Sum _beforeTheLast;

    /// <summary>What sections say together.</summary>
    /// <param name="End">Where the file ends with them.</param>
    /// <param name="Placed">The last one that is committed and puts bytes behind the file's last record.</param>
    /// <param name="HasRecords">Whether one of them changes records.</param>
    private readonly record struct Sum(long End, LogSection? Placed, bool HasRecords)
    {
        internal Sum With(LogSection next) => new(
            next.IsNotCommitted ? End : next.Space?.End ?? (next.Before is { } before ? before.Offset + before.Length : End),
            next is { Space.Length: > 0, IsNotCommitted: false } ? next : Placed,
            HasRecords || next.Changes.Form is not null);
    }

    private Sum All => Last is { } last ? _beforeTheLast.With(last) : _beforeTheLast;

    /// <summary>How many of the file's first bytes were on the medium at the last checkpoint.</summary>
    internal long Base { get; private set; }

    /// <summary>The end of what the medium or the log holds of the file.</summary>
    internal long KnownEnd => All.End;

    /// <summary>The last section that is committed and has a space in the file, or null.</summary>
    internal LogSection? LastPlaced => All.Placed;

    /// <summary>Whether a section changes records of the file.</summary>
    internal bool HasRecords => All.HasRecords;

    /// <summary>The last section, or null.</summary>
    internal LogSection? Last => _sections.Count == 0 ? null : _sections[^1];

    /// <summary>How many sections have been looked at one by one.</summary>
    internal long LookedAt { get; private set; }

    /// <summary>Everything before is over: the file has <paramref name="length"/> bytes, and no section is left.</summary>
    internal void BeginAt(long length)
    {
        _sections.Clear();
        (Base, _beforeTheLast) = (length, new(length, null, false));
    }

    internal void Add(LogSection section)
    {
        _beforeTheLast = All;
        _sections.Add(section);
    }

    /// <summary>The section of transaction <paramref name="id"/>, or null. That of the COMMIT that asks is the last one, or nearly.</summary>
    internal LogSection? Of(TransactionId id)
    {
        for (int i = _sections.Count - 1; i >= 0; i--)
            if (this[i].Id == id) return _sections[i];
        return null;
    }

    /// <inheritdoc/>
    public int Count => _sections.Count;

    /// <inheritdoc/>
    public LogSection this[int index]
    {
        get
        {
            LookedAt++;
            return _sections[index];
        }
    }

    /// <inheritdoc/>
    public IEnumerator<LogSection> GetEnumerator()
    {
        for (int i = 0; i < _sections.Count; i++) yield return this[i];
    }

    IEnumerator IEnumerable.GetEnumerator() => GetEnumerator();
}
