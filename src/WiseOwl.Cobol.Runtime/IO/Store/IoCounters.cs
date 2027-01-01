// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>What a store did with its medium: pages read, pages written, syncs, records of the statement log written with a call of the host, bytes of the log stored or
/// written, reads of the log, times the file grew, the calls the pages were written with, tree nodes decoded from their pages, and nodes searched for a key. Cumulative; a witness takes the difference across a statement.</summary>
internal readonly record struct IoCounters(long PagesRead, long PagesWritten, long Syncs, long LogWrites = 0, long LogBytes = 0, long LogReads = 0, long Growths = 0,
    long WriteCalls = 0, long Decodes = 0, long Searches = 0)
{
    /// <summary>The calls of the host.</summary>
    public long Calls => PagesRead + WriteCalls + Syncs + LogWrites + LogReads + Growths;
}
